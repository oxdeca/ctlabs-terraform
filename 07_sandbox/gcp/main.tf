# -----------------------------------------------------------------------------
# File        : ctlabs-terraform/gcp/07_sandbox/main.tf
# Description : terraform configuration to provision sandbox projects
# -----------------------------------------------------------------------------

locals {
  vault = {
    url        = "https://ansible.mgmt.ctlabs.internal:8200"
    mount      = "secrets/sandbox"
    tls_verify = false
    secrets = [{
      name = "ctlabs-security"
      path = "dev/sandbox"
      type = "data"
    }]
  }

  config = yamldecode(templatefile("./config.yml", {
    billing  = module.vault.data_secrets["ctlabs-security"].billing
    folder   = module.vault.data_secrets["ctlabs-security"].folder
    oid      = module.vault.data_secrets["ctlabs-security"].oid
    ssh_keys = module.vault.data_secrets["ctlabs-security"].ssh_keys
  }))
}

module "vault" {
  #source = "../../modules/gcp/vault"
  source = "github.com/oxdeca/ctlabs-terraform/modules/gcp/vault?ref=dev"
  vault  = local.vault
}

import {
  to = module.sandbox-pool-01.google_project.project
  id = "sandbox-pool-01"
}

module "sandbox-pool-01" {
  source  = "github.com/oxdeca/ctlabs-terraform/modules/gcp/project?ref=main"
  project = nonsensitive(local.config.project)
}

module "network" {
  source  = "../../modules/gcp/net"
  project = local.config.project
  network = nonsensitive(local.config.networks)
  depends_on = [module.sandbox-pool-01]
}

module "dns" {
  source = "../../modules/gcp/dns"
  project = local.config.project
  dns     = nonsensitive(local.config.dns)
  depends_on = [module.network]
}

module "firewall" {
  source   = "../../modules/gcp/firewall"
  project  = local.config.project
  firewall = nonsensitive(local.config.firewall)
  depends_on = [module.network]
}

module "vm" {
  source  = "../../modules/gcp/vm"
  project = local.config.project
  vms     = nonsensitive(local.config.vms)
  depends_on = [module.network,module.dns]
}
