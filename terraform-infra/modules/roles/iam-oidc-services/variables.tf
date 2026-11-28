variable "oidc_provider_arn" {
  description = "ARN of the Azure DevOps OIDC provider that the role trusts"
  type        = string
}

variable "oidc_host" {
  description = "Issuer host of the Azure DevOps OIDC tokens (vstoken.dev.azure.com/<guid>)"
  type        = string
}

variable "oidc_audience" {
  description = "Audience of the Azure DevOps OIDC tokens"
  type        = string
}

variable "azure_devops_org_name" {
  description = "Azure DevOps organization name (used in the OIDC token subject)"
  type        = string
}

variable "azure_devops_project_name" {
  description = "Azure DevOps project name (used in the OIDC token subject)"
  type        = string
}

variable "service_name" {
  description = "Service the role belongs to; names the role (ado-<service_name>)"
  type        = string
}

variable "ado_services_service_connection_name" {
  description = "Name of the Azure DevOps service connection used by this service's pipelines"
  type        = string
}

variable "repository_arn" {
  description = "ARN of the ECR repository the service's pipeline pushes its image to"
  type        = string
}

variable "register_consumption_function_arn" {
  description = "ARN of the Lambda that the service's pipeline invokes to record the library versions it declares"
  type        = string
}
