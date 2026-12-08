# Root Terraform composition for Lab 8 (modular IaC)
# Applies Postgres (PVC+Secret+Deployment+Service), Backend, and Frontend modules.

module "postgres" {
  source = "./modules/postgres"

  namespace         = var.namespace
  postgres_user     = var.postgres_user
  postgres_password = var.postgres_password
  postgres_db       = var.postgres_db
}

module "backend" {
  source = "./modules/backend"

  namespace             = var.namespace
  image                 = var.backend_image
  postgres_service_name = module.postgres.service_name
  postgres_secret_name  = module.postgres.secret_name

  depends_on = [module.postgres]
}

module "frontend" {
  source = "./modules/frontend"

  namespace    = var.namespace
  backend_host = var.frontend_backend_host
  backend_port = 8000

  depends_on = [module.backend]
}
