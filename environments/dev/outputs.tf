output "vpc_id" {
  description = "Full VPC ID for dev environment."
  value       = module.network.vpc_id
}

output "vpc_name" {
  description = "VPC name at dev environment."
  value       = module.network.vpc_name
}

output "private_subnet_id" {
  description = "Private subnet ID at dev environment."
  value       = module.network.private_subnet_id
}

output "vpc_connector_id" {
  description = "Serverless VPC Access Connector ID at dev environment."
  value       = module.network.vpc_connector_id
}

output "cloud_run_url" {
  description = "Cloud Run service URL do serviço Cloud at dev environment."
  value       = module.compute.service_url
}