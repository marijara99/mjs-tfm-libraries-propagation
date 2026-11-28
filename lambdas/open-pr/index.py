import base64
import json
import os
import re
import time
import urllib.error
import urllib.request

import boto3

ORGANIZATION = os.environ["ORGANIZATION"]
PROJECT = os.environ["PROJECT"]
PAT = boto3.client("secretsmanager").get_secret_value(SecretId=os.environ["PAT_SECRET_ARN"])["SecretString"]
AUTHORIZATION = "Basic " + base64.b64encode(f":{PAT}".encode()).decode()


def handler(event, context):
    service = event["service"]
    repository = f"https://dev.azure.com/{ORGANIZATION}/{PROJECT}/_apis/git/repositories/{service}"

    main_commit = call("GET", f"{repository}/refs?filter=heads/main")["value"][0]["objectId"]
    package_json = call("GET", f"{repository}/items?path=/package.json&includeContent=true&$format=json")["content"]
    for library, version in event["versions"].items():
        package_json = re.sub(rf'("{re.escape(library)}"\s*:\s*")[^"]*"', rf'\g<1>{version}"', package_json)

    branch = f"refs/heads/tfm/update-{int(time.time())}"
    call("POST", f"{repository}/pushes", {
        "refUpdates": [{"name": branch, "oldObjectId": main_commit}],
        "commits": [{
            "comment": event["title"],
            "changes": [{
                "changeType": "edit",
                "item": {"path": "/package.json"},
                "newContent": {"content": package_json, "contentType": "rawtext"},
            }],
        }],
    })

    pull_request = call("POST", f"{repository}/pullrequests", {
        "sourceRefName": branch,
        "targetRefName": "refs/heads/main",
        "title": event["title"],
    })
    call("PATCH", f"{repository}/pullrequests/{pull_request['pullRequestId']}", {
        "autoCompleteSetBy": {"id": pull_request["createdBy"]["id"]},
        "completionOptions": {"deleteSourceBranch": True, "mergeStrategy": "squash"},
    })

    return {"service": service, "pullRequestId": pull_request["pullRequestId"], "branch": branch}


def call(method, url, body=None):
    request = urllib.request.Request(
        url + ("&" if "?" in url else "?") + "api-version=7.1",
        method=method,
        data=json.dumps(body).encode() if body is not None else None,
        headers={"Authorization": AUTHORIZATION, "Content-Type": "application/json"},
    )
    try:
        with urllib.request.urlopen(request) as response:
            return json.load(response)
    except urllib.error.HTTPError as error:
        raise RuntimeError(f"{method} {url} -> {error.code}: {error.read().decode()[:500]}")
