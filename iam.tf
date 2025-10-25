# ===================================
# IAM ROLE - LAMBDA BACKEND
# ===================================

resource "aws_iam_role" "lambda_backend_role" {
  name = "${var.project_name}-lambda-backend-role"
  
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_backend_basic" {
  role       = aws_iam_role.lambda_backend_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Si usas VPC, también necesitas:
# resource "aws_iam_role_policy_attachment" "lambda_backend_vpc" {
#   role       = aws_iam_role.lambda_backend_role.name
#   policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
# }

# ===================================
# IAM ROLE - LAMBDA EMAIL
# ===================================

resource "aws_iam_role" "lambda_email_role" {
  name = "${var.project_name}-lambda-email-role"
  
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_email_basic" {
  role       = aws_iam_role.lambda_email_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy" "lambda_email_sqs" {
  name = "${var.project_name}-lambda-email-sqs-policy"
  role = aws_iam_role.lambda_email_role.id
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "sqs:ReceiveMessage",
          "sqs:DeleteMessage",
          "sqs:GetQueueAttributes",
          "sqs:ChangeMessageVisibility"
        ]
        Resource = aws_sqs_queue.email_queue.arn
      }
    ]
  })
}

# ===================================
# IAM ROLE - API KEY AUTHORIZER
# ===================================

resource "aws_iam_role" "api_key_authorizer_role" {
  name = "${var.project_name}-api-key-authorizer-role"
  
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "api_key_authorizer_basic" {
  role       = aws_iam_role.api_key_authorizer_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}
