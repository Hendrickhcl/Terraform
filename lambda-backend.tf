resource "aws_lambda_function" "backend" {
  function_name = "${var.project_name}-backend"
  role          = aws_iam_role.lambda_backend_role.arn
  handler       = "lambda.handler"
  runtime       = "nodejs18.x"
  timeout       = var.backend_lambda_timeout
  memory_size   = var.backend_lambda_memory

  filename         = var.backend_lambda_zip
  source_code_hash = fileexists(var.backend_lambda_zip) ? filebase64sha256(var.backend_lambda_zip) : ""

  environment {
    variables = {
      NODE_ENV       = var.environment
      PORT           = "3000"
      DB_HOST        = aws_db_instance.postgres.address # ← IMPORTANTE: debe usar RDS
      DB_PORT        = "5432"
      DB_USERNAME    = var.db_username
      DB_PASSWORD    = var.db_password
      DB_DATABASE    = var.db_name
      JWT_SECRET     = var.jwt_secret
      JWT_EXPIRATION = var.jwt_expiration
    }
  }

  # Depender de RDS para que se cree primero
  depends_on = [aws_db_instance.postgres]
}

resource "aws_cloudwatch_log_group" "backend_lambda" {
  name              = "/aws/lambda/${aws_lambda_function.backend.function_name}"
  retention_in_days = 7
}
