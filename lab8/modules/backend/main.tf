resource "kubernetes_deployment" "backend" {
  metadata {
    name      = "event-backend"
    namespace = var.namespace
    labels    = { app = "event-backend" }
  }

  spec {
    replicas = 1
    selector { match_labels = { app = "event-backend" } }

    template {
      metadata { labels = { app = "event-backend" } }

      spec {
        container {
          name              = "backend"
          image             = var.image
          image_pull_policy = "IfNotPresent"

          port { container_port = 8000 }

          env {
            name  = "POSTGRES_HOST"
            value = var.postgres_service_name
          }
          env {
            name  = "POSTGRES_PORT"
            value = "5432"
          }

          env {
            name = "POSTGRES_DB"
            value_from {
              secret_key_ref {
                name = var.postgres_secret_name
                key  = "POSTGRES_DB"
              }
            }
          }
          env {
            name = "POSTGRES_USER"
            value_from {
              secret_key_ref {
                name = var.postgres_secret_name
                key  = "POSTGRES_USER"
              }
            }
          }
          env {
            name = "POSTGRES_PASSWORD"
            value_from {
              secret_key_ref {
                name = var.postgres_secret_name
                key  = "POSTGRES_PASSWORD"
              }
            }
          }

          readiness_probe {
            http_get {
              path = "/health"
              port = 8000
            }
            initial_delay_seconds = 5
            period_seconds        = 5
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "backend" {
  metadata {
    name      = "event-backend-service"
    namespace = var.namespace
    labels    = { app = "event-backend" }
  }

  spec {
    selector = { app = "event-backend" }
    port {
      name        = "http"
      port        = 8000
      target_port = 8000
      node_port   = var.node_port
    }
    type = "NodePort"
  }
}
