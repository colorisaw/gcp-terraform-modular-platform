variable "project_id" {
  description = "GCP project ID."
  type        = string
}

variable "environment" {
  description = "Environment name (I.e.: stg, prd, dev)."
  type        = string
}

variable "db_password_secret_id" {
  description = "DB's secret identifier at Secret Manager."
  type        = string
  default     = "db-app-password"
}