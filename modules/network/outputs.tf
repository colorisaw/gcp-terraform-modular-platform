output "vpc_id" {
  description = "VPC full ID."
  value       = google_compute_network.vpc.id
}

output "vpc_name" {
  description = "VPC name."
  value       = google_compute_network.vpc.name
}

output "private_subnet_id" {
  description = "Private subnet ID."
  value       = google_compute_subnetwork.private.id
}

output "vpc_connector_id" {
  description = "Serverless VPC Access Connector ID."
  value       = google_vpc_access_connector.serverless.id
}
