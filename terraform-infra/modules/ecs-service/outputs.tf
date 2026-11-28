output "name" {
  description = "Name of the ECS service"
  value       = aws_ecs_service.this.name
}

output "arn" {
  description = "ARN of the ECS service"
  value       = aws_ecs_service.this.id
}
