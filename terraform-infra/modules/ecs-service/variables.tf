variable "service_name" {
  description = "Name of the ECS service"
  type        = string
}

variable "blue_target_group_arn" {
  description = "ARN of the target group where the service registers its tasks"
  type        = string
}

variable "cluster_arn" {
  description = "ARN of an ECS cluster."
  type        = string
}

variable "container_name" {
  description = "Container name value"
  type        = string
}

variable "container_port" {
  description = "Container port value"
  type        = number
}

variable "service_task_definition" {
  description = "Task definition family the service is created with: ECS takes its latest ACTIVE revision"
  type        = string
}

variable "desired_count" {
  description = "Desired count of running instances of the ECS service"
  type        = number
}

variable "subnet_ids" {
  description = "Subnets where each task gets its network interface"
  type        = list(string)
}

variable "security_group_id" {
  description = "Security group attached to the tasks"
  type        = string
}

variable "alb_security_group_id" {
  description = "Security group of the ALB, allowed into the tasks on container_port"
  type        = string
}

variable "manage_target_groups_role_arn" {
  description = "ARN of the IAM role that allows ECS to manage the target groups."
  type        = string
}

variable "alb_listener_rule" {
  description = "ARN of the listener rule that routes production traffic."
  type        = string
}

variable "green_target_group_arn" {
  description = "ARN of the alternate target group to use for Blue/Green deployments."
  type        = string
}

variable "alarm_names" {
  description = "CloudWatch alarms that ECS watches during a deployment; any of them in ALARM triggers a rollback"
  type        = list(string)
}
