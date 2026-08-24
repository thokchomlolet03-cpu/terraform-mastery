# 12.04 Meta-Engineering: Provisioning GCP Always-Free Tier Infrastructure with Terraform 🏗️☁️

> **"If you choose to manage real cloud infrastructure on Google Cloud, you must know the exact boundary lines of the Always-Free Tier to guarantee zero charges."**

---

## 1. GCP Always-Free Tier Limits (Compute & Storage)

Google Cloud Platform offers a permanent **Always-Free Tier** (not the 90-day trial, but perpetually free):

```
┌────────────────────────────────────────────────────────────────────────┐
│                        GCP Always-Free Tier                            │
│  - 1 non-preemptible e2-micro VM instance per month                   │
│  - Regions: us-central1 (Iowa), us-east1 (S. Carolina), us-west1 (OR) │
│  - 30 GB standard persistent disk (pd-standard) per month              │
│  - 1 GB network egress per month to worldwide destinations             │
│  - Standard VPC Network & Firewall Rules: $0.00                       │
└────────────────────────────────────────────────────────────────────────┘
```

> [!CAUTION]
> **Strict Boundaries to Avoid Incurring Charges:**
> 1. **Machine Type**: Must be `e2-micro` (2 vCPUs, 1 GB memory). Setting `e2-small` or `e2-medium` will incur charges.
> 2. **Regions**: Must be deployed in `us-central1`, `us-east1`, or `us-west1`. Other regions (like `europe-west1` or `asia-east1`) do NOT qualify for the free tier.
> 3. **Disk Type**: Must be `pd-standard` (Standard Persistent Disk) up to 30 GB. Choosing `pd-ssd` or `pd-balanced` will incur charges.
> 4. **IP Address**: An ephemeral external IPv4 address attached to a running `e2-micro` instance is free under standard tier networking.

---

## 2. Declarative HCL Architecture

The `terraform_gcp_free_tier/` sub-module defines an `e2-micro` instance, custom VPC, and security firewall rules that adhere 100% strictly to these rules:

```hcl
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
  region  = "us-central1"
  zone    = "us-central1-a"
}

# 1. Custom VPC (Free)
resource "google_compute_network" "free_tier_vpc" {
  name                    = "free-tier-vpc"
  auto_create_subnetworks = false
}

# 2. Subnet in Free-Tier Region
resource "google_compute_subnetwork" "free_tier_subnet" {
  name          = "free-tier-subnet"
  ip_cidr_range = "10.10.0.0/24"
  region        = "us-central1"
  network       = google_compute_network.free_tier_vpc.id
}

# 3. Always-Free e2-micro Virtual Machine
resource "google_compute_instance" "free_tier_vm" {
  name         = "free-tier-app-server"
  machine_type = "e2-micro" # STRICT FREE-TIER CONSTRAINT
  zone         = "us-central1-a"

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
      size  = 30             # STRICT 30GB STANDARD DISK LIMIT
      type  = "pd-standard"  # MUST BE pd-standard (NOT pd-ssd)
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.free_tier_subnet.id

    access_config {
      // Ephemeral public IP (standard tier)
      network_tier = "STANDARD"
    }
  }

  tags = ["http-server", "ssh-server"]
}

# 4. Firewall Rule for Inbound HTTP & SSH (Free)
resource "google_compute_firewall" "allow_inbound" {
  name    = "allow-free-tier-inbound"
  network = google_compute_network.free_tier_vpc.name

  allow {
    protocol = "tcp"
    ports    = ["22", "80"]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["http-server", "ssh-server"]
}
```

---

## 3. Plan & Apply Protocol

```bash
cd terraform_gcp_free_tier
terraform init
terraform plan -var="gcp_project_id=YOUR_PROJECT_ID"
terraform apply -var="gcp_project_id=YOUR_PROJECT_ID" -auto-approve
```
