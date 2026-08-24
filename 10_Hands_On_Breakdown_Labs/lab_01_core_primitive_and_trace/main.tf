terraform {
  required_version = ">= 1.5.0"

  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5"
    }
    time = {
      source  = "hashicorp/time"
      version = "~> 0.9"
    }
  }
}

provider "local" {}
provider "random" {}
provider "time" {}

# Generate a cryptographically random hexadecimal string (Simulating Cloud Resource ID allocation)
resource "random_id" "server_id" {
  byte_length = 8
}

# Persist the creation time so a later plan is stable rather than recalculating
# timestamp() on every evaluation.
resource "time_static" "created_at" {}

# Write a physical file to disk (Simulating Cloud Resource Creation)
resource "local_file" "server_manifest" {
  filename = "${path.module}/server_manifest.json"
  content = jsonencode({
    server_id   = random_id.server_id.hex
    environment = "lab-01-sandbox"
    created_at  = time_static.created_at.rfc3339
    status      = "PROVISIONED"
  })

  # File permissions (POSIX octal)
  file_permission = "0644"
}

output "allocated_server_id" {
  value       = random_id.server_id.hex
  description = "The simulated allocated server ID"
}

output "manifest_file_path" {
  value       = local_file.server_manifest.filename
  description = "Path to the created manifest file on disk"
}
