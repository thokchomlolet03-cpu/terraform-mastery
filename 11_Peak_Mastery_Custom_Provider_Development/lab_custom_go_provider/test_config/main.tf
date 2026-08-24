terraform {
  required_providers {
    dummy = {
      source = "custom/dummy"
    }
  }
}

provider "dummy" {}

variable "server_name" {
  type    = string
  default = "learning-api"
}

variable "instance_size" {
  type    = string
  default = "small"

  validation {
    condition     = contains(["small", "medium", "large"], var.instance_size)
    error_message = "instance_size must be small, medium, or large."
  }
}

# Managed resource handled by our custom Go binary!
resource "dummy_server" "web" {
  name          = var.server_name
  instance_size = var.instance_size
}

output "allocated_custom_server_id" {
  value       = dummy_server.web.id
  description = "The physical ID returned by our custom Go provider binary"
}

output "server_status" {
  value       = dummy_server.web.status
  description = "The status returned by our custom Go provider"
}
