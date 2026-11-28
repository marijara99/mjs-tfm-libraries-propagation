output "ado_libraries_role_arn" {
  value = module.iam_oidc_libraries.ado_libraries_role_arn
}

output "ado_services_role_arns" {
  description = "Pipeline role of each service, the Role to Assume of its service connection"
  value       = { for service, role in module.iam_oidc_services : service => role.role_arn }
}

output "oidc_provider_arn" {
  value = module.azure_devops_oidc_provider.arn
}

output "vpc_id" {
  value = module.network.vpc_id
}

output "main_subnet_id" {
  value = module.network.main_subnet_id
}

output "secondary_subnet_id" {
  value = module.network.secondary_subnet_id
}

output "ecr_repository_urls" {
  value = module.ecr.repository_urls
}

output "ecr_repository_arns" {
  value = module.ecr.repository_arns
}

output "ecs_execution_role_arn" {
  value = module.ecs_execution_role.role_arn
}

output "ecs_cluster_id" {
  value = module.ecs_cluster.cluster_id
}

output "ecs_cluster_name" {
  value = module.ecs_cluster.cluster_name
}

output "k6_task_definition_arn" {
  value = module.ecs_tasks.task_definition_arn
}

output "k6_task_security_group_id" {
  value = module.ecs_tasks.security_group_id
}

output "k6_task_definition_family" {
  value = module.ecs_tasks.task_definition_family
}

output "k6_task_definition_arn_without_revision" {
  value = module.ecs_tasks.task_definition_arn_without_revision
}

output "k6_task_role_arn" {
  value = module.ecs_tasks.task_role_arn
}

output "k6_container_name" {
  value = var.k6_image_name
}

output "services" {
  value = {
    for name, tasks in module.service_tasks : name => {
      task_definition   = tasks.task_definition_family
      security_group_id = tasks.security_group_id
      container_port    = var.services[name].container_port
      task_role_arn     = tasks.task_role_arn
    }
  }
}

output "ecs_for_alb_role_role" {
  value = module.ecs_for_alb_role.role_arn
}

output "services_table_name" {
  value = module.dynamodb_tables.services_table_name
}

output "services_table_arn" {
  value = module.dynamodb_tables.services_table_arn
}

output "consumption_table_name" {
  value = module.dynamodb_tables.consumption_table_name
}

output "consumption_table_arn" {
  value = module.dynamodb_tables.consumption_table_arn
}

output "propagations_table_name" {
  value = module.dynamodb_tables.propagations_table_name
}

output "propagations_table_arn" {
  value = module.dynamodb_tables.propagations_table_arn
}

output "open_pr_function_arn" {
  value = module.open_pr.function_arn
}

output "list_candidates_function_arn" {
  value = module.list_candidates.function_arn
}

output "cognito_user_pool_id" {
  value = module.cognito.user_pool_id
}

output "cognito_client_id" {
  value = module.cognito.client_id
}

output "cognito_issuer" {
  value = module.cognito.issuer
}

output "web_bucket_name" {
  value = module.web.bucket_name
}

output "web_url" {
  value = module.web.url
}
