output "state_bucket_name" {
  description = "GCS remote state bucket name."
  value       = google_storage_bucket.tf_state.name
}

output "workload_identity_provider" {
  description = "Workload Identity Provider's full resource name for GitHub Actions."
  value       = google_iam_workload_identity_pool_provider.github_oidc.name
}

output "terraform_service_account_email" {
  description = "CI/CD Service Account's email address."
  value       = google_service_account.terraform_cicd.email
}
