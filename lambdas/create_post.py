import os
import json
import boto3
from botocore.exceptions import ClientError


def json_response(status_code, payload):
  return {
    "statusCode": status_code,
    "headers": {"Content-Type": "application/json"},
    "body": json.dumps(payload) if payload is not None else ""
  }


def handler(event, context):
  table_name = os.environ.get("TABLE_NAME")
  if not table_name:
    return json_response(500, {"error": "Server misconfiguration"})

  try:
    body_str = event.get("body") or "{}"
    body = json.loads(body_str)
  except Exception:
    return json_response(400, {"error": "Invalid JSON"})

  if not isinstance(body, dict) or not body.get("id"):
    return json_response(400, {"error": "'id' is required"})

  dynamodb = boto3.resource("dynamodb")
  table = dynamodb.Table(table_name)

  try:
    table.put_item(Item=body)
    return json_response(201, {"id": body.get("id")})
  except ClientError:
    return json_response(500, {"error": "Internal error"})
  except Exception:
    return json_response(500, {"error": "Internal error"})


