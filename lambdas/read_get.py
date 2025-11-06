import os
import json
import boto3
from botocore.exceptions import ClientError
from decimal import Decimal


def json_response(status_code, payload):
  return {
    "statusCode": status_code,
    "headers": {"Content-Type": "application/json"},
    "body": json.dumps(payload, default=_json_default) if payload is not None else ""
  }


def _json_default(o):
  if isinstance(o, Decimal):
    return float(o)
  raise TypeError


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
    resp = table.get_item(Key={"id": item_id})
    item = resp.get("Item")
    if not item:
      return json_response(404, {"error": "Not found"})
    return json_response(200, item)
  except ClientError:
    return json_response(500, {"error": "Internal error"})
  except Exception:
    return json_response(500, {"error": "Internal error"})


