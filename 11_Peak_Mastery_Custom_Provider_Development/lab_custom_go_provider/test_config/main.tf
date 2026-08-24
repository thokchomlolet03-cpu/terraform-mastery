terraform {
  required_providers {
    dummy = {
      source = "custom/dummy"
    }
  }
}

provider "dummy" {}

# Managed resource handled by our custom Go binary!
resource "dummy_server" "web" {
  name          = "production-api-cluster"
  instance_size = "large"
}

output "allocated_custom_server_id" {
  value       = dummy_server.web.id
  description = "The physical ID returned by our custom Go provider binary"
}

output "server_status" {
  value       = dummy_server.web.status
  description = "The status returned by our custom Go provider"
}
