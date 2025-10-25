# ===================================
# API GATEWAY HTTP API
# ===================================

resource "aws_apigatewayv2_api" "main" {
  name          = "${var.project_name}-api"
  protocol_type = "HTTP"
  description   = "API Gateway para el backend de tareas"
  
  cors_configuration {
    allow_origins     = ["*"]
    allow_methods     = ["GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"]
    allow_headers     = ["Content-Type", "Authorization", "x-api-key"]
    expose_headers    = ["Content-Length", "Date"]
    max_age           = 300
    allow_credentials = false
  }
}

# ===================================
# STAGE (PRODUCTION)
# ===================================

resource "aws_apigatewayv2_stage" "prod" {
  api_id      = aws_apigatewayv2_api.main.id
  name        = "prod"
  auto_deploy = true

  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.api_gateway.arn
    format = jsonencode({
      requestId              = "$context.requestId"
      sourceIp              = "$context.identity.sourceIp"
      requestTime           = "$context.requestTime"
      protocol              = "$context.protocol"
      httpMethod            = "$context.httpMethod"
      resourcePath          = "$context.resourcePath"
      routeKey              = "$context.routeKey"
      status                = "$context.status"
      responseLength        = "$context.responseLength"
      integrationErrorMessage = "$context.integrationErrorMessage"
    })
  }

  default_route_settings {
    throttling_burst_limit = 100
    throttling_rate_limit  = 50
  }
}

# ===================================
# INTEGRATION CON LAMBDA BACKEND
# ===================================

resource "aws_apigatewayv2_integration" "backend_lambda" {
  api_id           = aws_apigatewayv2_api.main.id
  integration_type = "AWS_PROXY"
  
  integration_uri        = aws_lambda_function.backend.invoke_arn
  integration_method     = "POST"
  payload_format_version = "2.0"
  timeout_milliseconds   = 30000
}

# ===================================
# AUTHORIZER - API KEY VALIDATION
# ===================================

resource "aws_apigatewayv2_authorizer" "api_key" {
  api_id           = aws_apigatewayv2_api.main.id
  authorizer_type  = "REQUEST"
  name             = "${var.project_name}-api-key-authorizer"
  
  authorizer_uri                    = aws_lambda_function.api_key_authorizer.invoke_arn
  authorizer_payload_format_version = "2.0"
  enable_simple_responses           = true
  
  identity_sources = ["$request.header.x-api-key"]
  
  authorizer_result_ttl_in_seconds = 300
}

# ===================================
# ROUTES PARA EL BACKEND
# ===================================

resource "aws_apigatewayv2_route" "backend_proxy" {
  api_id    = aws_apigatewayv2_api.main.id
  route_key = "ANY /api/{proxy+}"
  
  target = "integrations/${aws_apigatewayv2_integration.backend_lambda.id}"
  
  authorization_type = "CUSTOM"
  authorizer_id      = aws_apigatewayv2_authorizer.api_key.id
}

# ===================================
# LAMBDA AUTHORIZER PARA API KEY
# ===================================

resource "aws_lambda_function" "api_key_authorizer" {
  function_name = "${var.project_name}-api-key-authorizer"
  role         = aws_iam_role.api_key_authorizer_role.arn
  handler      = "index.handler"
  runtime      = "nodejs18.x"
  timeout      = 10
  memory_size  = 128
  
  filename         = data.archive_file.api_key_authorizer_zip.output_path
  source_code_hash = data.archive_file.api_key_authorizer_zip.output_base64sha256
  
  environment {
    variables = {
      API_KEY = random_password.api_key.result
    }
  }
}

# ===================================
# CÓDIGO DEL AUTHORIZER
# ===================================

data "archive_file" "api_key_authorizer_zip" {
  type        = "zip"
  output_path = "${path.module}/api-key-authorizer.zip"
  
  source {
    content  = <<-EOT
      exports.handler = async (event) => {
        console.log('🔐 Validando API Key...');
        console.log('Headers:', JSON.stringify(event.headers));
        
        const apiKey = event.headers['x-api-key'] || event.headers['X-Api-Key'];
        const expectedKey = process.env.API_KEY;
        
        if (!apiKey) {
          console.log('❌ API Key no proporcionada');
          return {
            isAuthorized: false
          };
        }
        
        if (apiKey === expectedKey) {
          console.log('✅ API Key válida');
          return {
            isAuthorized: true,
            context: {
              apiKeyValid: 'true'
            }
          };
        }
        
        console.log('❌ API Key inválida');
        return {
          isAuthorized: false
        };
      };
    EOT
    filename = "index.js"
  }
}

# ===================================
# GENERAR API KEY ALEATORIA
# ===================================

resource "random_password" "api_key" {
  length  = 32
  special = false
  upper   = true
  lower   = true
  numeric = true
}

# ===================================
# PERMISOS PARA API GATEWAY
# ===================================

resource "aws_lambda_permission" "api_gateway_backend" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.backend.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.main.execution_arn}/*/*"
}

resource "aws_lambda_permission" "api_gateway_authorizer" {
  statement_id  = "AllowAPIGatewayInvokeAuthorizer"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.api_key_authorizer.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.main.execution_arn}/authorizers/${aws_apigatewayv2_authorizer.api_key.id}"
}
