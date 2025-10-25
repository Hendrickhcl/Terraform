# ===================================
# OUTPUTS
# ===================================

output "api_gateway_url" {
  description = "URL base del API Gateway"
  value       = aws_apigatewayv2_api.main.api_endpoint
}

output "api_gateway_stage_url" {
  description = "URL completa con stage (usar en BFF)"
  value       = "${aws_apigatewayv2_api.main.api_endpoint}/prod"
}

output "api_key" {
  description = "API Key generada (usar en BFF)"
  value       = random_password.api_key.result
  sensitive   = true
}

output "rds_address" {
  description = "Endpoint de RDS"
  value       = aws_db_instance.postgres.address
}

output "rds_port" {
  description = "Puerto de RDS"
  value       = aws_db_instance.postgres.port
}

output "sns_topic_arn" {
  description = "ARN del SNS Topic (usar en BFF)"
  value       = aws_sns_topic.email_topic.arn
}

output "sqs_queue_url" {
  description = "URL de la SQS Queue"
  value       = aws_sqs_queue.email_queue.url
}

output "sqs_queue_arn" {
  description = "ARN de la SQS Queue"
  value       = aws_sqs_queue.email_queue.arn
}

output "backend_lambda_name" {
  description = "Nombre de la Lambda del backend"
  value       = aws_lambda_function.backend.function_name
}

output "email_lambda_name" {
  description = "Nombre de la Lambda de email"
  value       = aws_lambda_function.email_lambda.function_name
}

output "backend_lambda_arn" {
  description = "ARN de la Lambda del backend"
  value       = aws_lambda_function.backend.arn
}

output "email_lambda_arn" {
  description = "ARN de la Lambda de email"
  value       = aws_lambda_function.email_lambda.arn
}
