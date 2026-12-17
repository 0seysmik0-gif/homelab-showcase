# Example usage: provisioning a k3s cluster node with the debian-vm module.
#
# This node joins an existing k3s cluster as an agent. Terraform provisions
# the VM shell only, k3s itself is installed afterwards by Ansible, so the
# infrastructure layer and the application layer stay decoupled.

module "k3s_node_02" {
  source = "./modules/debian-vm"

  vm_id     = 240
  name      = "k3s-server-02"
  node_name = "pve-node-01"

  # Placed at the high end of the VLAN's static range so a forgotten
  # override can't collide with a live host.
  ip_address = "10.0.20.200/24"

  cores     = 2
  memory    = 4096 # MB. Sized to available host capacity, raised later if needed.
  disk_size = 20    # GB

  tags = ["infrastructure", "kubernetes"]

  ssh_public_keys = [
    "ssh-ed25519 AAAAC3NzaC...your-pubkey... ansible-control"
  ]
}
