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
    actions   = ["dynamodb:Scan"]
    resources = [var.libraries_table_arn, var.consumption_table_arn]
  }

  statement {
    actions   = ["dynamodb:Query"]
    resources = [var.services_table_arn]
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

## LAMBDA FUNCTION: BUILDS THE MATRIX OF SERVICES AND LIBRARIES

resource "aws_lambda_function" "this" {
  function_name    = var.function_name
  role             = aws_iam_role.this.arn
  runtime          = "python3.13"
  handler          = "index.handler"
  filename         = data.archive_file.code.output_path
  source_code_hash = data.archive_file.code.output_base64sha256

  environment {
    variables = {
      LIBRARIES_TABLE_NAME   = var.libraries_table_name
      CONSUMPTION_TABLE_NAME = var.consumption_table_name
      SERVICES_TABLE_NAME    = var.services_table_name
    }
  }

  depends_on = [aws_cloudwatch_log_group.this, aws_iam_role_policy.this]
}
