## ECS SERVICE: CANARY DEPLOYMENTS WITH ROLLBACK BY CIRCUIT BREAKER OR ALARM

resource "aws_ecs_service" "this" {
  name                  = var.service_name
  cluster               = var.cluster_arn
  task_definition       = var.service_task_definition
  desired_count         = var.desired_count
  launch_type           = "FARGATE"
  wait_for_steady_state = true


  network_configuration {
    subnets          = var.subnet_ids
    security_groups  = [var.security_group_id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = var.blue_target_group_arn
    container_name   = var.container_name
    container_port   = var.container_port
    advanced_configuration {
      alternate_target_group_arn = var.green_target_group_arn
      production_listener_rule   = var.alb_listener_rule
      role_arn                   = var.manage_target_groups_role_arn
    }
  }

  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }
  alarms {
    alarm_names = var.alarm_names
    enable      = true
    rollback    = true
  }
  lifecycle {
    ignore_changes = [task_definition]
  }

  deployment_configuration {
    strategy             = "CANARY"
    bake_time_in_minutes = 3

    canary_configuration {
      canary_percent              = 10.0
      canary_bake_time_in_minutes = 5
    }
  }
}

## INBOUND RULE: TRAFFIC FROM THE ALB TO THE TASKS

resource "aws_vpc_security_group_ingress_rule" "allow_alb_sg" {
  security_group_id            = var.security_group_id
  referenced_security_group_id = var.alb_security_group_id
  from_port                    = var.container_port
  ip_protocol                  = "tcp"
  to_port                      = var.container_port
}
