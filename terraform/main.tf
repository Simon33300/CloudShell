# =============================================================
# main.tf — Projet Cloud Shield · FinTech Global
# Point d'entrée principal — appelle les modules
# =============================================================

terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80"
    }
  }
  required_version = ">= 1.5.0"
}

provider "azurerm" {
  features {}
}

# ----------------------------
# Resource Group principal
# ----------------------------

resource "azurerm_resource_group" "main" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

# ----------------------------
# MODULE : VNet Hub
# ----------------------------

module "hub" {
  source = "./modules/hub"

  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  tags                = var.tags

  hub_vnet_name          = var.hub_vnet_name
  hub_vnet_address_space = var.hub_vnet_address_space
  hub_subnet_agw         = var.hub_subnet_agw
  hub_subnet_firewall    = var.hub_subnet_firewall
  hub_subnet_gateway     = var.hub_subnet_gateway
  hub_subnet_bastion     = var.hub_subnet_bastion
  hub_subnet_shared      = var.hub_subnet_shared

  onprem_lyon_public_ip     = var.onprem_lyon_public_ip
  onprem_lyon_address_space = var.onprem_lyon_address_space
  vpn_shared_key            = var.vpn_shared_key
}

# ----------------------------
# MODULE : Spoke Production
# ----------------------------

module "spoke_prod" {
  source = "./modules/spoke-prod"

  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  tags                = var.tags

  spoke_prod_vnet_name     = var.spoke_prod_vnet_name
  spoke_prod_address_space = var.spoke_prod_address_space
  spoke_prod_subnet_web    = var.spoke_prod_subnet_web
  spoke_prod_subnet_app    = var.spoke_prod_subnet_app
  spoke_prod_subnet_db     = var.spoke_prod_subnet_db
  spoke_prod_subnet_pe     = var.spoke_prod_subnet_pe

  hub_vnet_id            = module.hub.hub_vnet_id
  hub_vnet_name          = var.hub_vnet_name
  azure_firewall_private_ip = module.hub.firewall_private_ip

  vm_admin_username = var.vm_admin_username
  vm_admin_password = var.vm_admin_password
  vm_size           = var.vm_size
}

# ----------------------------
# MODULE : Spoke Pré-Prod
# ----------------------------

module "spoke_preprod" {
  source = "./modules/spoke-preprod"

  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  tags                = var.tags

  spoke_preprod_vnet_name     = var.spoke_preprod_vnet_name
  spoke_preprod_address_space = var.spoke_preprod_address_space
  spoke_preprod_subnet_web    = var.spoke_preprod_subnet_web
  spoke_preprod_subnet_app    = var.spoke_preprod_subnet_app
  spoke_preprod_subnet_db     = var.spoke_preprod_subnet_db

  hub_vnet_id   = module.hub.hub_vnet_id
  hub_vnet_name = var.hub_vnet_name
  azure_firewall_private_ip = module.hub.firewall_private_ip
}
