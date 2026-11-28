variable "function_name" {
  description = "Name of the Lambda function; also names its role and log group"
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

variable "table_name" {
  description = "Name of the consumption table, where the function records which library versions each service declares"
  type        = string
}

variable "table_arn" {
  description = "ARN of the consumption table, to scope the function's permissions on it"
  type        = string
}
