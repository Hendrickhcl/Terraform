# ===================================
# SNS TOPIC
# ===================================

resource "aws_sns_topic" "email_topic" {
  name = "${var.project_name}-email-topic"

  tags = {
    Name        = "${var.project_name}-email-topic"
    Environment = var.environment
  }
}

# ===================================
# SQS QUEUE
# ===================================

resource "aws_sqs_queue" "email_queue" {
  name                       = "${var.project_name}-email-queue"
  delay_seconds              = 0
  max_message_size           = 262144
  message_retention_seconds  = 345600 # 4 días
  receive_wait_time_seconds  = 10
  visibility_timeout_seconds = 60

  tags = {
    Name        = "${var.project_name}-email-queue"
    Environment = var.environment
  }
}

# ===================================
# SQS QUEUE POLICY - Permitir que SNS publique
# ===================================

resource "aws_sqs_queue_policy" "email_queue_policy" {
  queue_url = aws_sqs_queue.email_queue.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "sns.amazonaws.com"
        }
        Action   = "sqs:SendMessage"
        Resource = aws_sqs_queue.email_queue.arn
        Condition = {
          ArnEquals = {
            "aws:SourceArn" = aws_sns_topic.email_topic.arn
          }
        }
      }
    ]
  })
}

# ===================================
# SNS SUBSCRIPTION - SNS → SQS
# ===================================

resource "aws_sns_topic_subscription" "email_sqs_subscription" {
  topic_arn = aws_sns_topic.email_topic.arn
  protocol  = "sqs"
  endpoint  = aws_sqs_queue.email_queue.arn

  depends_on = [aws_sqs_queue_policy.email_queue_policy]
}
