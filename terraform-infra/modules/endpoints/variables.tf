variable "vpc_id" {
  description = "VPC where the interface endpoints are created"
  type        = string
}

variable "subnet_id" {
  description = "Subnet for the endpoints' network interfaces (the main subnet, per the architecture doc)"
  type        = string
}

variable "allowed_task_security_group_ids" {
  description = "Security groups of the ECS tasks allowed to reach these endpoints on 443"
  type        = list(string)
}
