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

  path_params = event.get("pathParameters") or {}
  item_id = path_params.get("id")
  if not item_id:
    return json_response(400, {"error": "Missing path parameter 'id'"})

  dynamodb = boto3.resource("dynamodb")
  table = dynamodb.Table(table_name)

  try:
    table.delete_item(Key={"id": item_id})
    return json_response(204, None)
  except ClientError:
    return json_response(500, {"error": "Internal error"})
  except Exception:
    return json_response(500, {"error": "Internal error"})


