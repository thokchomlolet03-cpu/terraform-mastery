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

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the simulated VPC"
  default     = "10.0.0.0/16"
}

resource "random_id" "vpc_id" {
  byte_length = 4
  prefix      = "vpc-"
}

resource "random_id" "subnet_ids" {
  count       = 2
  byte_length = 4
  prefix      = "subnet-"
}

output "vpc_id" {
  value       = random_id.vpc_id.hex
  description = "The simulated VPC ID"
}

output "subnet_ids" {
  value       = random_id.subnet_ids[*].hex
  description = "List of simulated Subnet IDs"
}
