# -----------------------------------------------------------------------------
# File        : ctlabs-terraform/shared/main.tf
# Description : Controller-owned persistent infrastructure.
#               VPC (network + subnets), firewall, and the VPN gateway VM.
#               Applied once; survives every lab up/down.
#
#               Per-lab roots (e.g. cloud01/) read these outputs via
#               terraform_remote_state with backend = "local".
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

variable "ctlabs_egress_cidr" {
  type        = string
  default     = "0.0.0.0/0"
  description = "Public egress CIDR of the lab controller (for gateway bootstrap SSH)"
}

locals {
  config = yamldecode(templatefile("./config.yml", {
    ssh_keys           = var.ssh_keys
    ctlabs_egress_cidr = var.ctlabs_egress_cidr
  }))
}

# -----------------------------------------------------------------------------
# Network
# -----------------------------------------------------------------------------
module "network" {
  source  = "../modules/gcp/net"
  project = local.config.project
  network = nonsensitive(local.config.networks)
}

# -----------------------------------------------------------------------------
# Firewall
# -----------------------------------------------------------------------------
module "firewall" {
  source     = "../modules/gcp/firewall"
  project    = local.config.project
  firewall   = nonsensitive(local.config.firewall)
  depends_on = [module.network]
}

# -----------------------------------------------------------------------------
# Gateway VM
# -----------------------------------------------------------------------------
module "vm" {
  source     = "../modules/gcp/vm"
  project    = local.config.project
  vms        = nonsensitive(local.config.vms)
  depends_on = [module.network]
}
