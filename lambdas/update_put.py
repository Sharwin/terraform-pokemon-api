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

  try:
    body_str = event.get("body") or "{}"
    body = json.loads(body_str)
  except Exception:
    return json_response(400, {"error": "Invalid JSON"})

  if not isinstance(body, dict):
    return json_response(400, {"error": "Invalid body"})

  update_fields = {k: v for (k, v) in body.items() if k != "id"}
  if not update_fields:
    return json_response(400, {"error": "No updatable fields provided"})

  expr_names = {f"#n_{i}": k for i, k in enumerate(update_fields.keys())}
  expr_values = {f":v_{i}": v for i, v in enumerate(update_fields.values())}
  set_expr = ", ".join([f"{name} = {value}" for (name, value) in zip(expr_names.keys(), expr_values.keys())])

  dynamodb = boto3.resource("dynamodb")
  table = dynamodb.Table(table_name)

  try:
    resp = table.update_item(
      Key={"id": item_id},
      UpdateExpression=f"SET {set_expr}",
      ExpressionAttributeNames=expr_names,
      ExpressionAttributeValues=expr_values,
      ReturnValues="ALL_NEW"
    )
    return json_response(200, resp.get("Attributes", {}))
  except ClientError:
    return json_response(500, {"error": "Internal error"})
  except Exception:
    return json_response(500, {"error": "Internal error"})


