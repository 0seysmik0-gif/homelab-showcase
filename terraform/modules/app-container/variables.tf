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
  description = "IPv4 address with CIDR, e.g. 10.0.20.60/24"
}

variable "gateway" {
  type    = string
  default = "10.0.20.1"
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
  default = "live-lvm-containers"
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
