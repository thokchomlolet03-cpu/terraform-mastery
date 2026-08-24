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

variable "vpc_cidr" {
  type        = string
  default     = "10.0.0.0/16"
  description = "Base VPC CIDR block"

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr must be a valid IPv4 or IPv6 CIDR block."
  }
}

# Read bootstrap parameters
data "local_file" "bootstrap_config" {
  filename = "${path.module}/../shared_params/bootstrap.json"
}

resource "random_id" "vpc_network_id" {
  byte_length = 4
  prefix      = "vpc-prod-"
}

resource "random_id" "private_subnets" {
  count       = 2
  byte_length = 4
  prefix      = "subnet-priv-"
}

resource "random_id" "public_subnets" {
  count       = 2
  byte_length = 4
  prefix      = "subnet-pub-"
}

# Publish decoupled network parameters to shared directory
resource "local_file" "network_params" {
  filename = "${path.module}/../shared_params/network.json"
  content = jsonencode({
    vpc_id          = random_id.vpc_network_id.hex
    private_subnets = random_id.private_subnets[*].hex
    public_subnets  = random_id.public_subnets[*].hex
    cidr_block      = var.vpc_cidr
  })
}

output "vpc_id" {
  value       = random_id.vpc_network_id.hex
  description = "Allocated VPC ID"
}

output "private_subnets" {
  value       = random_id.private_subnets[*].hex
  description = "Allocated private subnet IDs"
}
