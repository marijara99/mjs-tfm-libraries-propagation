## HTTP API, WITH CORS SO THAT THE WEB CAN CALL IT FROM THE BROWSER

resource "aws_apigatewayv2_api" "this" {
  name          = var.name
  protocol_type = "HTTP"

  cors_configuration {
    allow_origins = [var.allowed_origin]
    allow_methods = ["GET", "POST"]
    allow_headers = ["authorization", "content-type"]
  }
}

## DEFAULT STAGE, DEPLOYED AUTOMATICALLY ON EVERY CHANGE

resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.this.id
  name        = "$default"
  auto_deploy = true
}

## JWT AUTHORIZER USING COGNITO

resource "aws_apigatewayv2_authorizer" "cognito" {
  api_id           = aws_apigatewayv2_api.this.id
  name             = "cognito"
  authorizer_type  = "JWT"
  identity_sources = ["$request.header.Authorization"]

  jwt_configuration {
    issuer   = var.cognito_issuer
    audience = [var.cognito_client_id]
  }
}

## GET /candidates: INTEGRATION WITH THE LIST-CANDIDATES LAMBDA

resource "aws_apigatewayv2_integration" "candidates" {
  api_id                 = aws_apigatewayv2_api.this.id
  integration_type       = "AWS_PROXY"
  integration_uri        = var.list_candidates_function_arn
  payload_format_version = "2.0"
}

## GET /candidates: ROUTE PROTECTED BY THE JWT AUTHORIZER

resource "aws_apigatewayv2_route" "candidates" {
  api_id             = aws_apigatewayv2_api.this.id
  route_key          = "GET /candidates"
  target             = "integrations/${aws_apigatewayv2_integration.candidates.id}"
  authorization_type = "JWT"
  authorizer_id      = aws_apigatewayv2_authorizer.cognito.id
}

## GET /candidates: PERMISSION FOR API GATEWAY TO INVOKE THE LAMBDA

resource "aws_lambda_permission" "candidates" {
  statement_id  = "AllowCandidatesRoute"
  action        = "lambda:InvokeFunction"
  function_name = var.list_candidates_function_arn
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.this.execution_arn}/*/GET/candidates"
}

## POST /propagate: ROLE THAT API GATEWAY ASSUMES TO START THE STATE MACHINE

data "aws_iam_policy_document" "apigateway_trust" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["apigateway.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "propagate" {
  name               = "${var.name}-propagate-role"
  assume_role_policy = data.aws_iam_policy_document.apigateway_trust.json
}

## POST /propagate: PERMISSION TO START ONLY THE PROPAGATION STATE MACHINE

data "aws_iam_policy_document" "propagate" {
  statement {
    actions   = ["states:StartExecution"]
    resources = [var.state_machine_arn]
  }
}

resource "aws_iam_role_policy" "propagate" {
  name   = "${var.name}-propagate-permissions"
  role   = aws_iam_role.propagate.id
  policy = data.aws_iam_policy_document.propagate.json
}

## POST /propagate: DIRECT INTEGRATION WITH STEP FUNCTIONS, THE REQUEST BODY IS THE EXECUTION INPUT

resource "aws_apigatewayv2_integration" "propagate" {
  api_id                 = aws_apigatewayv2_api.this.id
  integration_type       = "AWS_PROXY"
  integration_subtype    = "StepFunctions-StartExecution"
  credentials_arn        = aws_iam_role.propagate.arn
  payload_format_version = "1.0"

  request_parameters = {
    StateMachineArn = var.state_machine_arn
    Input           = "$request.body"
  }
}

## POST /propagate: ROUTE PROTECTED BY THE JWT AUTHORIZER

resource "aws_apigatewayv2_route" "propagate" {
  api_id             = aws_apigatewayv2_api.this.id
  route_key          = "POST /propagate"
  target             = "integrations/${aws_apigatewayv2_integration.propagate.id}"
  authorization_type = "JWT"
  authorizer_id      = aws_apigatewayv2_authorizer.cognito.id
}
