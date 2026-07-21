variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "vnet_name" {
  type = string
}

variable "address_space" {
  type = list(string)
}

variable "compute_address_prefix" {
  type = list(string)
}

variable "db_address_prefix" {
  type = list(string)
}

variable "nsg_name" {
  type = string
}