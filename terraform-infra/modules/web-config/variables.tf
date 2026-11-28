variable "bucket_name" {
  description = "Name of the web bucket, where config.js is written"
  type        = string
}

variable "api_endpoint" {
  description = "Base URL of the API the web calls, written to config.js"
  type        = string
}

variable "cognito_client_id" {
  description = "ID of the Cognito client the web logs in with, written to config.js"
  type        = string
}
