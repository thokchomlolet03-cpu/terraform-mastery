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

# Generate environment root master key ID
resource "random_uuid" "master_key_id" {}

# Write bootstrap metadata parameter file (simulating SSM Parameter Store / Secrets Manager)
resource "local_file" "bootstrap_params" {
  filename = "${path.module}/../shared_params/bootstrap.json"
  content = jsonencode({
    master_key_id = random_uuid.master_key_id.result
    environment   = "production"
  })
}

output "master_key_id" {
  value       = random_uuid.master_key_id.result
  description = "The root KMS master key ID"
}
