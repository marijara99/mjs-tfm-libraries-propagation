variable "name" {
  description = "Name of the state machine; also names its role"
  type        = string
}

variable "open_pr_function_arn" {
  description = "ARN of the open-pr Lambda, invoked to propagate and to revert"
  type        = string
}

variable "services_table_name" {
  description = "Name of the services table, polled for the result of each service's deployment"
  type        = string
}

variable "services_table_arn" {
  description = "ARN of the services table, to scope the state machine's permissions on it"
  type        = string
}

variable "consumption_table_name" {
  description = "Name of the consumption table, where a failed pair is marked for review"
  type        = string
}

variable "consumption_table_arn" {
  description = "ARN of the consumption table, to scope the state machine's permissions on it"
  type        = string
}

variable "propagations_table_name" {
  description = "Name of the propagations table, where each service's result is kept as history"
  type        = string
}

variable "propagations_table_arn" {
  description = "ARN of the propagations table, to scope the state machine's permissions on it"
  type        = string
}

variable "topic_arn" {
  description = "SNS topic notified when a propagation is reverted, times out or cannot open its PR"
  type        = string
}

variable "timeout_minutes" {
  description = "Minutes a service's propagation waits for a finished deployment before notifying that it timed out (it checks once a minute)"
  type        = number
}
