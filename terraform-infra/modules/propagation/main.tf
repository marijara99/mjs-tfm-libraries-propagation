## ROLE THAT STEP FUNCTIONS ASSUMES

data "aws_iam_policy_document" "states_trust" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["states.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "this" {
  name               = "${var.name}-role"
  assume_role_policy = data.aws_iam_policy_document.states_trust.json
}

## PERMISSIONS OF THE STATE MACHINE

data "aws_iam_policy_document" "permissions" {
  statement {
    actions   = ["lambda:InvokeFunction"]
    resources = [var.open_pr_function_arn]
  }

  statement {
    actions   = ["dynamodb:Query"]
    resources = [var.services_table_arn]
  }

  statement {
    actions   = ["dynamodb:UpdateItem"]
    resources = [var.consumption_table_arn]
  }

  statement {
    actions   = ["dynamodb:PutItem"]
    resources = [var.propagations_table_arn]
  }

  statement {
    actions   = ["sns:Publish"]
    resources = [var.topic_arn]
  }
}

resource "aws_iam_role_policy" "this" {
  name   = "${var.name}-permissions"
  role   = aws_iam_role.this.id
  policy = data.aws_iam_policy_document.permissions.json
}

## PROPAGATION STATE MACHINE

resource "aws_sfn_state_machine" "this" {
  name     = var.name
  role_arn = aws_iam_role.this.arn
  type     = "STANDARD"

  definition = templatefile("${path.module}/definition.asl.json", {
    open_pr_function_arn    = var.open_pr_function_arn
    services_table_name     = var.services_table_name
    consumption_table_name  = var.consumption_table_name
    propagations_table_name = var.propagations_table_name
    topic_arn               = var.topic_arn
    max_attempts            = var.timeout_minutes
  })
}
