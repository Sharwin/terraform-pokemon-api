provider "aws" {
  region = "us-east-1"
}

locals {
  project_name_prefix = "pokemon-api"
  TABLE_NAME          = "pokemon"
}

data "aws_region" "current" {}

resource "aws_dynamodb_table" "pokemon" {
  name         = local.TABLE_NAME
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id"

  attribute {
    name = "id"
    type = "S"
  }
}

data "archive_file" "create_post" {
  type        = "zip"
  source_file = "${path.module}/../lambdas/create_post.py"
  output_path = "${path.module}/../build/create_post.zip"
}

data "archive_file" "read_get" {
  type        = "zip"
  source_file = "${path.module}/../lambdas/read_get.py"
  output_path = "${path.module}/../build/read_get.zip"
}

data "archive_file" "update_put" {
  type        = "zip"
  source_file = "${path.module}/../lambdas/update_put.py"
  output_path = "${path.module}/../build/update_put.zip"
}

data "archive_file" "delete_delete" {
  type        = "zip"
  source_file = "${path.module}/../lambdas/delete_delete.py"
  output_path = "${path.module}/../build/delete_delete.zip"
}

resource "aws_iam_role" "create_post" {
  name = "${local.project_name_prefix}-create-post-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Action    = "sts:AssumeRole",
      Effect    = "Allow",
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy" "create_post_ddb" {
  name = "${local.project_name_prefix}-create-post-ddb"
  role = aws_iam_role.create_post.id
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect   = "Allow",
      Action   = ["dynamodb:PutItem"],
      Resource = aws_dynamodb_table.pokemon.arn
    }]
  })
}

resource "aws_lambda_function" "create_post" {
  function_name = "${local.project_name_prefix}-create-post"
  role          = aws_iam_role.create_post.arn
  handler       = "create_post.handler"
  runtime       = "python3.12"
  architectures = ["arm64"]

  filename         = data.archive_file.create_post.output_path
  source_code_hash = data.archive_file.create_post.output_base64sha256

  environment {
    variables = {
      TABLE_NAME = local.TABLE_NAME
    }
  }
}

resource "aws_iam_role" "read_get" {
  name = "${local.project_name_prefix}-read-get-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Action    = "sts:AssumeRole",
      Effect    = "Allow",
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy" "read_get_ddb" {
  name = "${local.project_name_prefix}-read-get-ddb"
  role = aws_iam_role.read_get.id
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect   = "Allow",
      Action   = ["dynamodb:GetItem"],
      Resource = aws_dynamodb_table.pokemon.arn
    }]
  })
}

resource "aws_lambda_function" "read_get" {
  function_name = "${local.project_name_prefix}-read-get"
  role          = aws_iam_role.read_get.arn
  handler       = "read_get.handler"
  runtime       = "python3.12"
  architectures = ["arm64"]

  filename         = data.archive_file.read_get.output_path
  source_code_hash = data.archive_file.read_get.output_base64sha256

  environment {
    variables = {
      TABLE_NAME = local.TABLE_NAME
    }
  }
}

resource "aws_iam_role" "update_put" {
  name = "${local.project_name_prefix}-update-put-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Action    = "sts:AssumeRole",
      Effect    = "Allow",
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy" "update_put_ddb" {
  name = "${local.project_name_prefix}-update-put-ddb"
  role = aws_iam_role.update_put.id
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect   = "Allow",
      Action   = ["dynamodb:UpdateItem"],
      Resource = aws_dynamodb_table.pokemon.arn
    }]
  })
}

resource "aws_lambda_function" "update_put" {
  function_name = "${local.project_name_prefix}-update-put"
  role          = aws_iam_role.update_put.arn
  handler       = "update_put.handler"
  runtime       = "python3.12"
  architectures = ["arm64"]

  filename         = data.archive_file.update_put.output_path
  source_code_hash = data.archive_file.update_put.output_base64sha256

  environment {
    variables = {
      TABLE_NAME = local.TABLE_NAME
    }
  }
}

resource "aws_iam_role" "delete_delete" {
  name = "${local.project_name_prefix}-delete-delete-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Action    = "sts:AssumeRole",
      Effect    = "Allow",
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy" "delete_delete_ddb" {
  name = "${local.project_name_prefix}-delete-delete-ddb"
  role = aws_iam_role.delete_delete.id
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect   = "Allow",
      Action   = ["dynamodb:DeleteItem"],
      Resource = aws_dynamodb_table.pokemon.arn
    }]
  })
}

resource "aws_lambda_function" "delete_delete" {
  function_name = "${local.project_name_prefix}-delete-delete"
  role          = aws_iam_role.delete_delete.arn
  handler       = "delete_delete.handler"
  runtime       = "python3.12"
  architectures = ["arm64"]

  filename         = data.archive_file.delete_delete.output_path
  source_code_hash = data.archive_file.delete_delete.output_base64sha256

  environment {
    variables = {
      TABLE_NAME = local.TABLE_NAME
    }
  }
}

resource "aws_api_gateway_rest_api" "pokemon" {
  name = "${local.project_name_prefix}-api"
}

resource "aws_api_gateway_resource" "pokemon" {
  rest_api_id = aws_api_gateway_rest_api.pokemon.id
  parent_id   = aws_api_gateway_rest_api.pokemon.root_resource_id
  path_part   = "pokemon"
}

resource "aws_api_gateway_resource" "pokemon_id" {
  rest_api_id = aws_api_gateway_rest_api.pokemon.id
  parent_id   = aws_api_gateway_resource.pokemon.id
  path_part   = "{id}"
}

# Methods
resource "aws_api_gateway_method" "post_pokemon" {
  rest_api_id   = aws_api_gateway_rest_api.pokemon.id
  resource_id   = aws_api_gateway_resource.pokemon.id
  http_method   = "POST"
  authorization = "NONE"
}

resource "aws_api_gateway_method" "get_pokemon_id" {
  rest_api_id   = aws_api_gateway_rest_api.pokemon.id
  resource_id   = aws_api_gateway_resource.pokemon_id.id
  http_method   = "GET"
  authorization = "NONE"
}

resource "aws_api_gateway_method" "put_pokemon_id" {
  rest_api_id   = aws_api_gateway_rest_api.pokemon.id
  resource_id   = aws_api_gateway_resource.pokemon_id.id
  http_method   = "PUT"
  authorization = "NONE"
}

resource "aws_api_gateway_method" "delete_pokemon_id" {
  rest_api_id   = aws_api_gateway_rest_api.pokemon.id
  resource_id   = aws_api_gateway_resource.pokemon_id.id
  http_method   = "DELETE"
  authorization = "NONE"
}

# Integrations (Lambda proxy)
resource "aws_api_gateway_integration" "post_pokemon" {
  rest_api_id             = aws_api_gateway_rest_api.pokemon.id
  resource_id             = aws_api_gateway_resource.pokemon.id
  http_method             = aws_api_gateway_method.post_pokemon.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = "arn:aws:apigateway:${data.aws_region.current.name}:lambda:path/2015-03-31/functions/${aws_lambda_function.create_post.arn}/invocations"
}

resource "aws_api_gateway_integration" "get_pokemon_id" {
  rest_api_id             = aws_api_gateway_rest_api.pokemon.id
  resource_id             = aws_api_gateway_resource.pokemon_id.id
  http_method             = aws_api_gateway_method.get_pokemon_id.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = "arn:aws:apigateway:${data.aws_region.current.name}:lambda:path/2015-03-31/functions/${aws_lambda_function.read_get.arn}/invocations"
}

resource "aws_api_gateway_integration" "put_pokemon_id" {
  rest_api_id             = aws_api_gateway_rest_api.pokemon.id
  resource_id             = aws_api_gateway_resource.pokemon_id.id
  http_method             = aws_api_gateway_method.put_pokemon_id.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = "arn:aws:apigateway:${data.aws_region.current.name}:lambda:path/2015-03-31/functions/${aws_lambda_function.update_put.arn}/invocations"
}

resource "aws_api_gateway_integration" "delete_pokemon_id" {
  rest_api_id             = aws_api_gateway_rest_api.pokemon.id
  resource_id             = aws_api_gateway_resource.pokemon_id.id
  http_method             = aws_api_gateway_method.delete_pokemon_id.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = "arn:aws:apigateway:${data.aws_region.current.name}:lambda:path/2015-03-31/functions/${aws_lambda_function.delete_delete.arn}/invocations"
}

# Permissions for API Gateway to invoke Lambdas
resource "aws_lambda_permission" "apigw_invoke_create" {
  statement_id  = "AllowAPIGatewayInvokeCreate"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.create_post.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.pokemon.execution_arn}/*/*"
}

resource "aws_lambda_permission" "apigw_invoke_read" {
  statement_id  = "AllowAPIGatewayInvokeRead"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.read_get.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.pokemon.execution_arn}/*/*"
}

resource "aws_lambda_permission" "apigw_invoke_update" {
  statement_id  = "AllowAPIGatewayInvokeUpdate"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.update_put.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.pokemon.execution_arn}/*/*"
}

resource "aws_lambda_permission" "apigw_invoke_delete" {
  statement_id  = "AllowAPIGatewayInvokeDelete"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.delete_delete.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.pokemon.execution_arn}/*/*"
}

# CORS for /pokemon
resource "aws_api_gateway_method" "options_pokemon" {
  rest_api_id   = aws_api_gateway_rest_api.pokemon.id
  resource_id   = aws_api_gateway_resource.pokemon.id
  http_method   = "OPTIONS"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "options_pokemon" {
  rest_api_id = aws_api_gateway_rest_api.pokemon.id
  resource_id = aws_api_gateway_resource.pokemon.id
  http_method = aws_api_gateway_method.options_pokemon.http_method
  type        = "MOCK"

  request_templates = {
    "application/json" = "{\"statusCode\": 200}"
  }
}

resource "aws_api_gateway_method_response" "options_pokemon_200" {
  rest_api_id = aws_api_gateway_rest_api.pokemon.id
  resource_id = aws_api_gateway_resource.pokemon.id
  http_method = aws_api_gateway_method.options_pokemon.http_method
  status_code = "200"

  response_parameters = {
    "method.response.header.Access-Control-Allow-Origin"  = true,
    "method.response.header.Access-Control-Allow-Methods" = true,
    "method.response.header.Access-Control-Allow-Headers" = true
  }
}

resource "aws_api_gateway_integration_response" "options_pokemon_200" {
  rest_api_id = aws_api_gateway_rest_api.pokemon.id
  resource_id = aws_api_gateway_resource.pokemon.id
  http_method = aws_api_gateway_method.options_pokemon.http_method
  status_code = aws_api_gateway_method_response.options_pokemon_200.status_code

  response_parameters = {
    "method.response.header.Access-Control-Allow-Origin"  = "'*'",
    "method.response.header.Access-Control-Allow-Methods" = "'GET,POST,PUT,DELETE,OPTIONS'",
    "method.response.header.Access-Control-Allow-Headers" = "'*'"
  }
}

# CORS for /pokemon/{id}
resource "aws_api_gateway_method" "options_pokemon_id" {
  rest_api_id   = aws_api_gateway_rest_api.pokemon.id
  resource_id   = aws_api_gateway_resource.pokemon_id.id
  http_method   = "OPTIONS"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "options_pokemon_id" {
  rest_api_id = aws_api_gateway_rest_api.pokemon.id
  resource_id = aws_api_gateway_resource.pokemon_id.id
  http_method = aws_api_gateway_method.options_pokemon_id.http_method
  type        = "MOCK"

  request_templates = {
    "application/json" = "{\"statusCode\": 200}"
  }
}

resource "aws_api_gateway_method_response" "options_pokemon_id_200" {
  rest_api_id = aws_api_gateway_rest_api.pokemon.id
  resource_id = aws_api_gateway_resource.pokemon_id.id
  http_method = aws_api_gateway_method.options_pokemon_id.http_method
  status_code = "200"

  response_parameters = {
    "method.response.header.Access-Control-Allow-Origin"  = true,
    "method.response.header.Access-Control-Allow-Methods" = true,
    "method.response.header.Access-Control-Allow-Headers" = true
  }
}

resource "aws_api_gateway_integration_response" "options_pokemon_id_200" {
  rest_api_id = aws_api_gateway_rest_api.pokemon.id
  resource_id = aws_api_gateway_resource.pokemon_id.id
  http_method = aws_api_gateway_method.options_pokemon_id.http_method
  status_code = aws_api_gateway_method_response.options_pokemon_id_200.status_code

  response_parameters = {
    "method.response.header.Access-Control-Allow-Origin"  = "'*'",
    "method.response.header.Access-Control-Allow-Methods" = "'GET,POST,PUT,DELETE,OPTIONS'",
    "method.response.header.Access-Control-Allow-Headers" = "'*'"
  }
}

resource "aws_api_gateway_deployment" "pokemon" {
  rest_api_id = aws_api_gateway_rest_api.pokemon.id
  triggers = {
    redeploy_hash = sha1(jsonencode({
      resources = [
        aws_api_gateway_method.post_pokemon.id,
        aws_api_gateway_method.get_pokemon_id.id,
        aws_api_gateway_method.put_pokemon_id.id,
        aws_api_gateway_method.delete_pokemon_id.id,
        aws_api_gateway_method.options_pokemon.id,
        aws_api_gateway_method.options_pokemon_id.id,
        aws_api_gateway_integration.post_pokemon.id,
        aws_api_gateway_integration.get_pokemon_id.id,
        aws_api_gateway_integration.put_pokemon_id.id,
        aws_api_gateway_integration.delete_pokemon_id.id,
        aws_api_gateway_integration.options_pokemon.id,
        aws_api_gateway_integration.options_pokemon_id.id
      ]
    }))
  }
  depends_on = [
    aws_api_gateway_integration.post_pokemon,
    aws_api_gateway_integration.get_pokemon_id,
    aws_api_gateway_integration.put_pokemon_id,
    aws_api_gateway_integration.delete_pokemon_id,
    aws_api_gateway_integration.options_pokemon,
    aws_api_gateway_integration.options_pokemon_id
  ]
}

resource "aws_api_gateway_stage" "v1" {
  rest_api_id   = aws_api_gateway_rest_api.pokemon.id
  deployment_id = aws_api_gateway_deployment.pokemon.id
  stage_name    = "v1"
}


