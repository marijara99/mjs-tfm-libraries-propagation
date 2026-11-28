output "blue_target_group_arns" {
  description = "ARN of each service's blue target group, keyed by service"
  value       = { for service, tg in aws_lb_target_group.blue : service => tg.arn }
}

output "green_target_group_arns" {
  description = "ARN of each service's green target group, keyed by service"
  value       = { for service, tg in aws_lb_target_group.green : service => tg.arn }
}

output "listener_rule_arns" {
  description = "ARN of each service's listener rule, the production rule its canary shifts, keyed by service"
  value       = { for service, rule in aws_lb_listener_rule.this : service => rule.arn }
}

output "security_group_id" {
  description = "Security group of the ALB, allowed into the ECS service tasks"
  value       = aws_security_group.this.id
}

output "dns_name" {
  description = "Internal DNS name of the ALB, the address k6 sends requests to"
  value       = aws_lb.this.dns_name
}

output "arn_suffix" {
  description = "ARN suffix of the ALB, used as the LoadBalancer dimension of its CloudWatch metrics"
  value       = aws_lb.this.arn_suffix
}

output "target_group_arn_suffixes" {
  description = "ARN suffix of every target group, keyed <service>-blue and <service>-green, used as the TargetGroup dimension of its CloudWatch metrics"
  value = merge(
    { for service, tg in aws_lb_target_group.blue : "${service}-blue" => tg.arn_suffix },
    { for service, tg in aws_lb_target_group.green : "${service}-green" => tg.arn_suffix },
  )
}
