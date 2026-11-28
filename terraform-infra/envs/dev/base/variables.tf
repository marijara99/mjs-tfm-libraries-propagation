variable "aws_region" {
  description = "AWS region for this environment"
  type        = string
}

variable "azure_devops_org_guid" {
  description = "Azure DevOps organization GUID"
  type        = string
}

variable "azure_devops_org_name" {
  description = "Azure DevOps organization name"
  type        = string
}

variable "azure_devops_project_name" {
  description = "Azure DevOps project name"
  type        = string
}

variable "ado_libraries_service_connection_name" {
  description = "Service connection name used by the library pipelines (ado-libraries role)"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "main_subnet_cidr" {
  description = "CIDR block for the main private subnet (ECS tasks, interface endpoints, one side of the ALB)"
  type        = string
}

variable "secondary_subnet_cidr" {
  description = "CIDR block for the secondary private subnet (ALB only)"
  type        = string
}

variable "max_image_count" {
  description = "Number of most recent images to keep per repository before older ones expire"
  type        = number
}

variable "k6_image_digest" {
  description = "Digest of the k6 image already pushed to the k6-repo ECR repository (e.g. sha256:7637f6a2...)"
  type        = string
}

variable "k6_family_name" {
  description = "Task definition family for the k6 smoke test; also prefixes its task role, security group and log group names"
  type        = string
}

variable "k6_image_name" {
  description = "Name of the k6 container inside its task definition"
  type        = string
}

variable "k6_repository_name" {
  description = "ECR repository holding the k6 image"
  type        = string
}

variable "k6_cpu" {
  description = "CPU units for the k6 task (1024 = 1 vCPU)"
  type        = number
}

variable "k6_memory" {
  description = "Memory for the k6 task, in MiB"
  type        = number
}

variable "k6_logs_retention_in_days" {
  description = "Days to keep the k6 task logs in CloudWatch"
  type        = number
}

variable "services" {
  description = "Settings of each service's task definition, keyed by service name; the family, container and ECR repository are named after the key, and the repository must already hold an image"
  type = map(object({
    cpu                    = number
    memory                 = number
    container_port         = number
    logs_retention_in_days = number
  }))
}

variable "register_library_version_function_name" {
  description = "Name of the Lambda that the library pipeline invokes to register a published version"
  type        = string
}

variable "register_library_version_logs_retention_in_days" {
  description = "Days to keep the register-library-version Lambda logs in CloudWatch"
  type        = number
}

variable "register_consumption_function_name" {
  description = "Name of the Lambda that each service pipeline invokes to record the library versions its package.json declares"
  type        = string
}

variable "register_consumption_logs_retention_in_days" {
  description = "Days to keep the register-consumption Lambda logs in CloudWatch"
  type        = number
}

variable "list_candidates_function_name" {
  description = "Name of the Lambda that lists the libraries each service uses, with their current and latest version"
  type        = string
}

variable "list_candidates_logs_retention_in_days" {
  description = "Days to keep the list-candidates Lambda logs in CloudWatch"
  type        = number
}

variable "azure_devops_pat_secret_name" {
  description = "Secrets Manager secret holding the Azure DevOps PAT as plain text; it is created and filled outside Terraform, so its value never reaches the state"
  type        = string
}

variable "open_pr_function_name" {
  description = "Name of the Lambda that opens a PR changing library versions in a service's package.json"
  type        = string
}

variable "open_pr_logs_retention_in_days" {
  description = "Days to keep the open-pr Lambda logs in CloudWatch"
  type        = number
}

variable "service_connections" {
  description = "Azure DevOps service connection of each service's pipeline, keyed by service name; each service gets its ECR repository and pipeline role from here, before it has an image"
  type        = map(string)
}

variable "cognito_user_pool_name" {
  description = "Name of the Cognito user pool whose users log in to the web and call the API"
  type        = string
}

variable "web_bucket_name" {
  description = "Name of the public S3 bucket that hosts the web; it must be free in all of S3"
  type        = string
}
