# ===================================
# CLOUDWATCH LOG GROUP - API GATEWAY
# ===================================

resource "aws_cloudwatch_log_group" "api_gateway" {
  name              = "/aws/apigateway/${var.project_name}"
  retention_in_days = 7
}
