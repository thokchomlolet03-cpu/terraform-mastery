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
  }
}

provider "local" {}
provider "random" {}

# Read Decoupled Network and Database Parameters
data "local_file" "network_params" {
  filename = "${path.module}/../shared_params/network.json"
}

data "local_file" "database_params" {
  filename = "${path.module}/../shared_params/database.json"
}

locals {
  network  = jsondecode(data.local_file.network_params.content)
  database = jsondecode(data.local_file.database_params.content)
}

# Auto Scaling Compute Nodes
resource "random_id" "compute_nodes" {
  count       = 3
  byte_length = 4
  prefix      = "i-prod-"

  # Lifecycle Precondition: Assert network subnets are non-empty
  lifecycle {
    precondition {
      condition     = length(local.network.public_subnets) > 0
      error_message = "Compute nodes cannot be provisioned without public subnets."
    }
  }
}

# Generate application runtime configuration
resource "local_file" "app_manifest" {
  filename = "${path.module}/app_deployment.json"
  content = jsonencode({
    environment = "production"
    db_endpoint = local.database.endpoint
    instances   = random_id.compute_nodes[*].hex
    subnets     = local.network.public_subnets
  })
}

output "application_nodes" {
  value       = random_id.compute_nodes[*].hex
  description = "Allocated production application nodes"
}

output "connected_db" {
  value       = local.database.endpoint
  description = "Target database endpoint"
}
