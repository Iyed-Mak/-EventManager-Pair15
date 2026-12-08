output "postgres_service" {
  value = module.postgres.service_name
}

output "postgres_pvc" {
  value = module.postgres.pvc_name
}

output "backend_service" {
  value = module.backend.service_name
}

output "frontend_service" {
  value = module.frontend.service_name
}
