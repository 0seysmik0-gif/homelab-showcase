# Generic Debian LXC container, built from an existing template rather than
# downloading a cloud image (containers boot from a template, VMs don't).
# Used for lightweight services that don't need full VM isolation.

resource "proxmox_virtual_environment_container" "this" {
  node_name    = var.node_name
  vm_id        = var.vm_id
  description  = var.description
  tags         = var.tags
  unprivileged = true

  start_on_boot = var.startup_order != null

  dynamic "startup" {
    for_each = var.startup_order != null ? [1] : []
    content {
      order      = var.startup_order
      up_delay   = 10
      down_delay = 120
    }
  }

  features {
    nesting = var.docker_host
    keyctl  = var.keyctl
  }

  cpu    { cores     = var.cores }
  memory { dedicated = var.memory }

  disk {
    datastore_id = var.datastore_id
    size         = var.disk_size
  }

  network_interface {
    name   = "eth0"
    bridge = var.bridge
  }

  operating_system {
    template_file_id = var.template_file_id
    type             = "debian"
  }

  initialization {
    hostname = var.hostname

    ip_config {
      ipv4 {
        address = var.ip_address
        gateway = var.gateway
      }
    }

    user_account {
      keys = var.ssh_public_keys
    }
  }

  started = true

  lifecycle {
    ignore_changes = [
      operating_system[0].template_file_id,
      initialization[0].user_account,
      initialization[0].dns,
    ]
  }
}
