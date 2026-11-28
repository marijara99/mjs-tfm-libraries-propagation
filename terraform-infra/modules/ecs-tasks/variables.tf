variable "family_name" {
  description = "Unique name for this task; also used to derive the IAM task role, security group and log group names."
  type        = string
}

variable "image_name" {
  description = "Name of the image that the task will run"
  type        = string
}

variable "ecr_repo" {
  description = "Image repository"
  type        = string
}

variable "ecr_image" {
  description = "Digest of the image to run, without the repository part (e.g. sha256:7637f6a2...)"
  type        = string
}


variable "cpu" {
  description = "Allocated CPU to the task"
  type        = number
}

variable "memory" {
  description = "Allocated memory to the task"
  type        = number
}

variable "execution_role_arn" {
  description = "Role ARN that Fargate assumes to download images from ecr and publish logs"
  type        = string
}

variable "vpc_id" {
  description = "VPC where the task's security group is created"
  type        = string
}

variable "logs_retention_in_days" {
  description = "Specifies the number of days you want to retain log events"
  type        = number
}

variable "container_ports" {
  description = "Ports the container listens on; empty for tasks that receive no traffic (e.g. k6)"
  type        = list(number)
  default     = []
}
