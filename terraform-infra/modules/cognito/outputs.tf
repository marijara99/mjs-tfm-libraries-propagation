output "user_pool_id" {
  description = "ID of the user pool, to create its users"
  value       = aws_cognito_user_pool.this.id
}

output "client_id" {
  description = "ID of the web client: the client that logs in, and the audience the API expects in each token"
  value       = aws_cognito_user_pool_client.web.id
}

output "issuer" {
  description = "URL of the user pool as token issuer, which the API uses to validate tokens"
  value       = "https://${aws_cognito_user_pool.this.endpoint}"
}
