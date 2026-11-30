variable "project_id" {
  description = "GCP project ID for provisioned infrastructure."
  type        = string
  default     = "vitrine-tf-platform-261127"
}

variable "region" {
  description = "Default GCP region."
  type        = string
  default     = "southamerica-east1"
}

variable "github_repository" {
  description = "GitHub repo set as 'user/repo_name'."
  type        = string
}
