## AZURE DEVOPS SERVICE CONNECTION ALLOWED TO ASSUME THE ROLE

locals {
  ado_services_subject = "sc://${var.azure_devops_org_name}/${var.azure_devops_project_name}/${var.ado_services_service_connection_name}"
}

## ROLE OF THE SERVICE PIPELINE, ASSUMED THROUGH OIDC

data "aws_iam_policy_document" "ado_services_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [var.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${var.oidc_host}:aud"
      values   = [var.oidc_audience]
    }

    condition {
      test     = "StringEquals"
      variable = "${var.oidc_host}:sub"
      values   = [local.ado_services_subject]
    }
  }
}

resource "aws_iam_role" "ado_services" {
  name               = "ado-${var.service_name}"
  assume_role_policy = data.aws_iam_policy_document.ado_services_trust.json
}

## PERMISSIONS: PUSH TO ITS ECR REPOSITORY AND INVOKE REGISTER-CONSUMPTION

data "aws_iam_policy_document" "ado_services_permissions" {
  statement {
    sid = "PublishImageToECR"
    actions = [
      "ecr:DescribeRepositories",
      "ecr:CreateRepository",
      "ecr:UploadLayerPart",
      "ecr:PutImage",
      "ecr:InitiateLayerUpload",
      "ecr:CompleteLayerUpload",
      "ecr:BatchCheckLayerAvailability",
      "ecr:BatchGetImage"
    ]
    resources = [var.repository_arn]
  }
  statement {
    sid       = "GetAuthorizationToken"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }
  statement {
    sid       = "RegisterConsumption"
    actions   = ["lambda:InvokeFunction", "lambda:GetFunctionConfiguration"]
    resources = [var.register_consumption_function_arn]
  }
}

resource "aws_iam_role_policy" "ado_services_permissions" {
  name   = "ado-${var.service_name}-permissions"
  role   = aws_iam_role.ado_services.id
  policy = data.aws_iam_policy_document.ado_services_permissions.json
}
