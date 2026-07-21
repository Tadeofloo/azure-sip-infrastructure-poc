# Private DNS Zone for internal database resolution
resource "azurerm_private_dns_zone" "postgres_dns" {
  name                = "privatelink.postgres.database.azure.com"
  resource_group_name = var.resource_group_name
}

# Link DNS Zone to the main Virtual Network
resource "azurerm_private_dns_zone_virtual_network_link" "dns_vnet_link" {
  name                  = "postgres-vnet-link"
  private_dns_zone_name = azurerm_private_dns_zone.postgres_dns.name
  virtual_network_id    = var.vnet_id
  resource_group_name   = var.resource_group_name
}

# Flexible Server deployed into the delegated subnet
resource "azurerm_postgresql_flexible_server" "postgres_server" {
  name                   = "psql-sip-prod-server"
  resource_group_name    = var.resource_group_name
  location               = var.location
  version                = "14"
  delegated_subnet_id    = var.delegated_subnet_id
  private_dns_zone_id    = azurerm_private_dns_zone.postgres_dns.id
  administrator_login    = var.db_admin_user
  administrator_password = var.db_admin_password
  zone                   = "1"
  storage_mb             = 32768
  sku_name               = "B_Standard_B1ms"

  depends_on = [azurerm_private_dns_zone_virtual_network_link.dns_vnet_link]
}

# Default database for SIP records
resource "azurerm_postgresql_flexible_server_database" "sip_db" {
  name      = "sip_records"
  server_id = azurerm_postgresql_flexible_server.postgres_server.id
  collation = "en_US.utf8"
  charset   = "utf8"
}