output "arn" {
  description = "ARN of the OIDC provider, the federated principal of the pipeline roles"
  value       = aws_iam_openid_connect_provider.this.arn
}

output "host" {
  description = "Issuer host, the prefix of the aud and sub condition keys in the trust policies"
  value       = local.oidc_host
}

output "audience" {
  description = "Audience of the Azure DevOps OIDC tokens"
  value       = local.azure_devops_audience
}
