# What the module exposes back to whatever called it.
output "vm_id" {
  value = proxmox_virtual_environment_container.this.vm_id
}

output "ip_address" {
  value = var.ip_address
}
