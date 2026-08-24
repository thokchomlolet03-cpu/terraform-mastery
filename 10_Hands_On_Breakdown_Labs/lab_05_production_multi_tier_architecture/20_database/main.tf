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

# Read Decoupled Network Parameters
data "local_file" "network_params" {
  filename = "${path.module}/../shared_params/network.json"
}

locals {
  network = jsondecode(data.local_file.network_params.content)
}

# Input validation guardrail
variable "db_instance_class" {
  type    = string
  default = "db.r6g.xlarge"

  validation {
    condition     = startswith(var.db_instance_class, "db.r6g")
    error_message = "Production databases must use memory-optimized r6g instance family."
  }
}

# A real database password belongs in a dedicated secret manager and remains
# sensitive in Terraform state. This local-only topology lab intentionally does
# not generate a password, avoiding a realistic secret in a teaching artifact.

resource "random_id" "db_cluster_id" {
  byte_length = 4
  prefix      = "aurora-pg-"
}

# Publish database endpoint parameter
resource "local_file" "db_params" {
  filename = "${path.module}/../shared_params/database.json"
  content = jsonencode({
    cluster_id = random_id.db_cluster_id.hex
    endpoint   = "${random_id.db_cluster_id.hex}.prod.internal:5432"
    subnet_id  = local.network.private_subnets[0]
  })
}

output "db_endpoint" {
  value       = "${random_id.db_cluster_id.hex}.prod.internal:5432"
  description = "The database cluster endpoint"
}
