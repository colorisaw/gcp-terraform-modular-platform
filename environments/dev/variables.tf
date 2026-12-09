variable "project_id" {
  description = "GCP project ID."
  type        = string
  default     = "vitrine-tf-platform-261127"
}

variable "region" {
  description = "Main resources region."
  type        = string
  default     = "southamerica-east1"
}

variable "environment" {
  description = "Environment name."
  type        = string
  default     = "dev"
}

variable "subnet_cidr" {
  description = "Main subnet CIDR block."
  type        = string
  default     = "10.10.0.0/24"
}

variable "vpc_connector_cidr" {
  description = "CIDR block /28 for Serverless VPC Access Connector exclusively."
  type        = string
  default     = "10.8.0.0/28"
}

variable "deletion_protection" {
  description = "Enable terraform destroy from local command after testing"
  type        = boolean
  value       = false
}
