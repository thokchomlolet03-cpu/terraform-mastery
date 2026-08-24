terraform {
  required_version = ">= 1.5.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.43"
    }
  }
}

provider "google" {
  project = var.gcp_project_id
  region  = var.region
  zone    = var.zone
}

# A VPC has no standalone hourly fee, but attached networking services can.
resource "google_compute_network" "free_tier_vpc" {
  name                    = "free-tier-vpc"
  auto_create_subnetworks = false
}

# Restrict the example to regions currently listed for Compute Engine Free Tier.
resource "google_compute_subnetwork" "free_tier_subnet" {
  name          = "free-tier-subnet"
  ip_cidr_range = "10.10.0.0/24"
  region        = var.region
  network       = google_compute_network.free_tier_vpc.id
}

# This shape is currently Free Tier-eligible, not a guarantee of a zero bill.
resource "google_compute_instance" "free_tier_vm" {
  name         = var.instance_name
  machine_type = "e2-micro" # Currently Free Tier-eligible; verify before apply.
  zone         = var.zone

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
      size  = 30            # STRICT 30GB STANDARD DISK LIMIT
      type  = "pd-standard" # MUST BE pd-standard (NOT pd-ssd)
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.free_tier_subnet.id

    # External IPv4 addresses assigned to VMs have separate hourly pricing.
    # The cost-conscious default creates no public IPv4 address.
    dynamic "access_config" {
      for_each = var.enable_public_ipv4 ? [1] : []

      content {
        network_tier = "STANDARD"
      }
    }
  }

  tags = ["http-server", "ssh-server"]

  labels = {
    purpose      = "terraform-learning"
    cost_profile = "verify-before-apply"
  }

  deletion_protection = false
}

# HTTP and SSH are opt-in. With the defaults, the VM has no external IPv4 and
# there are no ingress firewall rules created by this configuration.
resource "google_compute_firewall" "allow_http" {
  count   = var.enable_public_ipv4 && length(var.http_source_ranges) > 0 ? 1 : 0
  name    = "allow-free-tier-http"
  network = google_compute_network.free_tier_vpc.name

  allow {
    protocol = "tcp"
    ports    = ["80"]
  }

  source_ranges = var.http_source_ranges
  target_tags   = ["http-server"]
}

resource "google_compute_firewall" "allow_ssh" {
  count   = length(var.ssh_source_ranges) > 0 ? 1 : 0
  name    = "allow-free-tier-ssh"
  network = google_compute_network.free_tier_vpc.name

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = var.ssh_source_ranges
  target_tags   = ["ssh-server"]
}
