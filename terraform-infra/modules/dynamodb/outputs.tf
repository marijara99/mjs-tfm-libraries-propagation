output "libraries_table_name" {
  description = "Name of the libraries table, for the Lambdas that use it"
  value       = aws_dynamodb_table.libraries.name
}

output "libraries_table_arn" {
  description = "ARN of the libraries table, to scope permissions on it"
  value       = aws_dynamodb_table.libraries.arn
}

output "consumption_table_name" {
  description = "Name of the consumption table, for the Lambdas that use it"
  value       = aws_dynamodb_table.consumption.name
}

output "consumption_table_arn" {
  description = "ARN of the consumption table, to scope permissions on it"
  value       = aws_dynamodb_table.consumption.arn
}

output "services_table_name" {
  description = "Name of the services table, for the Lambdas that use it"
  value       = aws_dynamodb_table.services.name
}

output "services_table_arn" {
  description = "ARN of the services table, to scope permissions on it"
  value       = aws_dynamodb_table.services.arn
}

output "propagations_table_name" {
  description = "Name of the propagations table, for the state machine that writes it"
  value       = aws_dynamodb_table.propagations.name
}

output "propagations_table_arn" {
  description = "ARN of the propagations table, to scope permissions on it"
  value       = aws_dynamodb_table.propagations.arn
}
