output "instance_name" {
  description = "Cloud SQL instance name."
  value       = google_sql_database_instance.postgres.name
}

output "private_ip_address" {
  description = "Cloud SQL instance private IP address."
  value       = google_sql_database_instance.postgres.private_ip_address
}

output "database_name" {
  description = "Created database name."
  value       = google_sql_database.app_db.name
}