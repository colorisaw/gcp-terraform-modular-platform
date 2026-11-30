variable "project_id" {
  description = "GCP Project's ID."
  type        = string
}

variable "region" {
  description = "Network resources'region."
  type        = string
}

variable "environment" {
  description = "Environment name (I.e.: stg, prd, dev)."
  type        = string
}

variable "subnet_cidr" {
  description = "Main subnet CIDR block."
  type        = string
  default     = "10.10.0.0/24"
}

variable "vpc_connector_cidr" {
  description = "Serverless VPC Access Connector-exclusive CIDR block."
  type        = string
  default     = "10.8.0.0/28"
}
