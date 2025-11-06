# Pokémon API — Terraform + Lambda (Python) + DynamoDB

Region: us-east-1

## Prerequisites
- Terraform >= 1.9
- AWS credentials with permissions for DynamoDB, Lambda, API Gateway v1, and IAM
- macOS arm64 (or adapt Lambda runtime/arch accordingly)

## Deploy
```bash
cd terraform
terraform init
terraform apply -auto-approve
```

When done, get outputs:
```bash
terraform output
terraform output -raw api_base_url
```

## Test (happy path)
Set BASE_URL from outputs, then:
```bash
export BASE_URL="$(terraform output -raw api_base_url)"

# Create
curl -s -D - -X POST "$BASE_URL/pokemon" \
  -H "Content-Type: application/json" \
  --data '{"id":"001","name":"Bulbasaur"}'

# Read
curl -s -D - "$BASE_URL/pokemon/001"

# Update (partial update)
curl -s -D - -X PUT "$BASE_URL/pokemon/001" \
  -H "Content-Type: application/json" \
  --data '{"name":"Bulbasaur-upd"}'

# Read again
curl -s -D - "$BASE_URL/pokemon/001"

# Delete
curl -s -D - -X DELETE "$BASE_URL/pokemon/001"

# Read (404)
curl -s -D - "$BASE_URL/pokemon/001"
```

## CORS
Preflight is enabled on `/pokemon` and `/pokemon/{id}`:
- Access-Control-Allow-Origin: *
- Access-Control-Allow-Methods: GET,POST,PUT,DELETE,OPTIONS
- Access-Control-Allow-Headers: *

Quick check:
```bash
curl -s -D - -o /dev/null -X OPTIONS "$BASE_URL/pokemon" \
  -H "Origin: https://example.com" \
  -H "Access-Control-Request-Method: POST"
```

## Semantics
- POST: creates item; requires `id` in JSON body; returns 201.
- GET: returns 200 with item or 404 if not found.
- PUT: partial update (UpdateItem) of provided fields; returns 200 with updated item.
- DELETE: returns 204.

## Logging
Intentionally no CloudWatch Logs permissions are granted to Lambda. Handlers include minimal error responses but do not log.

## Destroy
```bash
cd terraform
terraform destroy -auto-approve
```


