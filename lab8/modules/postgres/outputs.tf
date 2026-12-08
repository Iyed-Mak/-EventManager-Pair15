output "service_name" {
  value       = kubernetes_service.postgres.metadata[0].name
  description = "PostgreSQL service name"
}

output "pvc_name" {
  value       = kubernetes_persistent_volume_claim.postgres_pvc.metadata[0].name
  description = "PostgreSQL PVC name"
}

output "secret_name" {
  value       = kubernetes_secret.postgres.metadata[0].name
  description = "PostgreSQL secret name"
}
