variable "aws_region" {
  description = "AWS region for this environment"
  type        = string
}

variable "alb_listener_port" {
  description = "Port the ALB listens on for HTTP; k6 sends its requests to this port"
  type        = number
}

variable "period_5xx" {
  description = "Seconds over which 5xx responses and requests are summed to compute the 5xx rate"
  type        = number
}

variable "threshold_5xx" {
  description = "Percentage of 5xx responses per period above which the 5xx alarms fire"
  type        = number
}

variable "evaluation_periods_5xx" {
  description = "Number of periods over which the 5xx rate is compared to its threshold"
  type        = number
}

variable "period_p95" {
  description = "Seconds over which the p95 latency is computed"
  type        = number
}

variable "threshold_p95" {
  description = "p95 latency in seconds above which the latency alarms fire (e.g. 0.5 for 500 ms)"
  type        = number
}

variable "evaluation_periods_p95" {
  description = "Number of periods over which the p95 latency is compared to its threshold"
  type        = number
}

variable "deploy_on_push_function_name" {
  description = "Name of the Lambda that deploys a service when its image is pushed to ECR"
  type        = string
}

variable "deploy_on_push_logs_retention_in_days" {
  description = "Days to keep the deploy-on-push Lambda logs in CloudWatch"
  type        = number
}

variable "k6_duration" {
  description = "Longest time k6 sends traffic after each deployment starts; record-deployment stops it earlier, when the deployment ends"
  type        = string
}

variable "record_deployment_function_name" {
  description = "Name of the Lambda that records each deployment's state in the services table"
  type        = string
}

variable "record_deployment_logs_retention_in_days" {
  description = "Days to keep the record-deployment Lambda logs in CloudWatch"
  type        = number
}

variable "propagation_state_machine_name" {
  description = "Name of the Step Functions state machine that propagates library versions to the services"
  type        = string
}

variable "propagation_timeout_minutes" {
  description = "Minutes each service's propagation waits for a finished deployment before notifying that it timed out"
  type        = number
}

variable "api_name" {
  description = "Name of the HTTP API that lists the candidates and starts propagations"
  type        = string
}

variable "notification_email" {
  description = "Email that receives the topic notifications; it goes in secrets.auto.tfvars, which git ignores, so it never reaches the repository"
  type        = string
  sensitive   = true
}
