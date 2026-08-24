variable "network_cidr" {
  type        = string
  description = "Base network CIDR block"
  default     = "10.100.0.0/16"

  validation {
    condition     = can(cidrhost(var.network_cidr, 0))
    error_message = "network_cidr must be a valid IPv4 or IPv6 CIDR block."
  }
}

variable "node_count" {
  type        = number
  description = "Number of worker compute nodes"
  default     = 3

  validation {
    condition     = var.node_count >= 1
    error_message = "node_count must be at least 1."
  }
}
