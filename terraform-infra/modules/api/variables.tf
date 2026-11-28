variable "name" {
  description = "Name of the HTTP API; also names the role that starts the state machine"
  type        = string
}

variable "cognito_issuer" {
  description = "URL of the Cognito user pool that issues the tokens the API accepts"
  type        = string
}

variable "cognito_client_id" {
  description = "ID of the Cognito client the tokens must be issued for"
  type        = string
}

variable "list_candidates_function_arn" {
  description = "ARN of the list-candidates Lambda, behind GET /candidates"
  type        = string
}

variable "state_machine_arn" {
  description = "ARN of the propagation state machine, started by POST /propagate with the request body as its input"
  type        = string
}

variable "allowed_origin" {
  description = "Origin of the web, the only one allowed to call the API from a browser"
  type        = string
}
