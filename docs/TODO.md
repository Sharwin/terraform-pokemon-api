# Pokémon API — Concise TODOs (fewer phases, single `apply` oriented)

---

## Phase 1 — Scaffold & Terraform basics (easy)

* [x] **Repo & versions**

  * Structure matches spec; `versions.tf` pins Terraform + AWS provider.
  * `terraform fmt && terraform validate` pass.

* [x] **Provider/locals**

  * `provider "aws"` set to `us-east-1`.
  * Locals for name prefix and `TABLE_NAME="pokemon"`.

---

## Phase 2 — Core Infra (single plan) (easy → medium)

* [x] **DynamoDB table**

  * Table `pokemon`, PK `id` (S), `PAY_PER_REQUEST`, status `ACTIVE`.

* [x] **IAM roles & least-privilege policies**

  * Lambda trust policy only; **no CloudWatch Logs**.
  * Actions scoped per function to table ARN:

    * POST: `PutItem`; GET: `GetItem`; PUT: `UpdateItem` (or `PutItem`), DELETE: `DeleteItem`.

* [x] **Lambdas packaged**

  * Four Python handlers with `handler(event, context)`.
  * `archive_file` (or equivalent) zips created; env `TABLE_NAME` injected.

**Acceptance:** `terraform apply` creates table, roles/policies, and four Lambda ARNs without error. ✅

---

## Phase 3 — API Gateway + Integrations + CORS (medium)

* [x] **REST API & resources**

  * `/pokemon` and `/pokemon/{id}` plus `OPTIONS` on both.

* [x] **Lambda proxy integrations**

  * `POST`→create, `GET`→read, `PUT`→update, `DELETE`→delete.
  * `aws_lambda_permission` grants API Gateway invoke per function.

* [x] **CORS**

  * `OPTIONS` returns:

    * `Access-Control-Allow-Origin: *`
    * `Access-Control-Allow-Methods: GET,POST,PUT,DELETE,OPTIONS`
    * `Access-Control-Allow-Headers: *`

* [x] **Stage + outputs**

  * Stage `v1` deployed; output includes stage invoke URL.

**Acceptance:** `curl -X OPTIONS` returns headers above; Terraform outputs base URL. ✅

---

## Phase 4 — CRUD Logic & Behavioral Tests (medium)

* [x] **Implement handlers**

  * POST: validate body (`id` required), `PutItem`, return `201/200`.
  * GET: `GetItem`, `200` if found, else `404`.
  * PUT: `UpdateItem` (or full replace); document choice.
  * DELETE: `DeleteItem`, return `204/200`.

* [x] **Basic error handling (no logs)**

  * Bad JSON/validation → `400`.
  * Not found → `404`.
  * Fallback errors → `500` with generic JSON.
  * All responses: `Content-Type: application/json`.

* [x] **Manual happy-path**

  * POST `{ "id":"001","name":"Bulbasaur" }` → `201/200`.
  * GET `/pokemon/001` → `200` with item.
  * PUT updates reflected on next GET.
  * DELETE then GET → `404`.

**Acceptance:** All four calls succeed against the stage URL exactly as above. ✅

---

## Phase 5 — Hardening & Docs (hard, short)

* [x] **IAM tighten & review**

  * No `*` resources on DynamoDB; confirm **no** CloudWatch Logs permissions.

* [x] **Request validation**

  * Minimal schema checks (Gateway model or Lambda checks) for required fields.

* [x] **Outputs & README**

  * Outputs: API URL, Lambda ARNs, Table ARN/Name.
  * README: deploy/test/destroy, CORS details, no-logs caveat, PUT/POST semantics.

**Acceptance:** `terraform output` is useful; README enables a fresh deploy and test end-to-end. ✅

---

## Definition of Done

* [ ] One `terraform apply` brings up table, roles, Lambdas, API, CORS, and stage.
* [ ] CRUD works with DynamoDB on-demand; IAM is least-privilege; no logs granted.
* [ ] Clear outputs + docs for test and teardown.
