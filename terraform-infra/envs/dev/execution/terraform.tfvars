aws_region             = "eu-north-1"
alb_listener_port      = 80
period_5xx             = 60
threshold_5xx          = 5
evaluation_periods_5xx = 1
period_p95             = 60
threshold_p95          = 0.5
evaluation_periods_p95 = 1

deploy_on_push_function_name          = "tfm-dev-deploy-on-push"
deploy_on_push_logs_retention_in_days = 7
k6_duration                           = "30m"

record_deployment_function_name          = "tfm-dev-record-deployment"
record_deployment_logs_retention_in_days = 7

propagation_state_machine_name = "tfm-dev-propagation"
propagation_timeout_minutes    = 60

api_name = "tfm-dev-api"
