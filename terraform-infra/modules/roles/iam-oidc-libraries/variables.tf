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

variable "ado_libraries_service_connection_name" {
  description = "Name of the Azure DevOps service connection used by the library pipelines (ado-libraries role)"
  type        = string
}

variable "register_library_version_function_arn" {
  description = "ARN of the Lambda that ado-libraries may invoke to register a published library version"
  type        = string
}
