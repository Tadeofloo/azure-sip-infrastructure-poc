resource "azurerm_public_ip" "lb_pip" {
  name                = var.pip_name
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_lb" "sip_lb" {
  name                = var.lb_name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "Standard"

  frontend_ip_configuration {
    name                 = "PublicIPAddress"
    public_ip_address_id = azurerm_public_ip.lb_pip.id
  }
}

resource "azurerm_lb_backend_address_pool" "sip_pool" {
  loadbalancer_id = azurerm_lb.sip_lb.id
  name            = "sip-backend-pool"
}

# TCP probe on SSH port ensures VM instance is running
resource "azurerm_lb_probe" "sip_probe" {
  loadbalancer_id = azurerm_lb.sip_lb.id
  name            = "ssh-tcp-probe"
  protocol        = "Tcp"
  port            = 22
}

resource "azurerm_lb_rule" "sip_rule" {
  loadbalancer_id                = azurerm_lb.sip_lb.id
  name                           = "SIP-UDP-Rule"
  protocol                       = "Udp"
  frontend_port                  = 5060
  backend_port                   = 5060
  frontend_ip_configuration_name = "PublicIPAddress"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.sip_pool.id]
  probe_id                       = azurerm_lb_probe.sip_probe.id
}