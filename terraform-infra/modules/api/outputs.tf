output "endpoint" {
  description = "Base URL of the API"
  value       = aws_apigatewayv2_api.this.api_endpoint
}
