terraform {
  required_version = ">= 1.3.0"

  # CI overrides this path so each self-hosted runner keeps state outside the
  # freshly checked-out workspace and can reconcile resources it already owns.
  backend "local" {
    path = "terraform.tfstate"
  }

  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.20"
    }
  }
}

# Targets the local Docker Desktop Kubernetes context (Laptop A / Laptop B).
provider "kubernetes" {
  config_path    = "~/.kube/config"
  config_context = "docker-desktop"
}

module "backend" {
  source           = "./modules/backend"
  backend_image    = var.backend_image
  backend_replicas = var.backend_replicas
}

module "frontend" {
  source            = "./modules/frontend"
  frontend_image    = var.frontend_image
  frontend_replicas = var.frontend_replicas
  laptop_a_ip       = var.laptop_a_ip
}
