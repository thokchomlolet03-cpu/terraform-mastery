output "instance_name" {
  value       = google_compute_instance.free_tier_vm.name
  description = "The logical name of the free-tier VM instance."
}

output "instance_zone" {
  value       = google_compute_instance.free_tier_vm.zone
  description = "The zone where the free-tier VM is deployed."
}

output "vpc_network_id" {
  value       = google_compute_network.free_tier_vpc.id
  description = "The ID of the custom VPC network."
}

output "ephemeral_public_ip" {
  value       = try(google_compute_instance.free_tier_vm.network_interface[0].access_config[0].nat_ip, null)
  description = "Ephemeral public IPv4 when explicitly enabled; null by default. Public IPv4 has separate pricing."
}
