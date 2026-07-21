variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "subnet_compute_id" {
  type = string
}

variable "subnet_bastion_id" {
  type = string
}

variable "backend_pool_id" {
  type = string
}

variable "admin_user" {
  type = string
}

variable "ssh_public_key" {
  type      = string
  sensitive = true
}

variable "vm_size" {
  type        = string
  description = "Size of the virtual machines"
  default     = "Standard_D2s_v3"
}

variable "instance_count" {
  type        = number
  description = "Number of VM instances"
  default     = 2
}