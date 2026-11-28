output "function_arn" {
  description = "ARN of the function, to grant permission to invoke it"
  value       = aws_lambda_function.this.arn
}
