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

# ==============================================================================
# SCENARIO 1: State Drift Target
# ==============================================================================
resource "local_file" "config_file" {
  filename = "${path.module}/app_config.json"
  content = jsonencode({
    port        = 8080
    environment = "sandbox"
    managed_by  = "terraform"
  })
}

# ==============================================================================
# SCENARIO 2: ForceNew Destructive Replacement Protection
# ==============================================================================
resource "random_id" "database_password" {
  byte_length = 16

  # Lifecycle protection to demonstrate zero-downtime recreation
  lifecycle {
    create_before_destroy = true
  }
}

# ==============================================================================
# SCENARIO 3: Refactored Resource with Declarative moved {} Block
# ==============================================================================
resource "local_file" "production_manifest" {
  filename = "${path.module}/production_manifest.txt"
  content  = "PROD_MANIFEST_V1"
}

# Migration block to allow renaming legacy_manifest -> production_manifest without deletion
moved {
  from = local_file.legacy_manifest
  to   = local_file.production_manifest
}

# ==============================================================================
# SCENARIO 4: Declarative Import Block for Existing Unmanaged Resource
# ==============================================================================
import {
  to = terraform_data.imported_legacy_resource
  id = "unmanaged-legacy-infrastructure-id-4912"
}

resource "terraform_data" "imported_legacy_resource" {
  input = "unmanaged-legacy-infrastructure-id-4912"
}
