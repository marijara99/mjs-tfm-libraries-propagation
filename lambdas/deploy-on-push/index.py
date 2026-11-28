import os

import boto3

ecs = boto3.client("ecs")
CLUSTER = os.environ["CLUSTER"]
ALB_DNS_NAME = os.environ["ALB_DNS_NAME"]


def handler(event, context):
    service = event["detail"]["repository-name"]
    digest = event["detail"]["image-digest"]
    image = f"{event['account']}.dkr.ecr.{event['region']}.amazonaws.com/{service}@{digest}"

    current_arn = ecs.describe_services(cluster=CLUSTER, services=[service])["services"][0]["taskDefinition"]
    family = current_arn.split("/")[-1].rsplit(":", 1)[0]
    task_definition = ecs.describe_task_definition(taskDefinition=family)["taskDefinition"]
    container = task_definition["containerDefinitions"][0]

    if container["image"] == image:
        return {"deployed": False, "service": service, "taskDefinition": task_definition["taskDefinitionArn"]}
    
    container["image"] = image

    # These fields are inferred, not requested, and have to be deleted
    for field in ("taskDefinitionArn", "revision", "status", "requiresAttributes",
                  "compatibilities", "registeredAt", "registeredBy", "deregisteredAt"):
        task_definition.pop(field, None)

    new_revision = ecs.register_task_definition(**task_definition)
    new_arn = new_revision["taskDefinition"]["taskDefinitionArn"]

    ecs.update_service(cluster=CLUSTER, service=service, taskDefinition=new_arn)
    k6_task = run_k6(service)
    return {"deployed": True, "service": service, "taskDefinition": new_arn, "k6Task": k6_task}


def run_k6(service):
    response = ecs.run_task(
        cluster=CLUSTER,
        startedBy=service,
        taskDefinition=os.environ["K6_TASK_DEFINITION"],
        launchType="FARGATE",
        networkConfiguration={
            "awsvpcConfiguration": {
                "subnets": [os.environ["K6_SUBNET"]],
                "securityGroups": [os.environ["K6_SECURITY_GROUP"]],
                "assignPublicIp": "DISABLED",
            }
        },
        overrides={
            "containerOverrides": [
                {
                    "name": os.environ["K6_CONTAINER"],
                    "environment": [
                        {"name": "TARGET_URL", "value": f"http://{ALB_DNS_NAME}/{service}/"},
                        {"name": "DURATION", "value": os.environ["K6_DURATION"]},
                    ],
                }
            ]
        },
    )
    if response["failures"]:
        raise RuntimeError(f"RunTask failed: {response['failures']}")
    return response["tasks"][0]["taskArn"]
