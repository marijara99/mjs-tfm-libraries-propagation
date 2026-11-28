variable "alb_arn_suffix" {
  description = "ARN suffix of the ALB, the form the LoadBalancer dimension expects (e.g. app/tfm-dev-alb/1234567890)"
  type        = string
}

variable "target_group_arn_suffixes" {
  description = "ARN suffixes of the target groups to watch, keyed by name (e.g. blue, green); each one gets its own alarms"
  type        = map(string)
}

variable "period_5xx" {
  description = "The period in seconds over which 5xx responses and requests are summed to compute the rate"
  type        = number
}

variable "period_p95" {
  description = "The period in seconds over which the p95 statistic is computed"
  type        = number
}

variable "threshold_5xx" {
  description = "The percentage of 5xx responses per period against which the rate is compared (e.g. 5 for 5%)"
  type        = number
}

variable "threshold_p95" {
  description = "The latency in seconds against which the p95 statistic is compared (e.g. 0.5 for 500 ms)"
  type        = number
}

variable "evaluation_periods_5xx" {
  description = "The number of periods over which 5xx data is compared to the specified threshold"
  type        = number
}

variable "evaluation_periods_p95" {
  description = "The number of periods over which p95 data is compared to the specified threshold"
  type        = number
}

variable "notification_email" {
  description = "Email subscribed to the topic; AWS sends it a confirmation link first"
  type        = string
  sensitive   = true
}
