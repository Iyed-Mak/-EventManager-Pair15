variable "namespace" {
  type    = string
  default = "default"
}

variable "backend_host" {
  description = "Backend host/IP reachable from the nginx container (Laptop A IP in 2-laptop setup)"
  type        = string
  default     = "event-backend-service"
}

variable "backend_port" {
  type    = number
  default = 8000
}

variable "node_port" {
  type    = number
  default = 30081
}
