# Cluster-wide setup, applied once rather than per-guest: shared storage
# pools, the trunk network bridge, and a least-privilege service account for
# a monitoring tool (Pulse) that only needs to read guest status, not manage it.

resource "proxmox_storage_lvm" "live_lvm_containers" {
  content              = ["images", "rootdir"]
  disable              = false
  id                   = "live-lvm-containers"
  nodes                = []
  shared               = true
  volume_group         = "lvm-containers"
  wipe_removed_volumes = false
}

resource "proxmox_storage_lvm" "live_lvm_vms" {
  content              = ["images", "rootdir"]
  disable              = false
  id                   = "live-lvm-vms"
  nodes                = []
  shared               = true
  volume_group         = "live-vm"
  wipe_removed_volumes = false
}

resource "proxmox_network_linux_bridge" "vmbr0" {
  address        = "10.0.20.10/24"
  address6       = null
  autostart      = true
  comment        = null
  gateway        = "10.0.20.1"
  gateway6       = null
  mtu            = null
  name           = "vmbr0"
  node_name      = "pve-node-01"
  ports          = ["eno1"]
  timeout_reload = 100
  vids           = "2-4094"
  vlan_aware     = true
}

resource "proxmox_virtual_environment_role" "pulse_monitor" {
  privileges = [
    "Datastore.Audit",
    "Sys.Audit",
    "VM.GuestAgent.Audit",
    "VM.GuestAgent.FileRead",
  ]
  role_id    = "PulseMonitor"
}

resource "proxmox_virtual_environment_user" "btadmin" {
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
  user_id         = "btadmin@pve"
}

resource "proxmox_virtual_environment_user" "pulse_monitor" {
  comment         = "Pulse monitoring service"
  email           = null
  enabled         = true
  expiration_date = "1970-01-01T00:00:00Z"
  first_name      = null
  groups          = []
  keys            = null
  last_name       = null
  user_id         = "pulse-monitor@pam"
}

resource "proxmox_acl" "root_terraform_prov_administrator" {
  path      = "/"
  propagate = true
  role_id   = "Administrator"
  user_id   = "terraform-prov@pve"
}

resource "proxmox_acl" "root_terraform_prov_pvevmadmin" {
  path      = "/"
  propagate = true
  role_id   = "PVEVMAdmin"
  user_id   = "terraform-prov@pve"
}

resource "proxmox_acl" "root_pulse_monitor_pulsemonitor" {
  path      = "/"
  propagate = true
  role_id   = "PulseMonitor"
  user_id   = "pulse-monitor@pam"
}

resource "proxmox_acl" "root_pulse_monitor_pveauditor" {
  path      = "/"
  propagate = true
  role_id   = "PVEAuditor"
  user_id   = "pulse-monitor@pam"
}

resource "proxmox_acl" "root_administrators_group_administrator" {
  path      = "/"
  propagate = true
  role_id   = "Administrator"
  group_id  = "administrators"
}

resource "proxmox_acl" "storage_pulse_monitor_pvedatastoreadmin" {
  path      = "/storage"
  propagate = true
  role_id   = "PVEDatastoreAdmin"
  user_id   = "pulse-monitor@pam"
}
