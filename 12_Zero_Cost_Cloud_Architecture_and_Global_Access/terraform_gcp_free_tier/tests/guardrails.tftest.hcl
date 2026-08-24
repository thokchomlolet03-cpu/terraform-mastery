mock_provider "google" {}

variables {
  gcp_project_id = "terraform-learning-project"
  region         = "us-central1"
  zone           = "us-central1-a"
}

run "private_by_default" {
  command = plan

  assert {
    condition     = google_compute_instance.free_tier_vm.machine_type == "e2-micro"
    error_message = "The learning VM must remain e2-micro."
  }

  assert {
    condition     = google_compute_instance.free_tier_vm.boot_disk[0].initialize_params[0].size == 30
    error_message = "The boot disk must remain 30 GB."
  }

  assert {
    condition     = length(google_compute_instance.free_tier_vm.network_interface[0].access_config) == 0
    error_message = "Public IPv4 must be disabled by default."
  }

  assert {
    condition     = length(google_compute_firewall.allow_http) == 0 && length(google_compute_firewall.allow_ssh) == 0
    error_message = "Ingress firewall rules must be absent by default."
  }
}

run "public_http_requires_explicit_opt_in" {
  command = plan

  variables {
    enable_public_ipv4 = true
    http_source_ranges = ["0.0.0.0/0"]
  }

  assert {
    condition     = length(google_compute_instance.free_tier_vm.network_interface[0].access_config) == 1
    error_message = "The opt-in plan must contain one public IPv4 access configuration."
  }

  assert {
    condition     = length(google_compute_firewall.allow_http) == 1
    error_message = "The opt-in plan must contain one HTTP firewall rule."
  }
}

run "reject_world_open_ssh" {
  command = plan

  variables {
    ssh_source_ranges = ["0.0.0.0/0"]
  }

  expect_failures = [var.ssh_source_ranges]
}

run "reject_ineligible_example_region" {
  command = plan

  variables {
    region = "europe-west1"
    zone   = "europe-west1-b"
  }

  expect_failures = [var.region]
}
