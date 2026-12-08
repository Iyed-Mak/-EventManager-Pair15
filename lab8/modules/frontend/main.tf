resource "kubernetes_config_map" "nginx_config" {
  metadata {
    name      = "frontend-nginx-config"
    namespace = var.namespace
    labels    = { app = "event-frontend" }
  }

  data = {
    "nginx.conf" = <<-EOT
      server {
          listen 80;
          server_name _;
          root /usr/share/nginx/html;
          index index.html;

          location / {
              try_files $uri $uri/ /index.html;
          }

          location /events/ {
              proxy_pass http://${var.backend_host}:${var.backend_port}/events/;
              proxy_set_header Host $host;
              proxy_set_header X-Real-IP $remote_addr;
              proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
          }

          location /participants/ {
              proxy_pass http://${var.backend_host}:${var.backend_port}/participants/;
              proxy_set_header Host $host;
              proxy_set_header X-Real-IP $remote_addr;
              proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
          }

          location /health {
              proxy_pass http://${var.backend_host}:${var.backend_port}/health;
              proxy_set_header Host $host;
          }
      }
    EOT
  }
}

resource "kubernetes_deployment" "frontend" {
  metadata {
    name      = "event-frontend"
    namespace = var.namespace
    labels    = { app = "event-frontend" }
  }

  spec {
    replicas = 1
    selector { match_labels = { app = "event-frontend" } }

    template {
      metadata { labels = { app = "event-frontend" } }

      spec {
        container {
          name  = "nginx"
          image = "nginx:alpine"

          port { container_port = 80 }

          volume_mount {
            name       = "nginx-config"
            mount_path = "/etc/nginx/conf.d/default.conf"
            sub_path   = "nginx.conf"
          }
        }

        volume {
          name = "nginx-config"
          config_map {
            name = kubernetes_config_map.nginx_config.metadata[0].name
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "frontend" {
  metadata {
    name      = "event-frontend-service"
    namespace = var.namespace
    labels    = { app = "event-frontend" }
  }

  spec {
    selector = { app = "event-frontend" }
    port {
      name        = "http"
      port        = 80
      target_port = 80
      node_port   = var.node_port
    }
    type = "NodePort"
  }
}
