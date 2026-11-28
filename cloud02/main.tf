---

# -----------------------------------------------------------------------------
# File        : ctlabs-terraform/cloud02/main.tf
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
  description = "SSH public key injected into the VMs"
}

locals {
  config = yamldecode(templatefile("./config.yml", {
    ssh_keys = var.ssh_keys
  }))
}

# 1. Read persistent VPC & Gateway from shared state
data "terraform_remote_state" "shared" {
  backend = "local"
  config = {
    path = "../shared/terraform.tfstate"
  }
}

# 2. Workload VM(s)
module "vm" {
  source  = "../modules/gcp/vm"
  project = local.config.project
  vms     = nonsensitive(local.config.vms)
}

# 3. Static VPC routes: GCP -> Lab (next_hop = gcp-gw)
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
