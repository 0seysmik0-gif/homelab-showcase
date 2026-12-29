# What the module exposes back to whatever called it.
output "vm_id"    { value = proxmox_virtual_environment_container.this.vm_id }
output "hostname" { value = var.hostname }
output "ip"       { value = var.ip_address }
