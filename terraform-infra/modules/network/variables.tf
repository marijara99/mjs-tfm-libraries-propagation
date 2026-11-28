variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "main_subnet_cidr" {
  description = "CIDR block for the main private subnet (ECS tasks, interface endpoints, one side of the ALB)"
  type        = string
}

variable "secondary_subnet_cidr" {
  description = "CIDR block for the secondary private subnet (ALB only — required because an ALB needs 2 AZs)"
  type        = string
}
