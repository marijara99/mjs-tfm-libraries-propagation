output "task_definition_arn" {
  description = "Full ARN of the Task Definition including revision"
  value       = aws_ecs_task_definition.test.arn
}

output "task_definition_family" {
  description = "Family of the Task Definition; ECS resolves it to the latest ACTIVE revision"
  value       = aws_ecs_task_definition.test.family
}

output "task_definition_arn_without_revision" {
  description = "ARN of the Task Definition without its revision, to grant permissions on all of them"
  value       = aws_ecs_task_definition.test.arn_without_revision
}

output "security_group_id" {
  description = "Security group Id of the ECS task"
  value       = aws_security_group.this.id
}

output "task_role_arn" {
  description = "ARN of the task role, which registering a new revision passes to ECS"
  value       = aws_iam_role.task.arn
}
