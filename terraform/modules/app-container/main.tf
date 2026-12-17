# A narrower, single-purpose variant of debian-lxc: fixed to one node and
# bridge rather than taking them as inputs, for app containers that always
# live on the same host and don't need to be portable across the cluster.

resource "proxmox_virtual_environment_container" "this" {
  node_name     = "pve-node-01"
  vm_id         = var.vm_id
  started       = true
  start_on_boot = true
  unprivileged  = var.unprivileged

  tags = var.tags

  initialization {
    hostname = var.hostname
    ip_config {
      ipv4 {
        address = var.ip_address
        gateway = var.gateway
      }
    }
  }

  console {
    enabled   = true
    tty_count = 2
    type      = "tty"
  }

  cpu {
    cores        = var.cores
    architecture = "amd64"
  }

  memory {
    dedicated = var.memory
    swap      = var.swap
  }

  disk {
    datastore_id = var.datastore_id
    size         = var.disk_size
  }

  features {
    nesting = true
  }

  network_interface {
    name   = "eth0"
    bridge = "vmbr0"
  }

  operating_system {
    type             = "debian"
    template_file_id = "local:vztmpl/debian-12-standard_12.12-1_amd64.tar.zst"
  }

  startup {
    order      = var.startup_order
    up_delay   = 10
    down_delay = 120
  }

  lifecycle {
    ignore_changes = [
      operating_system[0].template_file_id,
    ]
  }
}
