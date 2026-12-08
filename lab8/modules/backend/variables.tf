variable "namespace" {
  type    = string
  default = "default"
}

variable "image" {
  description = "Backend container image"
  type        = string
  default     = "event-manager-backend:latest"
}

variable "postgres_service_name" {
  description = "Postgres service DNS name"
  type        = string
  default     = "postgres-service"
}

variable "postgres_secret_name" {
  description = "Secret containing POSTGRES_* credentials"
  type        = string
  default     = "postgres-secret"
}

variable "node_port" {
  type    = number
  default = 30080
}
