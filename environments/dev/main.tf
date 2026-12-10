module "network" {
  source = "../../modules/network"

  project_id         = var.project_id
  region             = var.region
  environment        = var.environment
  subnet_cidr        = var.subnet_cidr
  vpc_connector_cidr = var.vpc_connector_cidr
}

module "security" {
  source = "../../modules/security"

  project_id  = var.project_id
  environment = var.environment
}

module "database" {
  source = "../../modules/database"

  project_id            = var.project_id
  region                = var.region
  environment           = var.environment
  vpc_id                = module.network.vpc_id
  db_password_secret_id = module.security.db_password_secret_id
  deletion_protection   = var.deletion_protection

  depends_on = [module.network, module.security]
}

module "compute" {
  source = "../../modules/compute"

  project_id            = var.project_id
  region                = var.region
  environment           = var.environment
  service_account_email = module.security.app_service_account_email
  vpc_connector_id      = module.network.vpc_connector_id
  db_password_secret_id = module.security.db_password_secret_id
  db_host               = module.database.private_ip_address
  deletion_protection   = var.deletion_protection

  depends_on = [module.network, module.security, module.database]
}
