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

variable "libraries_table_name" {
  description = "Name of the libraries table, where the function reads the latest version of each library"
  type        = string
}

variable "libraries_table_arn" {
  description = "ARN of the libraries table, to scope the function's permissions on it"
  type        = string
}

variable "consumption_table_name" {
  description = "Name of the consumption table, where the function reads the versions each service declares and the pairs that failed (review)"
  type        = string
}

variable "consumption_table_arn" {
  description = "ARN of the consumption table, to scope the function's permissions on it"
  type        = string
}

variable "services_table_name" {
  description = "Name of the services table, where the function reads the last deployment of each service"
  type        = string
}

variable "services_table_arn" {
  description = "ARN of the services table, to scope the function's permissions on it"
  type        = string
}
