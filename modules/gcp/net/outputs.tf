# -----------------------------------------------------------------------------
# File        : ctlabs-terraform/modules/gcp/net/outputs.tf
# Description : net module outputs
# -----------------------------------------------------------------------------

output "network_self_links" {
  description = "Map of network name -> self_link."
  value       = { for k, v in google_compute_network.network : k => v.self_link }
}

output "network_ids" {
  description = "Map of network name -> id."
  value       = { for k, v in google_compute_network.network : k => v.id }
}

output "subnet_self_links" {
  description = "Map of subnet composite key -> self_link."
  value       = { for k, v in google_compute_subnetwork.subnet : k => v.self_link }
}
