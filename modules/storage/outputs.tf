output "storage_account_id" {
  value = azurerm_storage_account.sip_storage.id
}

output "primary_blob_endpoint" {
  value = azurerm_storage_account.sip_storage.primary_blob_endpoint
}