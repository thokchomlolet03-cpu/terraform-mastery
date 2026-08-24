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

variable "subnet_ids" {
  type        = list(string)
  description = "List of parent Subnet IDs where compute nodes reside"

  validation {
    condition     = length(var.subnet_ids) > 0
    error_message = "Provide at least one subnet ID."
  }
}

variable "instance_count" {
  type        = number
  description = "Number of compute instances to spawn"
  default     = 2

  validation {
    condition     = var.instance_count >= 1
    error_message = "instance_count must be at least 1."
  }
}

resource "random_id" "instance_ids" {
  count       = var.instance_count
  byte_length = 4
  prefix      = "i-"

  keepers = {
    # Recreate instance if subnet changes
    subnet_id = var.subnet_ids[count.index % length(var.subnet_ids)]
  }
}

resource "local_file" "compute_topology" {
  filename = "${path.module}/compute_topology.json"
  content = jsonencode({
    instances = [
      for idx, inst in random_id.instance_ids : {
        instance_id = inst.hex
        subnet_id   = inst.keepers.subnet_id
      }
    ]
  })
}

output "instance_ids" {
  value       = random_id.instance_ids[*].hex
  description = "List of simulated EC2 instance IDs"
}
