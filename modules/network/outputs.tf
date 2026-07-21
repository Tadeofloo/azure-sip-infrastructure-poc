output "vnet_id" {
  value = azurerm_virtual_network.vnet.id
}

output "subnet_compute_id" {
  value = azurerm_subnet.compute.id
}

output "subnet_database_id" {
  value = azurerm_subnet.database.id
}

output "subnet_bastion_id" {
  value = azurerm_subnet.bastion.id
}