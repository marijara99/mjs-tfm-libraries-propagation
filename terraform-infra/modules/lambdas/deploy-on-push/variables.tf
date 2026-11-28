variable "function_name" {
  description = "Name of the Lambda function; also names its role, log group and rule"
  type        = string
}

variable "source_dir" {
  description = "Folder with the function code, zipped as is"
  type        = string
}

variable "logs_retention_in_days" {
  description = "Days to keep the function logs in CloudWatch"
  type        = number
}

variable "cluster_arn" {
  description = "ARN of the ECS cluster where the services run"
  type        = string
}

variable "services" {
  description = "Services to deploy; each one's ECR repository and ECS service are named after it"
  type        = list(string)
}

variable "service_arns" {
  description = "ARNs of the ECS services the function may describe and update"
  type        = list(string)
}

variable "pass_role_arns" {
  description = "Execution and task roles that registering a service revision and running k6 pass to ECS"
  type        = list(string)
}

variable "k6_task_definition_family" {
  description = "Task definition family of k6; RunTask takes its latest ACTIVE revision"
  type        = string
}

variable "k6_task_definition_arn_without_revision" {
  description = "ARN of the k6 task definition without its revision, to allow RunTask on any of them"
  type        = string
}

variable "k6_container_name" {
  description = "Name of the k6 container, which receives TARGET_URL and DURATION as overrides"
  type        = string
}

variable "k6_subnet_id" {
  description = "Subnet where the k6 task runs"
  type        = string
}

variable "k6_security_group_id" {
  description = "Security group of the k6 task, allowed into the ALB"
  type        = string
}

variable "alb_dns_name" {
  description = "DNS name of the ALB; k6 sends traffic to http://<alb>/<service>/"
  type        = string
}

variable "k6_duration" {
  description = "Longest time k6 sends traffic after a deployment starts (k6 duration, e.g. 30m); record-deployment stops it earlier, when the deployment ends"
  type        = string
}
