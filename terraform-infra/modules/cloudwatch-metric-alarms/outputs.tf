output "alarm_names" {
  description = "Names of the SLO alarms of each target group, keyed like target_group_arn_suffixes, for the alarms block of the ECS service behind it"
  value = {
    for target_group in keys(var.target_group_arn_suffixes) : target_group => [
      aws_cloudwatch_metric_alarm.target_5xx_rate[target_group].alarm_name,
      aws_cloudwatch_metric_alarm.target_latency[target_group].alarm_name,
    ]
  }
}

output "topic_arn" {
  description = "ARN of the SNS topic the alarms notify"
  value       = aws_sns_topic.alb_alarms.arn
}
