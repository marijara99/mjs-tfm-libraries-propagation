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
    actions   = ["ecs:DescribeServices", "ecs:UpdateService"]
    resources = var.service_arns
  }

  statement {
    actions   = ["ecs:DescribeTaskDefinition", "ecs:RegisterTaskDefinition"]
    resources = ["*"]
  }

  statement {
    actions   = ["ecs:RunTask"]
    resources = ["${var.k6_task_definition_arn_without_revision}:*"]
  }

  statement {
    actions   = ["iam:PassRole"]
    resources = var.pass_role_arns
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

## LAMBDA FUNCTION: DEPLOYS EACH NEW IMAGE AND LAUNCHES K6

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
      CLUSTER            = var.cluster_arn
      K6_TASK_DEFINITION = var.k6_task_definition_family
      K6_CONTAINER       = var.k6_container_name
      K6_SUBNET          = var.k6_subnet_id
      K6_SECURITY_GROUP  = var.k6_security_group_id
      ALB_DNS_NAME       = var.alb_dns_name
      K6_DURATION        = var.k6_duration
    }
  }

  depends_on = [aws_cloudwatch_log_group.this, aws_iam_role_policy.this]
}

## EVENTBRIDGE RULE: IMAGE PUSHED TO ECR

resource "aws_cloudwatch_event_rule" "image_pushed" {
  name = "${var.function_name}-image-pushed"

  event_pattern = jsonencode({
    "source"      = ["aws.ecr"]
    "detail-type" = ["ECR Image Action"]
    "detail" = {
      "action-type"     = ["PUSH"]
      "result"          = ["SUCCESS"]
      "repository-name" = var.services
      "image-tag"       = [{ "anything-but" = "" }]
    }
  })
}

## PERMISSION FOR EVENTBRIDGE TO INVOKE THE FUNCTION

resource "aws_lambda_permission" "eventbridge" {
  statement_id  = "AllowImagePushedRule"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.this.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.image_pushed.arn
}


## EVENTBRIDGE TARGET: THE FUNCTION

resource "aws_cloudwatch_event_target" "this" {
  rule = aws_cloudwatch_event_rule.image_pushed.name
  arn  = aws_lambda_function.this.arn
}

