output "service_name" {
  description = "Service name on Cloud Run."
  value       = google_cloud_run_v2_service.app.name
}

output "service_url" {
  description = "Public service URL on Cloud Run."
  value       = google_cloud_run_v2_service.app.uri
}