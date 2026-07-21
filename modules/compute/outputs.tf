output "vmss_id" {
  value = azurerm_linux_virtual_machine_scale_set.sip_vmss.id
}

output "bastion_host_name" {
  value = azurerm_bastion_host.sip_bastion.name
}