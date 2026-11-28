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

variable "service_arns" {
  description = "ARNs of the ECS services whose deployment state changes the rule listens to"
  type        = list(string)
}

variable "table_name" {
  description = "Name of the services table, where each deployment is one item"
  type        = string
}

variable "table_arn" {
  description = "ARN of the services table, to scope the function's permissions on it"
  type        = string
}

variable "topic_arn" {
  description = "SNS topic that is notified when a rollback fails and a person has to review the service"
  type        = string
}
