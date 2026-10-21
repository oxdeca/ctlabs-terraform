# -----------------------------------------------------------------------------
# File        : ctlabs-terraform/shared/outputs.tf
# Description : Outputs consumed by per-lab roots via terraform_remote_state.
# -----------------------------------------------------------------------------

output "project" {
  description = "Project configuration (id, zone)."
  value       = local.config.project
}

output "network_self_links" {
  description = "Map of network name -> self_link."
  value       = module.network.network_self_links
}

output "network_ids" {
  description = "Map of network name -> id."
  value       = module.network.network_ids
}

output "subnet_self_links" {
  description = "Map of subnet composite key -> self_link."
  value       = module.network.subnet_self_links
}

output "gateway_self_link" {
  description = "Self-link of the gateway VM (for next_hop_instance in VPC routes)."
  value       = module.vm.instance_self_links["gcp-gw"]
}

output "gateway_ip" {
  description = "Private IP of the gateway VM."
  value       = module.vm.instance_network_ips["gcp-gw"]
}

output "gateway_nat_ip" {
  description = "External (NAT) IP of the gateway VM (OpenVPN remote target)."
  value       = module.vm.nat_ips["gcp-gw"]
}
