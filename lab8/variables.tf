variable "kubeconfig_path" {
  description = "Path to kubeconfig (minikube/k3s/k8s cluster)"
  type        = string
  default     = "~/.kube/config"
}

variable "kube_context" {
  description = "Kubernetes context to use (null = current context)"
  type        = string
  default     = null
}

variable "namespace" {
  type    = string
  default = "default"
}

variable "postgres_user" {
  type    = string
  default = "postgres"
}

variable "postgres_password" {
  type      = string
  sensitive = true
  default   = "dbpass123"
}

variable "postgres_db" {
  type    = string
  default = "eventsdb"
}

variable "backend_image" {
  description = "Built FastAPI image name/tag available to the cluster"
  type        = string
  default     = "event-manager-backend:latest"
}

variable "frontend_backend_host" {
  description = "Backend host used by nginx config (service name in-cluster or Laptop A IP)"
  type        = string
  default     = "event-backend-service"
}
