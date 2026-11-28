## ROLE THAT THE FUNCTION ASSUMES

data "aws_iam_policy_document" "lambda_trust" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "this" {
  name               = "${var.function_name}-role"
  assume_role_policy = data.aws_iam_policy_document.lambda_trust.json
}

## LOG GROUP OF THE FUNCTION, WITH RETENTION

resource "aws_cloudwatch_log_group" "this" {
  name              = "/aws/lambda/${var.function_name}"
  retention_in_days = var.logs_retention_in_days
}

## PERMISSIONS OF THE FUNCTION

data "aws_iam_policy_document" "permissions" {
  statement {
    sid       = "Logs"
    actions   = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["${aws_cloudwatch_log_group.this.arn}:*"]
  }

  statement {
    actions   = ["ecs:ListServiceDeployments", "ecs:DescribeServiceRevisions"]
    resources = ["*"]
  }

  statement {
    actions   = ["ecs:ListTasks", "ecs:StopTask"]
    resources = ["*"]

    condition {
      test     = "ArnEquals"
      variable = "ecs:cluster"
      values   = [var.cluster_arn]
    }
  }

  statement {
    actions   = ["dynamodb:PutItem"]
    resources = [var.table_arn]
  }

  statement {
    actions   = ["sns:Publish"]
    resources = [var.topic_arn]
  }
}

resource "aws_iam_role_policy" "this" {
  name   = "${var.function_name}-permissions"
  role   = aws_iam_role.this.id
  policy = data.aws_iam_policy_document.permissions.json
}

## CODE PACKAGE

data "archive_file" "code" {
  type        = "zip"
  source_dir  = var.source_dir
  output_path = "${path.module}/build/${var.function_name}.zip"
}

## LAMBDA FUNCTION: RECORDS THE RESULT OF EACH DEPLOYMENT AND STOPS K6

resource "aws_lambda_function" "this" {
  function_name    = var.function_name
  role             = aws_iam_role.this.arn
  runtime          = "python3.13"
  handler          = "index.handler"
  filename         = data.archive_file.code.output_path
  source_code_hash = data.archive_file.code.output_base64sha256
  timeout          = 30

  environment {
    variables = {
      CLUSTER    = var.cluster_arn
      TABLE_NAME = var.table_name
      TOPIC_ARN  = var.topic_arn
    }
  }

  depends_on = [aws_cloudwatch_log_group.this, aws_iam_role_policy.this]
}

## EVENTBRIDGE RULE: ECS DEPLOYMENT STATE CHANGE

resource "aws_cloudwatch_event_rule" "deployment_state_changed" {
  name = "${var.function_name}-deployment-state-changed"

  event_pattern = jsonencode({
    "source"      = ["aws.ecs"]
    "detail-type" = ["ECS Deployment State Change"]
    "resources"   = var.service_arns
  })
}

## PERMISSION FOR EVENTBRIDGE TO INVOKE THE FUNCTION

resource "aws_lambda_permission" "eventbridge" {
  statement_id  = "AllowDeploymentStateChangedRule"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.this.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.deployment_state_changed.arn
}

## EVENTBRIDGE TARGET: THE FUNCTION

resource "aws_cloudwatch_event_target" "this" {
  rule = aws_cloudwatch_event_rule.deployment_state_changed.name
  arn  = aws_lambda_function.this.arn
}
