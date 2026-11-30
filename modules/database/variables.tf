variable "project_id" {
  description = "GCP project ID."
  type        = string
}

variable "region" {
  description = "Cloud SQL region."
  type        = string
}

variable "environment" {
  description = "Environment name (I.e.: stg, prd, dev)."
  type        = string
}

variable "vpc_id" {
  description = "Full VPC ID for private connection (Private Service Access)."
  type        = string
}

variable "db_password_secret_id" {
  description = "Secret Manager's secret ID where password is stored."
  type        = string
}

variable "db_name" {
  description = "PostgreSQL database name."
  type        = string
  default     = "app_db"
}

variable "db_user" {
  description = "PostgreSQL app username."
  type        = string
  default     = "app_user"
}

variable "deletion_protection" {
  description = "Blocks Cloud SQL instance acidental deletion."
  type        = bool
  default     = false
}