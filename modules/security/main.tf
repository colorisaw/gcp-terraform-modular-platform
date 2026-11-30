resource "google_service_account" "cloud_run_app" {
  account_id   = "sa-app-${var.environment}"
  display_name = "Cloud Run Application Service Account (${var.environment})"
  description  = "Runtime identity of the lowest privilege Cloud Run service."
  project      = var.project_id
}

locals {
  app_project_roles = [
    "roles/cloudsql.client",
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter"
  ]
}

resource "google_project_iam_member" "app_roles" {
  for_each = toset(local.app_project_roles)

  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.cloud_run_app.email}"
}

resource "random_password" "db_password" {
  length           = 24
  special          = true
  override_special = "_-%@"
}

resource "google_secret_manager_secret" "db_password" {
  secret_id = "${var.db_password_secret_id}-${var.environment}"
  project   = var.project_id

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "db_password" {
  secret      = google_secret_manager_secret.db_password.id
  secret_data = random_password.db_password.result
}

resource "google_secret_manager_secret_iam_member" "app_secret_accessor" {
  project   = var.project_id
  secret_id = google_secret_manager_secret.db_password.secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.cloud_run_app.email}"
}

resource "google_secret_manager_secret_iam_member" "cicd_secret_version_adder" {
  project   = var.project_id
  secret_id = google_secret_manager_secret.db_password.secret_id
  role      = "roles/secretmanager.secretVersionAdder"
  member    = "serviceAccount:sa-terraform-cicd@${var.project_id}.iam.gserviceaccount.com"
}