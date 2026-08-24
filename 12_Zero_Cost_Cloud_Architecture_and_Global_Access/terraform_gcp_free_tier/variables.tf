variable "gcp_project_id" {
  type        = string
  description = "The Google Cloud Platform project ID."

  validation {
    condition     = length(trimspace(var.gcp_project_id)) > 0
    error_message = "Set gcp_project_id to the target Google Cloud project ID."
  }
}

variable "region" {
  type        = string
  description = "Compute Engine region currently listed as Free Tier-eligible. Verify the official page before apply."
  default     = "us-central1"

  validation {
    condition     = contains(["us-central1", "us-east1", "us-west1"], var.region)
    error_message = "This example permits only us-central1, us-east1, or us-west1; verify current Free Tier regions before apply."
  }
}

variable "zone" {
  type        = string
  description = "GCP Zone for compute instance."
  default     = "us-central1-a"

  validation {
    condition     = startswith(var.zone, "${var.region}-")
    error_message = "zone must belong to the selected region."
  }
}

variable "instance_name" {
  type        = string
  description = "Logical name for the free-tier virtual machine."
  default     = "terraform-learning-vm"

  validation {
    condition     = can(regex("^[a-z]([-a-z0-9]{0,61}[a-z0-9])?$", var.instance_name))
    error_message = "instance_name must be a valid lowercase Compute Engine resource name."
  }
}

variable "enable_public_ipv4" {
  type        = bool
  description = "Opt in to an external IPv4 address. In-use VM IPv4 addresses have separate hourly pricing; verify current pricing first."
  default     = false
}

variable "http_source_ranges" {
  type        = list(string)
  description = "CIDRs allowed to reach HTTP when public IPv4 is enabled. Leave empty for no HTTP firewall rule."
  default     = []

  validation {
    condition     = alltrue([for cidr in var.http_source_ranges : can(cidrhost(cidr, 0))])
    error_message = "http_source_ranges must contain valid CIDR ranges."
  }
}

variable "ssh_source_ranges" {
  type        = list(string)
  description = "Trusted CIDRs allowed to reach SSH. Leave empty to create no SSH firewall rule; consider IAP instead of public IPv4."
  default     = []

  validation {
    condition     = alltrue([for cidr in var.ssh_source_ranges : can(cidrhost(cidr, 0))]) && !contains(var.ssh_source_ranges, "0.0.0.0/0")
    error_message = "ssh_source_ranges must contain valid, non-public CIDRs; 0.0.0.0/0 is prohibited."
  }
}
