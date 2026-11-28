import json
import os

import boto3

ecs = boto3.client("ecs")
sns = boto3.client("sns")
table = boto3.resource("dynamodb").Table(os.environ["TABLE_NAME"])
CLUSTER = os.environ["CLUSTER"]
TOPIC_ARN = os.environ["TOPIC_ARN"]
RECENT_DEPLOYMENTS = 3

STATUS = {
    "PENDING": "IN_PROGRESS",
    "IN_PROGRESS": "IN_PROGRESS",
    "SUCCESSFUL": "SUCCESSFUL",
    "STOP_REQUESTED": "STOPPED",
    "STOPPED": "STOPPED",
    "ROLLBACK_REQUESTED": "FAILED",
    "ROLLBACK_IN_PROGRESS": "FAILED",
    "ROLLBACK_SUCCESSFUL": "FAILED",
    "ROLLBACK_FAILED": "ROLLBACK_FAILED",
}


def handler(event, context):
    print(json.dumps(event))
    service_arn = event["resources"][0]
    service = service_arn.split("/")[-1]

    deployments = ecs.list_service_deployments(cluster=CLUSTER, service=service_arn, maxResults=100)["serviceDeployments"]
    recent = sorted(deployments, key=lambda deployment: deployment["createdAt"], reverse=True)[:RECENT_DEPLOYMENTS]

    for deployment in recent:
        record(service, deployment)

    if event["detail"]["eventName"] != "SERVICE_DEPLOYMENT_IN_PROGRESS" and recent and STATUS.get(recent[0]["status"]) != "IN_PROGRESS":
        stop_k6(service)


def stop_k6(service):
    for task_arn in ecs.list_tasks(cluster=CLUSTER, startedBy=service)["taskArns"]:
        ecs.stop_task(cluster=CLUSTER, task=task_arn, reason=f"The deployment of {service} has finished")


def record(service, deployment):
    revision = ecs.describe_service_revisions(serviceRevisionArns=[deployment["targetServiceRevisionArn"]])["serviceRevisions"][0]
    if "containerImages" not in revision:
        return
    item = {
        "service": service,
        "deployed_at": deployment["createdAt"].strftime("%Y-%m-%dT%H:%M:%SZ"),
        "image_digest": revision["containerImages"][0]["imageDigest"],
        "status": STATUS.get(deployment["status"], deployment["status"]),
        "reason": deployment.get("statusReason", ""),
    }
    previous = table.put_item(Item=item, ReturnValues="ALL_OLD").get("Attributes", {})

    if item["status"] == "ROLLBACK_FAILED" and previous.get("status") != "ROLLBACK_FAILED":
        sns.publish(
            TopicArn=TOPIC_ARN,
            Subject=f"Rollback failed in {service}: human review needed",
            Message=(
                f"The deployment of {service} created at {item['deployed_at']} "
                f"(image {item['image_digest']}) failed and ECS could not roll it back.\n"
                f"Reason: {item['reason']}\n"
                "Check the service in ECS: there may be no healthy version running."
            ),
        )
