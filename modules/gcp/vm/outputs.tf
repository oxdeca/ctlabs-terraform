# -----------------------------------------------------------------------------
# File        : ctlabs-terraform/modules/gcp/vm/outputs.tf
# -----------------------------------------------------------------------------

output "instance_self_links" {
  description = "Map of VM name -> instance self_link (used by VPC routes)."
  value       = { for k, v in google_compute_instance.vm : k => v.self_link }
}

output "instance_network_ips" {
  description = "Map of VM name -> primary private IP."
  value       = { for k, v in google_compute_instance.vm : k => v.network_interface[0].network_ip }
}

output "nat_ips" {
  description = "Map of VM name -> external NAT IP address."
  value       = { for k, v in google_compute_address.nat_ip : k => v.address }
}
