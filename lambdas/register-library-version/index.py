import os
from datetime import datetime, timezone

import boto3
from boto3.dynamodb.conditions import Key

table = boto3.resource("dynamodb").Table(os.environ["TABLE_NAME"])


def handler(event, context):
    library = event["library"]
    version = event["version"]

    latest = table.query(
        KeyConditionExpression=Key("library").eq(library),
        ScanIndexForward=False,
        Limit=1,
    )["Items"]
    previous_version = latest[0]["version"] if latest else None

    # A retry of the last registration: the item is already there
    if previous_version == version:
        return {"registered": False, "library": library, "version": version}

    item = {
        "library": library,
        "published_at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "version": version,
    }
    if previous_version:
        item["previous_version"] = previous_version
    if "changes" in event:
        item["changes"] = event["changes"]

    table.put_item(Item=item)
    return {"registered": True, "item": item}
