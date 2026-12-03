variable "project_id" {
  description = "GCP project ID."
  type        = string
}

variable "region" {
  description = "Cloud Run resources' region."
  type        = string
}

variable "environment" {
  description = "Environment name (I.e.: stg, prd, dev)."
  type        = string
}

variable "container_image" {
  description = "Cloud Run container's image."
  type        = string
  default     = "us-docker.pkg.dev/cloudrun/container/hello"
}

variable "service_account_email" {
  description = "Cloud Run-dedicated Service Account email address."
  type        = string
}

variable "vpc_connector_id" {
  description = "Serverless VPC Access Connector ID."
  type        = string
}

variable "db_password_secret_id" {
  description = "Secret Manager database's secret ID."
  type        = string
}

variable "db_host" {
  description = "Cloud SQL instance private IP."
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

variable "allow_unauthenticated" {
  description = "Allow unauthenticated HTTP access to service (for testing/demo)"
  type        = bool
  default     = true
}

variable "deletion_protection" {
  description = "Protects service from acidental deletion on Cloud Run."
  type        = bool
  default     = true
}