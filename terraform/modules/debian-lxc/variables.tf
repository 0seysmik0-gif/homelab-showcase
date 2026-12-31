# Input variables for the debian-lxc module.

variable "vm_id" {
  type = number
}

variable "hostname" {
  type = string
}

variable "ip_address" {
  type        = string
  description = "CIDR, e.g. 192.168.110.101/24"
}

variable "description" {
  type    = string
  default = ""
}

variable "cores" {
  type    = number
  default = 2
}

variable "memory" {
  type    = number
  default = 2048
}

variable "disk_size" {
  type    = number
  default = 2
}

variable "gateway" {
  type    = string
  default = "192.168.110.1"
}

variable "bridge" {
  type    = string
  default = "vmbr0"
}

variable "datastore_id" {
  type    = string
  default = "ct-store"
}

variable "node_name" {
  type    = string

}

variable "template_file_id" {
  type    = string
  default = "local:vztmpl/debian-12-standard_12.12-1_amd64.tar.zst"
}

variable "ssh_public_keys" {
  type        = list(string)
  default     = []
  description = "Ansible control node key"
}

variable "docker_host" {
  type        = bool
  default     = false
  description = "Enables nesting + keyctl so Docker runs in an unprivileged LXC"
}

variable "startup_order" {
  type    = number
  default = null
}

variable "tags" {
  type    = list(string)
  default = []
}

variable "keyctl" {
  type        = bool
  default     = false
  description = "Requires root@pam, a token user cannot set this flag"
}
