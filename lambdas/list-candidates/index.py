import os

import boto3
from boto3.dynamodb.conditions import Key

dynamodb = boto3.resource("dynamodb")
libraries_table = dynamodb.Table(os.environ["LIBRARIES_TABLE_NAME"])
consumption_table = dynamodb.Table(os.environ["CONSUMPTION_TABLE_NAME"])
services_table = dynamodb.Table(os.environ["SERVICES_TABLE_NAME"])


def handler(event, context):
    publications = sorted(libraries_table.scan()["Items"], key=lambda item: item["published_at"])
    latest = {item["library"]: item["version"] for item in publications}

    services = {}
    deployments = {}
    for item in consumption_table.scan()["Items"]:
        service = item["service"]
        review = item.get("review", {})
        services[service] = {}
        for library, version in item.get("libraries", {}).items():
            if library in latest:
                cell = {
                    "current": version,
                    "latest": latest[library],
                    "status": "UP_TO_DATE" if version == latest[library] else "UPDATE_AVAILABLE",
                }
                if cell["status"] == "UPDATE_AVAILABLE" and review.get(library, {}).get("version") == latest[library]:
                    cell["failed"] = {"reason": review[library].get("reason", "")}
                services[service][library] = cell

        last = services_table.query(KeyConditionExpression=Key("service").eq(service), ScanIndexForward=False, Limit=1)["Items"]
        if last:
            deployments[service] = {"status": last[0]["status"], "deployed_at": last[0]["deployed_at"]}

    return {"libraries": sorted(latest), "services": services, "deployments": deployments}
