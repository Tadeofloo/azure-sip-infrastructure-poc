variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "delegated_subnet_id" {
  type = string
}

variable "vnet_id" {
  type = string
}

variable "db_admin_user" {
  type = string
}

variable "db_admin_password" {
  type      = string
  sensitive = true
}

variable "db_sku_name" {
  type        = string
  description = "SKU for PostgreSQL Flexible Server"
  default     = "GP_Standard_D2s_v3"
}