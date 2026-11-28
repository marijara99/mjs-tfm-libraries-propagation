## AVAILABILITY ZONES AND REGION

data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_region" "current" {}

locals {
  azs = slice(data.aws_availability_zones.available.names, 0, 2)
}

## VPC

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "tfm-dev-vpc"
  }
}

## PRIVATE SUBNETS IN TWO AVAILABILITY ZONES

resource "aws_subnet" "main" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.main_subnet_cidr
  availability_zone = local.azs[0]

  tags = {
    Name = "tfm-dev-subnet-main"
  }
}

resource "aws_subnet" "secondary" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.secondary_subnet_cidr
  availability_zone = local.azs[1]

  tags = {
    Name = "tfm-dev-subnet-secondary"
  }
}

## PRIVATE ROUTE TABLE AND ITS ASSOCIATIONS

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "tfm-dev-rt-private"
  }
}

resource "aws_route_table_association" "main" {
  subnet_id      = aws_subnet.main.id
  route_table_id = aws_route_table.private.id
}

resource "aws_route_table_association" "secondary" {
  subnet_id      = aws_subnet.secondary.id
  route_table_id = aws_route_table.private.id
}

## GATEWAY ENDPOINT FOR S3

resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.main.id
  service_name      = "com.amazonaws.${data.aws_region.current.region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.private.id]

  tags = {
    Name = "tfm-dev-s3-gateway-endpoint"
  }
}
