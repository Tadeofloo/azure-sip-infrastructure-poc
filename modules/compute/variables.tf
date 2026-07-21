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