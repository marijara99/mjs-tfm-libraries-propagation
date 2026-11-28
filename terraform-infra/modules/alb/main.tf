## INTERNAL APPLICATION LOAD BALANCER

resource "aws_lb" "this" {
  name               = "tfm-dev-alb"
  internal           = true
  load_balancer_type = "application"
  security_groups    = [aws_security_group.this.id]
  subnets            = var.subnets

  #Terraform destroy must apply here
  enable_deletion_protection = false

  tags = {
    Name = "tfm-dev-alb"
  }
}

## SECURITY GROUP OF THE ALB

resource "aws_security_group" "this" {
  name        = "tfm-dev-alb-sg"
  description = "Allow traffic from K6 task and outbound traffic to the ECS service target group"
  vpc_id      = var.vpc_id

  tags = {
    Name = "tfm-dev-alb-sg"
  }
}

## INBOUND RULE: HTTP FROM THE K6 TASKS

resource "aws_vpc_security_group_ingress_rule" "allow_k6_sg" {
  security_group_id            = aws_security_group.this.id
  referenced_security_group_id = var.k6_sg_id
  from_port                    = var.listener_port
  ip_protocol                  = "tcp"
  to_port                      = var.listener_port
}

## OUTBOUND RULE: TO THE TASKS OF EACH SERVICE

resource "aws_vpc_security_group_egress_rule" "allow_ecs_service_sg" {
  for_each = var.services

  security_group_id            = aws_security_group.this.id
  referenced_security_group_id = each.value.security_group_id
  from_port                    = each.value.container_port
  ip_protocol                  = "tcp"
  to_port                      = each.value.container_port
}

## BLUE TARGET GROUP OF EACH SERVICE

resource "aws_lb_target_group" "blue" {
  for_each = var.services

  name                 = "tfm-dev-${each.key}-blue-tg"
  target_type          = "ip"
  port                 = each.value.container_port
  protocol             = "HTTP"
  vpc_id               = var.vpc_id
  deregistration_delay = 30

  health_check {
    path    = "/health"
    matcher = "200"
  }

  tags = {
    Name = "tfm-dev-${each.key}-blue-tg"
  }
}

## GREEN TARGET GROUP OF EACH SERVICE

resource "aws_lb_target_group" "green" {
  for_each = var.services

  name                 = "tfm-dev-${each.key}-green-tg"
  target_type          = "ip"
  port                 = each.value.container_port
  protocol             = "HTTP"
  vpc_id               = var.vpc_id
  deregistration_delay = 30

  health_check {
    path    = "/health"
    matcher = "200"
  }

  tags = {
    Name = "tfm-dev-${each.key}-green-tg"
  }
}

## HTTP LISTENER, 404 BY DEFAULT

resource "aws_lb_listener" "this" {
  load_balancer_arn = aws_lb.this.arn
  port              = var.listener_port
  protocol          = "HTTP"
  default_action {
    type = "fixed-response"
    fixed_response {
      content_type = "text/plain"
      status_code  = "404"
    }
  }
  tags = {
    Name = "tfm-dev-alb-listener"
  }
}

## LISTENER RULE OF EACH SERVICE: WEIGHTS BETWEEN BLUE AND GREEN, SET BY ECS

resource "aws_lb_listener_rule" "this" {
  for_each = var.services

  listener_arn = aws_lb_listener.this.arn
  priority     = index(sort(keys(var.services)), each.key) + 1
  action {
    type = "forward"
    forward {
      target_group {
        arn    = aws_lb_target_group.blue[each.key].arn
        weight = 100
      }
      target_group {
        arn    = aws_lb_target_group.green[each.key].arn
        weight = 0
      }
    }

  }
  condition {
    path_pattern {
      values = ["/${each.key}*"]
    }
  }

  lifecycle {
    ignore_changes = [action]
  }

}




