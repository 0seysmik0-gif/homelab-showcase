# Debian VM built from the official cloud image.
#
# Deliberately boots from a cloud image rather than a hand-built template:
# on_boot is set explicitly, no leftover installer ISO gets attached, and the
# SSH key is provisioned by cloud-init on first boot.
#
# Terraform downloads the cloud image itself, so no manual template build is needed.

resource "proxmox_download_file" "debian_cloud_image" {
  content_type = "iso"
  datastore_id = var.cloud_image_datastore_id
  node_name    = var.node_name
  url          = var.cloud_image_url

  # Proxmox only accepts .img/.iso under the iso content type; the upstream file is .qcow2.
  file_name                  = "debian-13-genericcloud-amd64.img"
  overwrite                  = false
  overwrite_unmanaged        = true
  decompression_algorithm    = null
}

resource "proxmox_virtual_environment_vm" "this" {
  node_name = var.node_name
  vm_id     = var.vm_id
  name      = var.name
  tags      = var.tags
  on_boot   = var.on_boot

  # Boot from disk, fall back to network. No installer ISO is ever attached.
  boot_order    = ["scsi0", "net0"]
  scsi_hardware = "virtio-scsi-single"

  agent {
    enabled = var.qemu_agent
  }

  operating_system {
    type = "l26"
  }

  cpu {
    cores   = var.cores
    sockets = 1
    type    = var.cpu_type
    numa    = false
  }

  # floating == dedicated keeps the balloon device present but never inflating,
  # so Proxmox reports real guest memory instead of extrapolating from peak use.
  memory {
    dedicated = var.memory
    floating  = var.memory
  }

  disk {
    datastore_id = var.datastore_id
    file_id      = proxmox_download_file.debian_cloud_image.id
    interface    = "scsi0"
    size         = var.disk_size
    discard      = "on"
    iothread     = true
  }

  network_device {
    bridge   = var.bridge
    model    = "virtio"
    firewall = true
    vlan_id  = var.vlan_id
  }

  initialization {
    datastore_id = var.datastore_id

    ip_config {
      ipv4 {
        address = var.ip_address
        gateway = var.gateway
      }
    }

    dns {
      servers = var.dns_servers
      domain  = var.search_domain
    }

    user_account {
      username = var.username
      keys     = var.ssh_public_keys
    }
  }

  lifecycle {
    ignore_changes = [
      initialization[0].user_account,
      disk[0].file_id,
    ]
  }
}
