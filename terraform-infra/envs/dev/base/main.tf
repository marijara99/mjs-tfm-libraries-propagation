## OIDC PROVIDER FOR AZURE DEVOPS

module "azure_devops_oidc_provider" {
  source = "../../../modules/roles/azure-devops-oidc-provider"

  azure_devops_org_guid = var.azure_devops_org_guid
}

## PIPELINE ROLE OF THE LIBRARIES

module "iam_oidc_libraries" {
  source = "../../../modules/roles/iam-oidc-libraries"

  oidc_provider_arn                     = module.azure_devops_oidc_provider.arn
  oidc_host                             = module.azure_devops_oidc_provider.host
  oidc_audience                         = module.azure_devops_oidc_provider.audience
  azure_devops_org_name                 = var.azure_devops_org_name
  azure_devops_project_name             = var.azure_devops_project_name
  ado_libraries_service_connection_name = var.ado_libraries_service_connection_name
  register_library_version_function_arn = module.register_library_version.function_arn
}

## PIPELINE ROLE OF EACH SERVICE

module "iam_oidc_services" {
  source   = "../../../modules/roles/iam-oidc-services"
  for_each = var.service_connections

  oidc_provider_arn                    = module.azure_devops_oidc_provider.arn
  oidc_host                            = module.azure_devops_oidc_provider.host
  oidc_audience                        = module.azure_devops_oidc_provider.audience
  azure_devops_org_name                = var.azure_devops_org_name
  azure_devops_project_name            = var.azure_devops_project_name
  service_name                         = each.key
  ado_services_service_connection_name = each.value
  repository_arn                       = module.ecr.repository_arns[each.key]
  register_consumption_function_arn    = module.register_consumption.function_arn
}

## NETWORK

module "network" {
  source = "../../../modules/network"

  vpc_cidr              = var.vpc_cidr
  main_subnet_cidr      = var.main_subnet_cidr
  secondary_subnet_cidr = var.secondary_subnet_cidr
}

## ECR REPOSITORIES

module "ecr" {
  source = "../../../modules/ecr"

  repository_names = concat(keys(var.service_connections), [var.k6_repository_name])
  max_image_count  = var.max_image_count
}

## ECS ROLES

module "ecs_execution_role" {
  source = "../../../modules/roles/ecs-execution-role"
}

module "ecs_for_alb_role" {
  source = "../../../modules/roles/ecs-for-alb-role"
}

## ECS CLUSTER

module "ecs_cluster" {
  source = "../../../modules/ecs-cluster"
}

## K6 TASK DEFINITION

module "ecs_tasks" {
  source = "../../../modules/ecs-tasks"

  family_name            = var.k6_family_name
  image_name             = var.k6_image_name
  ecr_repo               = module.ecr.repository_urls[var.k6_repository_name]
  ecr_image              = var.k6_image_digest
  cpu                    = var.k6_cpu
  memory                 = var.k6_memory
  execution_role_arn     = module.ecs_execution_role.role_arn
  vpc_id                 = module.network.vpc_id
  logs_retention_in_days = var.k6_logs_retention_in_days
}

## TASK DEFINITION OF EACH SERVICE, FROM ITS LATEST IMAGE IN ECR

data "aws_ecr_image" "latest" {
  for_each = var.services

  repository_name = each.key
  most_recent     = true
}

module "service_tasks" {
  source   = "../../../modules/ecs-tasks"
  for_each = var.services

  family_name            = each.key
  image_name             = each.key
  ecr_repo               = module.ecr.repository_urls[each.key]
  ecr_image              = data.aws_ecr_image.latest[each.key].image_digest
  cpu                    = each.value.cpu
  memory                 = each.value.memory
  execution_role_arn     = module.ecs_execution_role.role_arn
  vpc_id                 = module.network.vpc_id
  logs_retention_in_days = each.value.logs_retention_in_days
  container_ports        = [each.value.container_port]
}

moved {
  from = module.service_1_tasks
  to   = module.service_tasks["service-1"]
}

## DYNAMODB TABLES

module "dynamodb_tables" {
  source = "../../../modules/dynamodb"
}

## LAMBDAS INVOKED BY THE PIPELINES

module "register_library_version" {
  source = "../../../modules/lambdas/register-library-version"

  function_name          = var.register_library_version_function_name
  source_dir             = "${path.module}/../../../../lambdas/register-library-version"
  logs_retention_in_days = var.register_library_version_logs_retention_in_days
  table_name             = module.dynamodb_tables.libraries_table_name
  table_arn              = module.dynamodb_tables.libraries_table_arn
}

module "register_consumption" {
  source = "../../../modules/lambdas/register-consumption"

  function_name          = var.register_consumption_function_name
  source_dir             = "${path.module}/../../../../lambdas/register-consumption"
  logs_retention_in_days = var.register_consumption_logs_retention_in_days
  table_name             = module.dynamodb_tables.consumption_table_name
  table_arn              = module.dynamodb_tables.consumption_table_arn
}

## LAMBDA BEHIND GET /candidates

module "list_candidates" {
  source = "../../../modules/lambdas/list-candidates"

  function_name          = var.list_candidates_function_name
  source_dir             = "${path.module}/../../../../lambdas/list-candidates"
  logs_retention_in_days = var.list_candidates_logs_retention_in_days
  libraries_table_name   = module.dynamodb_tables.libraries_table_name
  libraries_table_arn    = module.dynamodb_tables.libraries_table_arn
  consumption_table_name = module.dynamodb_tables.consumption_table_name
  consumption_table_arn  = module.dynamodb_tables.consumption_table_arn
  services_table_name    = module.dynamodb_tables.services_table_name
  services_table_arn     = module.dynamodb_tables.services_table_arn
}

## LAMBDA THAT OPENS PRS IN AZURE DEVOPS, WITH THE PAT FROM SECRETS MANAGER

data "aws_secretsmanager_secret" "azure_devops_pat" {
  name = var.azure_devops_pat_secret_name
}

module "open_pr" {
  source = "../../../modules/lambdas/open-pr"

  function_name          = var.open_pr_function_name
  source_dir             = "${path.module}/../../../../lambdas/open-pr"
  logs_retention_in_days = var.open_pr_logs_retention_in_days
  pat_secret_arn         = data.aws_secretsmanager_secret.azure_devops_pat.arn
  organization           = var.azure_devops_org_name
  project                = var.azure_devops_project_name
}

## USERS OF THE WEB AND THE API

module "cognito" {
  source = "../../../modules/cognito"

  name = var.cognito_user_pool_name
}

## WEB HOSTED IN S3

module "web" {
  source = "../../../modules/web"

  bucket_name = var.web_bucket_name
  source_dir  = "${path.module}/../../../../web"
}
