# -----------------------------------------------------------------------------
# File        : ctlabs-terraform/cloud01/main.tf
# Description : Lab-owned terraform wiring for the cloud01 lab.
#               Workload VMs and static VPC routes only.
#               Network, firewall, and gateway live in ../shared/ — read
#               via terraform_remote_state.
#
# Lifecycle  : destroyed with the lab (ctlabs lab down).
# Requires   : shared/ must be applied first.
# -----------------------------------------------------------------------------

terraform {
  required_version = ">= 1.5"
  required_providers {
    google = { source = "hashicorp/google" }
  }
}

variable "ssh_keys" {
  type        = string
  default     = "ssh-ed25519 AAAA... ctlabs@placeholder"
  description = "SSH public key(s) injected into the VMs"
}

locals {
  config = yamldecode(templatefile("./config.yml", {
    ssh_keys = var.ssh_keys
  }))
}

# -----------------------------------------------------------------------------
# Shared state — network, gateway, firewall from the controller-owned root.
# -----------------------------------------------------------------------------
data "terraform_remote_state" "shared" {
  backend = "local"
  config = {
    path = "../shared/terraform.tfstate"
  }
}

# -----------------------------------------------------------------------------
# Workload VMs
# -----------------------------------------------------------------------------
module "vm" {
  source  = "../modules/gcp/vm"
  project = local.config.project
  vms     = nonsensitive(local.config.vms)
}

# -----------------------------------------------------------------------------
# Static VPC routes: cloud -> lab. next_hop_instance is the shared gateway.
# Named cloud01-* for teardown-by-prefix (routes don't support GCP labels).
# -----------------------------------------------------------------------------
resource "google_compute_route" "lab" {
  for_each = { for r in local.config.routes : r.name => r }

  project                = local.config.project.id
  name                   = each.value.name
  network                = data.terraform_remote_state.shared.outputs.network_self_links[each.value.network]
  dest_range             = each.value.dest
  priority               = each.value.prio
  next_hop_instance      = data.terraform_remote_state.shared.outputs.gateway_self_link
  next_hop_instance_zone = local.config.project.zone
}
