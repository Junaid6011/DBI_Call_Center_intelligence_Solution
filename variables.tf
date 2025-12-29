variable "aws_region" {
  type        = string
  description = "AWS region for deployment."
}

variable "project_name" {
  type        = string
  description = "Project name used in resource naming."
  default     = "dbi-call-intelligence"
}

variable "environment" {
  type        = string
  description = "Environment name. Example: dev, uat, prod."
  default     = "dev"
}

variable "enable_cloudtrail" { type = bool, default = true }
variable "enable_config"     { type = bool, default = true }
variable "enable_guardduty"  { type = bool, default = true }
variable "enable_budgets"    { type = bool, default = true }

variable "enable_datasync" {
  type        = bool
  description = "Creates DataSync resources. Note: the DataSync Agent is deployed on-prem, not via Terraform."
  default     = false
}

variable "raw_bucket_force_destroy"       { type = bool, default = false }
variable "processed_bucket_force_destroy" { type = bool, default = false }
variable "logs_bucket_force_destroy"      { type = bool, default = false }

variable "s3_raw_prefix" {
  type        = string
  description = "Prefix for raw call files."
  default     = "raw/"
}

variable "s3_processed_prefix" {
  type        = string
  description = "Prefix for processed outputs."
  default     = "processed/"
}

variable "athena_results_prefix" {
  type        = string
  description = "Prefix for Athena query results."
  default     = "athena-results/"
}

variable "glue_database_name" { type = string, default = "call_intelligence" }
variable "glue_table_prefix"  { type = string, default = "dbi_" }

variable "enable_eventbridge_schedule" {
  type        = bool
  description = "If true, run Step Functions on a schedule (batch-first)."
  default     = true
}

variable "eventbridge_schedule_expression" {
  type        = string
  description = "EventBridge schedule expression."
  default     = "rate(15 minutes)"
}

variable "lambda_runtime"         { type = string, default = "python3.12" }
variable "lambda_memory_mb"       { type = number, default = 512 }
variable "lambda_timeout_seconds" { type = number, default = 120 }

variable "budget_monthly_usd" { type = number, default = 25000 }
