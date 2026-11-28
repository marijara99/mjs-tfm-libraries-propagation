## ECS CLUSTER

resource "aws_ecs_cluster" "this" {
  name = "tfm-dev"

  tags = {
    Name = "tfm-dev"
  }
}
