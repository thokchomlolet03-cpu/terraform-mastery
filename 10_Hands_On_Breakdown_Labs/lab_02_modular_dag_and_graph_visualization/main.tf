terraform {
  required_version = ">= 1.6.0"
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

# Call Child Module 1: Network Tier
module "network" {
  source   = "./modules/network"
  vpc_cidr = var.network_cidr
}

# Call Child Module 2: Compute Tier (Depends on Network Tier outputs)
module "compute" {
  source         = "./modules/compute"
  subnet_ids     = module.network.subnet_ids
  instance_count = var.node_count
}

# Standalone independent resource to visualize parallel DAG branching
resource "random_pet" "cluster_name" {
  length    = 2
  separator = "-"
}

output "vpc_id" {
  value       = module.network.vpc_id
  description = "VPC ID from network child module"
}

output "compute_instances" {
  value       = module.compute.instance_ids
  description = "Instance IDs from compute child module"
}

output "cluster_nickname" {
  value       = random_pet.cluster_name.id
  description = "Independent parallel node identifier"
}
