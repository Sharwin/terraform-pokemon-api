# Pokemón API — Terraform + Lambda (Python) + DynamoDB

## Overview

* **Region:** `us-east-1`
* **Resources:**

  * 1x **API Gateway REST API**
  * 4x **AWS Lambda** functions: `GET`, `POST`, `PUT`, `DELETE`
  * 1x **DynamoDB** table (`pokemon`)
  * **IAM** roles/policies for Lambda + API Gateway invoke permissions
* **API Paths**

  * `POST /pokemon` — create item
  * `GET /pokemon/{id}` — get one
  * `PUT /pokemon/{id}` — replace/update
  * `DELETE /pokemon/{id}` — delete one
  * `OPTIONS` on both resources for **CORS** (`*`)
* **Notes**

  * **No X-Ray. No CloudWatch Logs** (intentionally not granted; functions will run but won’t write logs).
  * DynamoDB billing mode: **PAY_PER_REQUEST** (on-demand).

---

## Project structure

```
pokemon-api/
├─ terraform/
│  ├─ main.tf
│  ├─ outputs.tf
│  └─ versions.tf
└─ lambdas/
   ├─ create_post.py
   ├─ read_get.py
   ├─ update_put.py
   └─ delete_delete.py
```