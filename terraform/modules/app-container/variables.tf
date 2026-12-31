# Input variables for the app-container module.

variable "vm_id" {
  type        = number
  description = "Proxmox container ID"
}

variable "hostname" {
  type        = string
  description = "Container hostname"
}

variable "ip_address" {
  type        = string
  description = "IPv4 address with CIDR, e.g. 192.168.110.102/24"
}

variable "gateway" {
  type    = string
  default = "192.168.110.1"
}

variable "cores" {
  type    = number
  default = 2
}

variable "memory" {
  type    = number
  default = 2048
}

variable "swap" {
  type    = number
  default = 512
}

variable "disk_size" {
  type    = number
  default = 8
}

variable "datastore_id" {
  type    = string
  default = "ct-store"
}

variable "startup_order" {
  type    = number
  default = 10
}

variable "tags" {
  type    = list(string)
  default = ["terraform"]
}

variable "unprivileged" {
  type    = bool
  default = true
}
