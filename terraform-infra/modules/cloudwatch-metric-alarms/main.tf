## SNS TOPIC FOR THE ALARMS AND THE PROPAGATION NOTICES

resource "aws_sns_topic" "alb_alarms" {
  name = "tfm-dev-alb-alarm-notifications"

  tags = {
    "Name" = "tfm-dev-sns-topic-alb-alarms"
  }
}

## EMAIL SUBSCRIPTION TO THE TOPIC

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alb_alarms.arn
  protocol  = "email"
  endpoint  = var.notification_email
}

## SLO ALARM: 5XX RATE OF EACH TARGET GROUP

# One alarm per target group: they swap roles on every deployment,
# so the canary can land in either of them
resource "aws_cloudwatch_metric_alarm" "target_5xx_rate" {
  for_each = var.target_group_arn_suffixes

  alarm_name          = "tfm-dev-${each.key}-5xx-rate"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = var.evaluation_periods_5xx
  threshold           = var.threshold_5xx
  alarm_description   = "5xx rate in the ${each.key} target group exceeds ${var.threshold_5xx}% - Backend issue"
  alarm_actions       = [aws_sns_topic.alb_alarms.arn]
  ok_actions          = [aws_sns_topic.alb_alarms.arn]
  # No requests in the period (idle target group) means no data point
  treat_missing_data = "notBreaching"

  metric_query {
    id          = "error_rate"
    expression  = "100 * FILL(errors, 0) / requests"
    label       = "5xx rate (%)"
    return_data = true
  }

  # The ALB only publishes this metric in periods with at least one 5xx, hence FILL
  metric_query {
    id = "errors"

    metric {
      metric_name = "HTTPCode_Target_5XX_Count"
      namespace   = "AWS/ApplicationELB"
      period      = var.period_5xx
      stat        = "Sum"

      dimensions = {
        LoadBalancer = var.alb_arn_suffix
        TargetGroup  = each.value
      }
    }
  }

  metric_query {
    id = "requests"

    metric {
      metric_name = "RequestCount"
      namespace   = "AWS/ApplicationELB"
      period      = var.period_5xx
      stat        = "Sum"

      dimensions = {
        LoadBalancer = var.alb_arn_suffix
        TargetGroup  = each.value
      }
    }
  }
}

## SLO ALARM: P95 LATENCY OF EACH TARGET GROUP

resource "aws_cloudwatch_metric_alarm" "target_latency" {
  for_each = var.target_group_arn_suffixes

  alarm_name          = "tfm-dev-${each.key}-high-latency"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = var.evaluation_periods_p95
  metric_name         = "TargetResponseTime"
  namespace           = "AWS/ApplicationELB"
  period              = var.period_p95
  extended_statistic  = "p95"
  threshold           = var.threshold_p95
  alarm_description   = "p95 latency in the ${each.key} target group exceeds ${var.threshold_p95} seconds"
  alarm_actions       = [aws_sns_topic.alb_alarms.arn]
  ok_actions          = [aws_sns_topic.alb_alarms.arn]
  treat_missing_data  = "notBreaching"

  dimensions = {
    LoadBalancer = var.alb_arn_suffix
    TargetGroup  = each.value
  }
}
