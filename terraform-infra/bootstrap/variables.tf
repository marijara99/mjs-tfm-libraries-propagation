variable "aws_region" {
  description = "Default AWS region"
  type        = string
  default     = "eu-north-1"
}

variable "state_bucket_name" {
  description = "Bucket that stores remote tfstate"
  type        = string
  default     = "tfm-dev-tfstate"
}