# ===================================
# VARIABLES GENERALES
# ===================================

variable "aws_region" {
  description = "Región de AWS"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Ambiente (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "project_name" {
  description = "Nombre del proyecto"
  type        = string
  default     = "tasks-email-system"
}

# ===================================
# LAMBDA BACKEND
# ===================================

variable "backend_lambda_zip" {
  description = "Ruta al ZIP de la Lambda del backend"
  type        = string
  default     = "../backend-lambda.zip"
}

variable "backend_lambda_handler" {
  description = "Handler de la Lambda del backend"
  type        = string
  default     = "lambda.handler" 
}

variable "backend_lambda_timeout" {
  description = "Timeout de la Lambda del backend (segundos)"
  type        = number
  default     = 30
}

variable "backend_lambda_memory" {
  description = "Memoria de la Lambda del backend (MB)"
  type        = number
  default     = 512
}

# ===================================
# LAMBDA EMAIL
# ===================================

variable "email_lambda_handler" {
  description = "Handler de la Lambda de email"
  type        = string
  default     = "index.handler"
}

variable "email_lambda_timeout" {
  description = "Timeout de la Lambda de email (segundos)"
  type        = number
  default     = 60
}

variable "email_lambda_memory" {
  description = "Memoria de la Lambda de email (MB)"
  type        = number
  default     = 256
}

# ===================================
# BASE DE DATOS
# ===================================

variable "db_host" {
  description = "Host de la base de datos"
  type        = string
  sensitive   = true
}

variable "db_port" {
  description = "Puerto de la base de datos"
  type        = string
  default     = "5432"
}

variable "db_username" {
  description = "Usuario de la base de datos"
  type        = string
  sensitive   = true
}

variable "db_password" {
  description = "Contraseña de la base de datos"
  type        = string
  sensitive   = true
}

variable "db_name" {
  description = "Nombre de la base de datos"
  type        = string
  default     = "task2"
}

# ===================================
# JWT
# ===================================

variable "jwt_secret" {
  description = "Secret para JWT"
  type        = string
  sensitive   = true
  default     = "change-this-in-production-super-secret-jwt-key"
}

variable "jwt_expiration" {
  description = "Expiración del JWT"
  type        = string
  default     = "7d"
}
