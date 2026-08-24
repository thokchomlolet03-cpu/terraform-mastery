terraform {
  required_version = ">= 1.5.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = var.gcp_project_id
  region  = var.region
  zone    = var.zone
}

# 1. Custom VPC Network (Free)
resource "google_compute_network" "free_tier_vpc" {
  name                    = "free-tier-vpc"
  auto_create_subnetworks = false
}

# 2. Custom Subnet in an Always-Free Region (us-central1, us-east1, or us-west1)
resource "google_compute_subnetwork" "free_tier_subnet" {
  name          = "free-tier-subnet"
  ip_cidr_range = "10.10.0.0/24"
  region        = var.region
  network       = google_compute_network.free_tier_vpc.id
}

# 3. Always-Free Tier Compute Engine Instance (e2-micro + pd-standard 30GB)
resource "google_compute_instance" "free_tier_vm" {
  name         = var.instance_name
  machine_type = "e2-micro" # STRICT ALWAYS-FREE MACHINE TYPE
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

    access_config {
      network_tier = "STANDARD" # Free Standard Network Tier
    }
  }

  tags = ["http-server", "ssh-server"]

  deletion_protection = false
}

# 4. Public HTTP is intentional for this web-hosting example. SSH is a separate,
# opt-in rule so the default configuration does not expose administrative access.
resource "google_compute_firewall" "allow_http" {
  name    = "allow-free-tier-http"
  network = google_compute_network.free_tier_vpc.name

  allow {
    protocol = "tcp"
    ports    = ["80"]
  }

  source_ranges = ["0.0.0.0/0"]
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
