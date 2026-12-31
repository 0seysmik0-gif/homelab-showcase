# Example usage: provisioning a k3s cluster node with the debian-vm module.
#
# This node joins an existing k3s cluster as an agent. Terraform provisions
# the VM shell only, k3s itself is installed afterwards by Ansible, so the
# infrastructure layer and the application layer stay decoupled.

module "kube_worker" {
  source = "./modules/debian-vm"

  vm_id     = 9001
  name      = "kube-b"
  node_name = "hv-a"

  # Placed at the high end of the static range so a forgotten
  # override can't collide with a live host.
  ip_address = "192.168.110.250/24"

  cores     = 2
  memory    = 4096 # MB. Sized to available host capacity, raised later if needed.
  disk_size = 20    # GB

  tags = ["infrastructure", "kubernetes"]

  ssh_public_keys = [
    "ssh-ed25519 AAAAC3NzaC...your-pubkey... automation"
  ]
}
