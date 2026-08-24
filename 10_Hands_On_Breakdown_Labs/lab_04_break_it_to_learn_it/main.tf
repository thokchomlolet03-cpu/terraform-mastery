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
# SCENARIO 2: Explicit replacement planning
# ==============================================================================
resource "random_id" "replacement_target" {
  byte_length = 16

  lifecycle {
    create_before_destroy = true
  }
}
