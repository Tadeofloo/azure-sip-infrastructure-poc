# Storage account for SIP media and recordings
resource "azurerm_storage_account" "sip_storage" {
  name                     = var.storage_account_name
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  min_tls_version          = "TLS1_2"
}

# Blob container for audio files
resource "azurerm_storage_container" "media_container" {
  name                  = "sip-media-recordings"
  storage_account_name  = azurerm_storage_account.sip_storage.name
  container_access_type = "private"
}