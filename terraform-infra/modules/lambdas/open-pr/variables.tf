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

variable "pat_secret_arn" {
  description = "ARN of the Secrets Manager secret holding the Azure DevOps PAT as plain text (Code: Read & Write)"
  type        = string
}

variable "organization" {
  description = "Azure DevOps organization of the services' repositories"
  type        = string
}

variable "project" {
  description = "Azure DevOps project of the services' repositories"
  type        = string
}
