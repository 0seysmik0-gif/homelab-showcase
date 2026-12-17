# Input variables for the debian-vm module.

variable "vm_id" {
  type        = number
  description = "Proxmox VMID. Convention: 2xx for cluster VMs"
}

variable "name" {
  type        = string
  description = "Guest hostname, also the Proxmox VM name"
}

variable "node_name" {
  type        = string
  description = "Proxmox node to build the guest on. No default on purpose: a silent fallback can place a guest on the wrong node without anyone noticing. Always set this explicitly."
}

variable "ip_address" {
  type        = string
  default     = "10.0.20.200/24"
  description = "CIDR. Defaults to the back end of VLAN 20 (static-only, no DHCP pool) so a forgotten override cannot collide with a live host"
}

variable "gateway" {
  type    = string
  default = "10.0.20.1"
}

variable "dns_servers" {
  type        = list(string)
  default     = ["10.0.20.40", "10.0.20.48"]
  description = "Technitium primary and secondary"
}

variable "search_domain" {
  type    = string
  default = "example.internal"
}

variable "cores" {
  type    = number
  default = 2
}

variable "memory" {
  type        = number
  default     = 6144
  description = "MB. The balloon floor is set equal to this, so Proxmox reports real usage instead of guessing from peak"
}

variable "disk_size" {
  type        = number
  default     = 20
  description = "GB"
}

variable "cpu_type" {
  type        = string
  default     = "x86-64-v2-AES"
  description = "Deliberately not 'host', the cluster spans two CPU generations and guests must be able to migrate between them"
}

variable "datastore_id" {
  type        = string
  default     = "live-lvm-vms"
  description = "Shared iSCSI LVM, so the guest can migrate between nodes"
}

variable "bridge" {
  type    = string
  default = "vmbr0"
}

variable "vlan_id" {
  type        = number
  default     = null
  description = "Tagged VLAN to attach to. Leave null to use the trunk port's native VLAN instead, and set it to override per guest."
}

variable "tags" {
  type    = list(string)
  default = []
}

variable "username" {
  type        = string
  default     = "ben"
  description = "cloud-init user created on first boot"
}

variable "ssh_public_keys" {
  type        = list(string)
  default     = []
  description = "Public keys injected via cloud-init on first boot. Include the automation control node's key here, or the guest is born outside Ansible's reach and needs manual onboarding."
}

variable "cloud_image_url" {
  type        = string
  default     = "https://cloud.debian.org/images/cloud/trixie/latest/debian-13-genericcloud-amd64.qcow2"
  description = "Debian 13 generic cloud image. Downloaded and cached by Terraform, so no manual template build is needed before provisioning"
}

variable "cloud_image_datastore_id" {
  type        = string
  default     = "local"
  description = "Must accept content type 'iso'; the shared LVM stores do not"
}

variable "on_boot" {
  type        = bool
  default     = true
  description = "Whether the guest restarts automatically after a host reboot. Easy to forget and easy to miss until the host actually reboots, so it defaults on"
}

variable "qemu_agent" {
  type        = bool
  default     = false
  description = "The Debian cloud image does not ship qemu-guest-agent, and the provider blocks on the agent reporting an IP (15m, then fails). Build with this false, install the agent on first boot, then flip to true and re-apply"
}
