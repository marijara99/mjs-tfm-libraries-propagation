## CURRENT REGION

data "aws_region" "current" {}

## SECURITY GROUP OF THE ENDPOINTS

resource "aws_security_group" "this" {
  name        = "tfm-dev-endpoints-sg"
  description = "Allows HTTPS from ECS tasks that pull images or write logs through these endpoints"
  vpc_id      = var.vpc_id

  tags = {
    Name = "tfm-dev-endpoints-sg"
  }
}

## INBOUND RULE: HTTPS FROM THE TASKS

resource "aws_vpc_security_group_ingress_rule" "https_from_tasks" {
  for_each = toset(var.allowed_task_security_group_ids)

  security_group_id            = aws_security_group.this.id #
  referenced_security_group_id = each.value
  from_port                    = 443
  to_port                      = 443
  ip_protocol                  = "tcp"
}

## INTERFACE ENDPOINT: ECR API

resource "aws_vpc_endpoint" "ecr_api" {
  vpc_id              = var.vpc_id
  service_name        = "com.amazonaws.${data.aws_region.current.region}.ecr.api"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = [var.subnet_id]
  security_group_ids  = [aws_security_group.this.id]
  private_dns_enabled = true

  tags = {
    Name = "tfm-dev-ecr-api-endpoint"
  }
}

## INTERFACE ENDPOINT: ECR DOCKER REGISTRY

resource "aws_vpc_endpoint" "ecr_dkr" {
  vpc_id              = var.vpc_id
  service_name        = "com.amazonaws.${data.aws_region.current.region}.ecr.dkr"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = [var.subnet_id]
  security_group_ids  = [aws_security_group.this.id]
  private_dns_enabled = true

  tags = {
    Name = "tfm-dev-ecr-dkr-endpoint"
  }
}

## INTERFACE ENDPOINT: CLOUDWATCH LOGS

resource "aws_vpc_endpoint" "logs" {
  vpc_id              = var.vpc_id
  service_name        = "com.amazonaws.${data.aws_region.current.region}.logs"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = [var.subnet_id]
  security_group_ids  = [aws_security_group.this.id]
  private_dns_enabled = true

  tags = {
    Name = "tfm-dev-logs-endpoint"
  }
}
