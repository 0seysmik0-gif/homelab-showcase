# Cluster-wide setup, applied once rather than per-guest: shared storage
# pools, the trunk network bridge, the admin and Terraform accounts, and a
# separate service account for a monitoring tool. That account
# cannot manage guests, but it can read files inside them through the guest
# agent and holds PVEDatastoreAdmin on /storage.

resource "proxmox_storage_lvm" "ct_store" {
  content              = ["images", "rootdir"]
  disable              = false
  id                   = "ct-store"
  nodes                = []
  shared               = true
  volume_group         = "vg-ct"
  wipe_removed_volumes = false
}

resource "proxmox_storage_lvm" "vm_store" {
  content              = ["images", "rootdir"]
  disable              = false
  id                   = "vm-store"
  nodes                = []
  shared               = true
  volume_group         = "vg-vm"
  wipe_removed_volumes = false
}

resource "proxmox_network_linux_bridge" "vmbr0" {
  address        = "192.168.110.11/24"
  address6       = null
  autostart      = true
  comment        = null
  gateway        = "192.168.110.1"
  gateway6       = null
  mtu            = null
  name           = "vmbr0"
  node_name      = "hv-a"
  ports          = ["enp1s0"]
  timeout_reload = 100
  vids           = "2-4094"
  vlan_aware     = true
}

resource "proxmox_virtual_environment_role" "metrics_reader" {
  privileges = [
    "Datastore.Audit",
    "Sys.Audit",
    "VM.GuestAgent.Audit",
    "VM.GuestAgent.FileRead",
  ]
  role_id    = "MetricsReader"
}

resource "proxmox_virtual_environment_user" "homelab_admin" {
  comment         = null
  email           = null
  enabled         = true
  expiration_date = "1970-01-01T00:00:00Z"
  first_name      = null
  groups          = [
    "administrators",
  ]
  keys            = null
  last_name       = null
  user_id         = "homelab-admin@pve"
}

resource "proxmox_virtual_environment_user" "metrics_reader" {
  comment         = "Monitoring service"
  email           = null
  enabled         = true
  expiration_date = "1970-01-01T00:00:00Z"
  first_name      = null
  groups          = []
  keys            = null
  last_name       = null
  user_id         = "metrics-reader@pam"
}

resource "proxmox_acl" "root_provisioner_administrator" {
  path      = "/"
  propagate = true
  role_id   = "Administrator"
  user_id   = "provisioner@pve"
}

resource "proxmox_acl" "root_provisioner_pvevmadmin" {
  path      = "/"
  propagate = true
  role_id   = "PVEVMAdmin"
  user_id   = "provisioner@pve"
}

resource "proxmox_acl" "root_metrics_reader_metricsreader" {
  path      = "/"
  propagate = true
  role_id   = "MetricsReader"
  user_id   = "metrics-reader@pam"
}

resource "proxmox_acl" "root_metrics_reader_pveauditor" {
  path      = "/"
  propagate = true
  role_id   = "PVEAuditor"
  user_id   = "metrics-reader@pam"
}

resource "proxmox_acl" "root_administrators_group_administrator" {
  path      = "/"
  propagate = true
  role_id   = "Administrator"
  group_id  = "administrators"
}

resource "proxmox_acl" "storage_metrics_reader_pvedatastoreadmin" {
  path      = "/storage"
  propagate = true
  role_id   = "PVEDatastoreAdmin"
  user_id   = "metrics-reader@pam"
}
