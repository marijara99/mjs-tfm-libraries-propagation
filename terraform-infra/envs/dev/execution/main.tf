## OUTPUTS OF BASE

data "terraform_remote_state" "base" {
  backend = "s3"

  config = {
    bucket = "tfm-dev-tfstate"
    key    = "dev/base/terraform.tfstate"
    region = "eu-north-1"
  }
}

locals {
  services = data.terraform_remote_state.base.outputs.services
}

## VPC ENDPOINTS FOR ECR AND CLOUDWATCH LOGS

module "endpoints" {
  source = "../../../modules/endpoints"

  vpc_id    = data.terraform_remote_state.base.outputs.vpc_id
  subnet_id = data.terraform_remote_state.base.outputs.main_subnet_id
  allowed_task_security_group_ids = concat(
    [data.terraform_remote_state.base.outputs.k6_task_security_group_id],
    [for service in local.services : service.security_group_id],
  )
}

## LOAD BALANCER

module "alb" {
  source   = "../../../modules/alb"
  vpc_id   = data.terraform_remote_state.base.outputs.vpc_id
  k6_sg_id = data.terraform_remote_state.base.outputs.k6_task_security_group_id
  subnets = [
    data.terraform_remote_state.base.outputs.main_subnet_id,
    data.terraform_remote_state.base.outputs.secondary_subnet_id
  ]
  listener_port = var.alb_listener_port
  services = {
    for name, service in local.services : name => {
      security_group_id = service.security_group_id
      container_port    = service.container_port
    }
  }
}

## SLO ALARMS AND NOTIFICATIONS TOPIC

module "alarms" {
  source = "../../../modules/cloudwatch-metric-alarms"

  alb_arn_suffix            = module.alb.arn_suffix
  target_group_arn_suffixes = module.alb.target_group_arn_suffixes
  period_5xx                = var.period_5xx
  threshold_5xx             = var.threshold_5xx
  evaluation_periods_5xx    = var.evaluation_periods_5xx
  period_p95                = var.period_p95
  threshold_p95             = var.threshold_p95
  evaluation_periods_p95    = var.evaluation_periods_p95
  notification_email        = var.notification_email
}

## ECS SERVICES

module "ecs_service" {
  source   = "../../../modules/ecs-service"
  for_each = local.services

  service_name                  = each.key
  desired_count                 = 1
  subnet_ids                    = [data.terraform_remote_state.base.outputs.main_subnet_id]
  service_task_definition       = each.value.task_definition
  security_group_id             = each.value.security_group_id
  container_port                = each.value.container_port
  container_name                = each.key
  blue_target_group_arn         = module.alb.blue_target_group_arns[each.key]
  green_target_group_arn        = module.alb.green_target_group_arns[each.key]
  manage_target_groups_role_arn = data.terraform_remote_state.base.outputs.ecs_for_alb_role_role
  alb_listener_rule             = module.alb.listener_rule_arns[each.key]
  cluster_arn                   = data.terraform_remote_state.base.outputs.ecs_cluster_id
  alb_security_group_id         = module.alb.security_group_id
  alarm_names = concat(
    module.alarms.alarm_names["${each.key}-blue"],
    module.alarms.alarm_names["${each.key}-green"],
  )
  # ECS rejects target groups that no listener rule forwards to yet, so the
  # service waits for the whole alb module, listener rule included
  depends_on = [module.alb]
}

## DEPLOYMENT ON EACH IMAGE PUSH

module "deploy_on_push" {
  source = "../../../modules/lambdas/deploy-on-push"

  function_name          = var.deploy_on_push_function_name
  source_dir             = "${path.module}/../../../../lambdas/deploy-on-push"
  logs_retention_in_days = var.deploy_on_push_logs_retention_in_days
  cluster_arn            = data.terraform_remote_state.base.outputs.ecs_cluster_id
  services               = [for service in module.ecs_service : service.name]
  service_arns           = [for service in module.ecs_service : service.arn]
  pass_role_arns = concat(
    [data.terraform_remote_state.base.outputs.ecs_execution_role_arn, data.terraform_remote_state.base.outputs.k6_task_role_arn],
    [for service in local.services : service.task_role_arn],
  )
  k6_task_definition_family               = data.terraform_remote_state.base.outputs.k6_task_definition_family
  k6_task_definition_arn_without_revision = data.terraform_remote_state.base.outputs.k6_task_definition_arn_without_revision
  k6_container_name                       = data.terraform_remote_state.base.outputs.k6_container_name
  k6_subnet_id                            = data.terraform_remote_state.base.outputs.main_subnet_id
  k6_security_group_id                    = data.terraform_remote_state.base.outputs.k6_task_security_group_id
  alb_dns_name                            = module.alb.dns_name
  k6_duration                             = var.k6_duration
}

## RECORD OF EACH DEPLOYMENT

module "record_deployment" {
  source = "../../../modules/lambdas/record-deployment"

  function_name          = var.record_deployment_function_name
  source_dir             = "${path.module}/../../../../lambdas/record-deployment"
  logs_retention_in_days = var.record_deployment_logs_retention_in_days
  cluster_arn            = data.terraform_remote_state.base.outputs.ecs_cluster_id
  service_arns           = [for service in module.ecs_service : service.arn]
  table_name             = data.terraform_remote_state.base.outputs.services_table_name
  table_arn              = data.terraform_remote_state.base.outputs.services_table_arn
  topic_arn              = module.alarms.topic_arn
}

## PROPAGATION STATE MACHINE

module "propagation" {
  source = "../../../modules/propagation"

  name                    = var.propagation_state_machine_name
  open_pr_function_arn    = data.terraform_remote_state.base.outputs.open_pr_function_arn
  services_table_name     = data.terraform_remote_state.base.outputs.services_table_name
  services_table_arn      = data.terraform_remote_state.base.outputs.services_table_arn
  consumption_table_name  = data.terraform_remote_state.base.outputs.consumption_table_name
  consumption_table_arn   = data.terraform_remote_state.base.outputs.consumption_table_arn
  propagations_table_name = data.terraform_remote_state.base.outputs.propagations_table_name
  propagations_table_arn  = data.terraform_remote_state.base.outputs.propagations_table_arn
  topic_arn               = module.alarms.topic_arn
  timeout_minutes         = var.propagation_timeout_minutes
}

## HTTP API

module "api" {
  source = "../../../modules/api"

  name                         = var.api_name
  cognito_issuer               = data.terraform_remote_state.base.outputs.cognito_issuer
  cognito_client_id            = data.terraform_remote_state.base.outputs.cognito_client_id
  list_candidates_function_arn = data.terraform_remote_state.base.outputs.list_candidates_function_arn
  state_machine_arn            = module.propagation.arn
  allowed_origin               = data.terraform_remote_state.base.outputs.web_url
}

## WEB CONFIGURATION

module "web_config" {
  source = "../../../modules/web-config"

  bucket_name       = data.terraform_remote_state.base.outputs.web_bucket_name
  api_endpoint      = module.api.endpoint
  cognito_client_id = data.terraform_remote_state.base.outputs.cognito_client_id
}
