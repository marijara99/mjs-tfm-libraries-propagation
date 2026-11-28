aws_region                            = "eu-north-1"
azure_devops_org_guid                 = "b5f6df53-d5b8-4f3e-bcf6-6c7c871336f2"
azure_devops_org_name                 = "mjs-dev-immune"
azure_devops_project_name             = "mjs-tfm"
ado_libraries_service_connection_name = "aws-oidc-libraries"
vpc_cidr                              = "10.0.0.0/16"
main_subnet_cidr                      = "10.0.1.0/24"
secondary_subnet_cidr                 = "10.0.2.0/24"
max_image_count                       = 5
k6_image_digest                       = "sha256:6e921708af1c302ab4be99e3233d3ea4129c428582d8c3922e9f8656dde9feba"
k6_family_name                        = "k6"
k6_image_name                         = "k6"
k6_repository_name                    = "k6-repo"
k6_cpu                                = 256
k6_memory                             = 512
k6_logs_retention_in_days             = 7
services = {
  "service-1" = { cpu = 256, memory = 512, container_port = 80, logs_retention_in_days = 7 }
  "service-2" = { cpu = 256, memory = 512, container_port = 80, logs_retention_in_days = 7 }
}

register_library_version_function_name          = "tfm-dev-register-library-version"
register_library_version_logs_retention_in_days = 7
register_consumption_function_name              = "tfm-dev-register-consumption"
register_consumption_logs_retention_in_days     = 7
list_candidates_function_name                   = "tfm-dev-list-candidates"
list_candidates_logs_retention_in_days          = 7
azure_devops_pat_secret_name                    = "tfm-dev-azure-devops-pat"
open_pr_function_name                           = "tfm-dev-open-pr"
open_pr_logs_retention_in_days                  = 7

service_connections = {
  "service-1" = "aws-oidc-services-1"
  "service-2" = "aws-oidc-services-2"
}

cognito_user_pool_name = "tfm-dev-users"
web_bucket_name        = "tfm-dev-web"
