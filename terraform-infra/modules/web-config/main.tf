## CURRENT REGION

data "aws_region" "current" {}

## CONFIG.JS: API URL, REGION AND COGNITO CLIENT

resource "aws_s3_object" "config" {
  bucket        = var.bucket_name
  key           = "config.js"
  content_type  = "text/javascript"
  cache_control = "no-cache"
  content = "window.CONFIG = ${jsonencode({
    apiUrl   = var.api_endpoint
    region   = data.aws_region.current.region
    clientId = var.cognito_client_id
  })};"
}
