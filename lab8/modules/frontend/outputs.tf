output "service_name" {
  value = kubernetes_service.frontend.metadata[0].name
}
