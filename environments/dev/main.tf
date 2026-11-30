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

  depends_on = [module.network, module.security]
}