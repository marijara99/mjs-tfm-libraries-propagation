import os

import boto3

table = boto3.resource("dynamodb").Table(os.environ["TABLE_NAME"])


def handler(event, context):
    table.update_item(
        Key={"service": event["service"]},
        UpdateExpression="SET libraries = :libraries",
        ExpressionAttributeValues={":libraries": event["dependencies"]},
    )
    return {"service": event["service"], "libraries": event["dependencies"]}
