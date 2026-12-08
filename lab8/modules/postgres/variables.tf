variable "namespace" {
  description = "Kubernetes namespace"
  type        = string
  default     = "default"
}

variable "postgres_user" {
  description = "PostgreSQL username"
  type        = string
  default     = "postgres"
}

variable "postgres_password" {
  description = "PostgreSQL password"
  type        = string
  sensitive   = true
  default     = "dbpass123"
}

variable "postgres_db" {
  description = "PostgreSQL database name"
  type        = string
  default     = "eventsdb"
}

variable "storage_size" {
  description = "PVC storage size"
  type        = string
  default     = "1Gi"
}
