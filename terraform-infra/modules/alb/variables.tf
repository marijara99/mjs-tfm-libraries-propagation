variable "subnets" {
  description = "List of subnet IDs to attach to the LB."
  type        = list(string)
}

variable "vpc_id" {
  description = "VPC where ALB live"
  type        = string
}

variable "k6_sg_id" {
  description = "k6 security group id"
  type        = string
}

variable "services" {
  description = "Services behind the ALB, keyed by name: each gets a blue and a green target group and a listener rule for /<name>*"
  type = map(object({
    security_group_id = string
    container_port    = number
  }))
}

variable "listener_port" {
  description = "Port the ALB listens on for HTTP (listener and k6 ingress rule)"
  type        = number
}
