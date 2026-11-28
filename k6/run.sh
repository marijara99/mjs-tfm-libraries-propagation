#!/usr/bin/env bash
# Stop at the first failed command or unset variable.
# This guarantees that Terraform commands work
set -eu

REGION=eu-north-1
SERVICE="${1:?usage: run.sh <service> [duration]}"
DURATION="${2:-1m}"
ENV_DIR="$(cd "$(dirname "$0")/../terraform-infra/envs/dev" && pwd)"

CLUSTER=$(terraform -chdir="$ENV_DIR/base" output -raw ecs_cluster_name)
TASK_DEF=$(terraform -chdir="$ENV_DIR/base" output -raw k6_task_definition_arn)
SUBNET=$(terraform -chdir="$ENV_DIR/base" output -raw main_subnet_id)
SG=$(terraform -chdir="$ENV_DIR/base" output -raw k6_task_security_group_id)
ALB_DNS=$(terraform -chdir="$ENV_DIR/execution" output -raw alb_dns_name)

TARGET_URL="http://$ALB_DNS/$SERVICE/"
echo "Sending traffic to $SERVICE ($TARGET_URL) for $DURATION"

NETWORK_CONFIG=$(cat <<EOF
{
  "awsvpcConfiguration": {
    "subnets": ["$SUBNET"],
    "securityGroups": ["$SG"],
    "assignPublicIp": "DISABLED"
  }
}
EOF
)

OVERRIDES=$(cat <<EOF
{
  "containerOverrides": [
    {
      "name": "k6",
      "environment": [
        { "name": "TARGET_URL", "value": "$TARGET_URL" },
        { "name": "DURATION", "value": "$DURATION" }
      ]
    }
  ]
}
EOF
)

# If RunTask can't place the task, tasks comes back empty and the reason is in failures
TASK=$(aws ecs run-task \
  --region "$REGION" \
  --cluster "$CLUSTER" \
  --task-definition "$TASK_DEF" \
  --launch-type FARGATE \
  --network-configuration "$NETWORK_CONFIG" \
  --overrides "$OVERRIDES" \
  --query 'tasks[0].taskArn || failures' --output text)

if [[ "$TASK" != arn:* ]]; then
  echo "RunTask failed: $TASK" >&2
  exit 1
fi
echo "Task launched: $TASK"

echo "Waiting for the task to stop..."
# The waiter gives up after 10 minutes (100 checks, 6 s apart), so retry it for longer runs
until aws ecs wait tasks-stopped --region "$REGION" --cluster "$CLUSTER" --tasks "$TASK"; do :; done

# Log stream name: <awslogs-stream-prefix>/<container name>/<task id>
aws logs tail /ecs/tfm-dev-k6 --region "$REGION" \
  --log-stream-names "ecs/k6/${TASK##*/}" --since 1h --format short

aws ecs describe-tasks --region "$REGION" --cluster "$CLUSTER" --tasks "$TASK" \
  --query 'tasks[0].{status:lastStatus, stopCode:stopCode, reason:stoppedReason, exitCode:containers[0].exitCode}' \
  --output table
