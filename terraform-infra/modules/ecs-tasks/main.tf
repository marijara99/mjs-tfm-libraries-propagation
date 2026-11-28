## CURRENT REGION

data "aws_region" "current" {}

## TASK ROLE

data "aws_iam_policy_document" "ecs_tasks_trust" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "task" {
  name               = "tfm-dev-${var.family_name}-task-role"
  assume_role_policy = data.aws_iam_policy_document.ecs_tasks_trust.json
}

## LOG GROUP OF THE TASK, WITH RETENTION

resource "aws_cloudwatch_log_group" "this" {
  name              = "/ecs/tfm-dev-${var.family_name}"
  retention_in_days = var.logs_retention_in_days

  tags = {
    Name = "tfm-dev-${var.family_name}-cw-log-group"
  }
}

## FARGATE TASK DEFINITION

resource "aws_ecs_task_definition" "test" {
  family                   = var.family_name
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.cpu
  memory                   = var.memory
  execution_role_arn       = var.execution_role_arn
  task_role_arn            = aws_iam_role.task.arn
  network_mode             = "awsvpc"
  container_definitions = jsonencode([
    {
      name      = var.image_name
      image     = "${var.ecr_repo}@${var.ecr_image}"
      cpu       = var.cpu
      memory    = var.memory
      essential = true
      # Empty for k6: the provider treats an empty list as no portMappings
      portMappings = [for port in var.container_ports : { containerPort = port, protocol = "tcp" }]
      environment  = [for port in var.container_ports : { name = "PORT", value = tostring(port) }]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = aws_cloudwatch_log_group.this.name
          awslogs-region        = data.aws_region.current.region
          awslogs-stream-prefix = "ecs"
        }
      }
    }
  ])
}

## SECURITY GROUP OF THE TASKS

resource "aws_security_group" "this" {
  name        = "tfm-dev-${var.family_name}-sg"
  description = "ECS task ${var.family_name}: inbound added by whoever reaches it, all outbound"
  vpc_id      = var.vpc_id

  tags = {
    Name = "tfm-dev-${var.family_name}-sg"
  }
}

## OUTBOUND RULE: ALL TRAFFIC

resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4" {
  security_group_id = aws_security_group.this.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
  description       = "Allow all outbound IPv4 traffic"
}

# Not used: this data source calls RunTask on every read, 
# including "terraform plan", so it would relaunch the task each 
# time any other change in this root is planned. 
# The test task is run manually with "aws ecs run-task" 
# instead (see LEARNINGS.md).
#
# data "aws_ecs_task_execution" "this" {
#   cluster         = var.cluster_id
#   task_definition = aws_ecs_task_definition.test.arn
#   desired_count   = 1
#   launch_type     = "FARGATE"
#
#   network_configuration {
#     subnets          = [var.subnet_id]
#     security_groups  = [aws_security_group.this.id]
#     assign_public_ip = false
#   }
# }