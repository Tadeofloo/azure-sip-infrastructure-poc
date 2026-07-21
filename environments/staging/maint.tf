terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "rg" {
  name     = "rg-sip-staging"
  location = "East US"
}

data "azurerm_client_config" "current" {}

# Secure credentials generation
resource "random_password" "db_password" {
  length           = 16
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

resource "tls_private_key" "ssh_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# Core network deployment for staging with isolated address space
module "network" {
  source                 = "../../modules/network"
  resource_group_name    = azurerm_resource_group.rg.name
  location               = azurerm_resource_group.rg.location
  vnet_name              = "vnet-sip-staging"
  address_space          = ["10.1.0.0/16"]
  compute_address_prefix = ["10.1.1.0/24"]
  db_address_prefix      = ["10.1.2.0/24"]
  nsg_name               = "nsg-sip-staging"
}

# Load balancer deployment
module "loadbalancer" {
  source              = "../../modules/loadbalancer"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  pip_name            = "pip-lb-sip-staging"
  lb_name             = "lb-sip-staging"
}

# Key Vault deployment
module "security" {
  source              = "../../modules/security"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  key_vault_name      = "kv-sip-staging-12345"
  tenant_id           = data.azurerm_client_config.current.tenant_id
  admin_object_id     = data.azurerm_client_config.current.object_id
}

# Secrets injection to Key Vault
resource "azurerm_key_vault_secret" "db_pass_secret" {
  name         = "postgres-admin-password"
  value        = random_password.db_password.result
  key_vault_id = module.security.key_vault_id
  depends_on   = [module.security]
}

resource "azurerm_key_vault_secret" "ssh_private_secret" {
  name         = "vmss-ssh-private-key"
  value        = tls_private_key.ssh_key.private_key_pem
  key_vault_id = module.security.key_vault_id
  depends_on   = [module.security]
}

# Database deployment
module "database" {
  source              = "../../modules/database"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  delegated_subnet_id = module.network.subnet_database_id
  vnet_id             = module.network.vnet_id
  db_admin_user       = "psqladmin"
  db_admin_password   = random_password.db_password.result 
}

# Compute deployment
module "compute" {
  source              = "../../modules/compute"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  subnet_compute_id   = module.network.subnet_compute_id
  subnet_bastion_id   = module.network.subnet_bastion_id
  backend_pool_id     = module.loadbalancer.backend_pool_id
  admin_user          = "azureuser"
  ssh_public_key      = tls_private_key.ssh_key.public_key_openssh 
}

# Storage deployment
module "storage" {
  source               = "../../modules/storage"
  resource_group_name  = azurerm_resource_group.rg.name
  location             = azurerm_resource_group.rg.location
  storage_account_name = "stsipstaging12345"
}