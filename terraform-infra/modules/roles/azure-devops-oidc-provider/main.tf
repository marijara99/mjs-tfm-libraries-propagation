## ISSUER AND AUDIENCE OF THE AZURE DEVOPS TOKENS

locals {
  oidc_host             = "vstoken.dev.azure.com/${var.azure_devops_org_guid}"
  azure_devops_audience = "api://AzureADTokenExchange"
}

## OIDC PROVIDER FOR AZURE DEVOPS

# One per account: AWS allows a single OIDC provider per issuer URL,
# so every pipeline role trusts this same provider
resource "aws_iam_openid_connect_provider" "this" {
  url            = "https://${local.oidc_host}"
  client_id_list = [local.azure_devops_audience]
}
