# Virtual Machine Scale Set for SIP processing
resource "azurerm_linux_virtual_machine_scale_set" "sip_vmss" {
  name                = "vmss-sip-prod"
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = "Standard_DS2_v2"
  instances           = 2
  admin_username      = var.admin_user

  admin_ssh_key {
    username   = var.admin_user
    public_key = var.ssh_public_key
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  os_disk {
    storage_account_type = "Standard_LRS"
    caching              = "ReadWrite"
  }

  network_interface {
    name    = "nic-vmss"
    primary = true

    ip_configuration {
      name                                   = "internal"
      primary                                = true
      subnet_id                              = var.subnet_compute_id
      load_balancer_backend_address_pool_ids = [var.backend_pool_id]
    }
  }
}

# Public IP required for Azure Bastion
resource "azurerm_public_ip" "bastion_pip" {
  name                = "pip-bastion"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
}

# Bastion Host for secure SSH access
resource "azurerm_bastion_host" "sip_bastion" {
  name                = "bastion-sip-prod"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                 = "bastion-config"
    subnet_id            = var.subnet_bastion_id
    public_ip_address_id = azurerm_public_ip.bastion_pip.id
  }
}