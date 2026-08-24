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
  description = "GCP Region for deployment. MUST be us-central1, us-east1, or us-west1 to qualify for Always-Free Tier."
  default     = "us-central1"

  validation {
    condition     = contains(["us-central1", "us-east1", "us-west1"], var.region)
    error_message = "Free-tier Compute Engine is only available in us-central1, us-east1, or us-west1."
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
  default     = "free-tier-app-server"

  validation {
    condition     = can(regex("^[a-z]([-a-z0-9]{0,61}[a-z0-9])?$", var.instance_name))
    error_message = "instance_name must be a valid lowercase Compute Engine resource name."
  }
}

variable "ssh_source_ranges" {
  type        = list(string)
  description = "Trusted CIDRs allowed to reach SSH. Leave empty to create no SSH firewall rule."
  default     = []

  validation {
    condition     = alltrue([for cidr in var.ssh_source_ranges : can(cidrhost(cidr, 0))]) && !contains(var.ssh_source_ranges, "0.0.0.0/0")
    error_message = "ssh_source_ranges must contain valid, non-public CIDRs; 0.0.0.0/0 is prohibited."
  }
}
