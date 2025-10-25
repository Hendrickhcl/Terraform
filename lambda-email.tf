# ===================================
# LAMBDA FUNCTION - EMAIL PROCESSOR
# ===================================

resource "aws_lambda_function" "email_lambda" {
  filename      = "${path.module}/../email-lambda.zip"
  function_name = "${var.project_name}-email-lambda"
  role          = aws_iam_role.lambda_email_role.arn
  handler       = "index.handler"
  runtime       = "nodejs18.x"
  timeout       = 30
  memory_size   = 256

  source_code_hash = filebase64sha256("${path.module}/../email-lambda.zip")

  environment {
    variables = {
      NODE_ENV      = var.environment
      SQS_QUEUE_URL = aws_sqs_queue.email_queue.url
    }
  }

  tags = {
    Name        = "${var.project_name}-email-lambda"
    Environment = var.environment
  }
}

# ===================================
# EVENT SOURCE MAPPING - SQS → LAMBDA
# ===================================

resource "aws_lambda_event_source_mapping" "sqs_to_lambda" {
  event_source_arn = aws_sqs_queue.email_queue.arn
  function_name    = aws_lambda_function.email_lambda.arn
  batch_size       = 10
  enabled          = true

  depends_on = [
    aws_iam_role_policy.lambda_email_sqs
  ]
}

# ===================================
# CLOUDWATCH LOG GROUP
# ===================================

resource "aws_cloudwatch_log_group" "email_lambda_logs" {
  name              = "/aws/lambda/${aws_lambda_function.email_lambda.function_name}"
  retention_in_days = 7

  tags = {
    Name        = "${var.project_name}-email-lambda-logs"
    Environment = var.environment
  }
}
