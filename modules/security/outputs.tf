output "app_service_account_email" {
  description = "Cloud Run-dedicated Service Account's email address."
  value       = google_service_account.cloud_run_app.email
}

output "db_password_secret_id" {
  description = "Secret ID at Secret Manager (consumed by Cloud Run)."
  value       = google_secret_manager_secret.db_password.secret_id
}

output "db_password_secret_name" {
  description = "Full resource name for secret at Secret Manager."
  value       = google_secret_manager_secret.db_password.name
}
