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

# Artificial time delay to simulate a slow cloud resource creation (5 seconds)
# This creates a wide timing window to test concurrent state locking
resource "time_sleep" "slow_provisioning" {
  create_duration = "4s"
}

# Keep the log's creation timestamp stable across refreshes and plans.
resource "time_static" "created_at" {}

resource "random_id" "database_cluster_id" {
  byte_length = 6
  prefix      = "rds-"
  depends_on  = [time_sleep.slow_provisioning]
}

resource "local_file" "state_lock_log" {
  filename = "${path.module}/lock_test_output.json"
  content = jsonencode({
    cluster_id = random_id.database_cluster_id.hex
    status     = "APPLIED_UNDER_LOCK"
    timestamp  = time_static.created_at.rfc3339
  })
}

output "cluster_id" {
  value       = random_id.database_cluster_id.hex
  description = "Allocated cluster ID"
}
