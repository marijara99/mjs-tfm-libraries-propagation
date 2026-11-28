## INFRASTRUCTURE ROLE: LETS ECS SHIFT TRAFFIC IN THE ALB DURING DEPLOYMENTS

data "aws_iam_policy_document" "ecs-infrastructure-trust-policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ecs.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "this" {
  name               = "tfm-dev-ecs-for-elb-execution-role"
  assume_role_policy = data.aws_iam_policy_document.ecs-infrastructure-trust-policy.json
}

## AWS MANAGED POLICY FOR LOAD BALANCERS

resource "aws_iam_role_policy_attachment" "this" {
  role       = aws_iam_role.this.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonECSInfrastructureRolePolicyForLoadBalancers"
}
