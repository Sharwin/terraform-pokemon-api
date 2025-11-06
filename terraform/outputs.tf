output "api_base_url" {
  description = "Base invoke URL for API stage"
  value       = "https://${aws_api_gateway_rest_api.pokemon.id}.execute-api.${data.aws_region.current.name}.amazonaws.com/${aws_api_gateway_stage.v1.stage_name}"
}

output "table_name" {
  description = "DynamoDB table name"
  value       = aws_dynamodb_table.pokemon.name
}

output "table_arn" {
  description = "DynamoDB table ARN"
  value       = aws_dynamodb_table.pokemon.arn
}

output "lambda_create_post_arn" {
  description = "Lambda ARN for POST /pokemon"
  value       = aws_lambda_function.create_post.arn
}

output "lambda_read_get_arn" {
  description = "Lambda ARN for GET /pokemon/{id}"
  value       = aws_lambda_function.read_get.arn
}

output "lambda_update_put_arn" {
  description = "Lambda ARN for PUT /pokemon/{id}"
  value       = aws_lambda_function.update_put.arn
}

output "lambda_delete_delete_arn" {
  description = "Lambda ARN for DELETE /pokemon/{id}"
  value       = aws_lambda_function.delete_delete.arn
}


