variable "repository_names" {
  description = "Names of the ECR repositories to create (one per service, plus k6)"
  type        = list(string)
}

variable "max_image_count" {
  description = "Number of most recent images to keep per repository before older ones expire"
  type        = number
  default     = 5
}
