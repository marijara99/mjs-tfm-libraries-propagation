## AZURE DEVOPS SERVICE CONNECTION ALLOWED TO ASSUME THE ROLE

locals {
  ado_libraries_subject = "sc://${var.azure_devops_org_name}/${var.azure_devops_project_name}/${var.ado_libraries_service_connection_name}"
}

## ROLE OF THE LIBRARY PIPELINES, ASSUMED THROUGH OIDC

data "aws_iam_policy_document" "ado_libraries_trust" {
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
      values   = [local.ado_libraries_subject]
    }
  }
}

resource "aws_iam_role" "ado_libraries" {
  name               = "ado-libraries"
  assume_role_policy = data.aws_iam_policy_document.ado_libraries_trust.json
}

## PERMISSIONS: INVOKE REGISTER-LIBRARY-VERSION

data "aws_iam_policy_document" "ado_libraries_permissions" {
  statement {
    sid       = "RegisterLibraryVersion"
    actions   = ["lambda:InvokeFunction", "lambda:GetFunctionConfiguration"]
    resources = [var.register_library_version_function_arn]
  }
}

resource "aws_iam_role_policy" "ado_libraries_permissions" {
  name   = "ado-libraries-permissions"
  role   = aws_iam_role.ado_libraries.id
  policy = data.aws_iam_policy_document.ado_libraries_permissions.json
}
