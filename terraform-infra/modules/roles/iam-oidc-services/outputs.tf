output "role_arn" {
  description = "ARN of the service's pipeline role, the Role to Assume of its service connection"
  value       = aws_iam_role.ado_services.arn
}
