# Provider configuration for the bpg/proxmox provider. Talks to the Proxmox
# API for almost everything; SSH is only a fallback for the handful of
# operations the API can't do yet (see below).

terraform {
  required_version = ">= 1.6"
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.70"
    }
  }
}

provider "proxmox" {
  endpoint  = var.proxmox_endpoint
  api_token = var.proxmox_api_token
  insecure  = true

  # SSH is only used for operations the API cannot do, importing a disk image
  # into a datastore (`qm importdisk`) is the common one. A key file is used
  # rather than agent = true, because an ssh-agent dies with the shell and would
  # make every unattended run fail. The automation host's public key needs to be
  # in root's authorized_keys on every node a guest might be built on.
  ssh {
    agent       = false
    username    = "root"
    private_key = file("/root/.ssh/id_ed25519")
  }
}
