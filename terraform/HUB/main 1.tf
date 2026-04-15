# =============================================================
# modules/hub/main.tf — VNet Hub
# Déploie : VNet Hub, sous-réseaux, Firewall, VPN Gateway,
#           Bastion, NSG Hub, peerings
# =============================================================

# ----------------------------
# VNet Hub
# ----------------------------

resource "azurerm_virtual_network" "hub" {
  name                = var.hub_vnet_name
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.hub_vnet_address_space
  tags                = var.tags
}

# ----------------------------
# Sous-réseaux Hub
# ----------------------------

# AzureApplicationGatewaySubnet — 10.0.0.0/24
resource "azurerm_subnet" "agw" {
  name                 = "AzureApplicationGatewaySubnet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = [var.hub_subnet_agw]
}

# AzureFirewallSubnet — 10.0.1.0/26 (nom imposé par Azure)
resource "azurerm_subnet" "firewall" {
  name                 = "AzureFirewallSubnet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = [var.hub_subnet_firewall]
}

# GatewaySubnet — 10.0.2.0/27 (nom imposé par Azure)
resource "azurerm_subnet" "gateway" {
  name                 = "GatewaySubnet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = [var.hub_subnet_gateway]
}

# AzureBastionSubnet — 10.0.3.0/26 (nom imposé par Azure)
resource "azurerm_subnet" "bastion" {
  name                 = "AzureBastionSubnet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = [var.hub_subnet_bastion]
}

# snet-hub-shared — 10.0.4.0/24 (DNS Privé, Monitor)
resource "azurerm_subnet" "shared" {
  name                 = "snet-hub-shared"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = [var.hub_subnet_shared]
}

# ----------------------------
# IP Publiques
# ----------------------------

resource "azurerm_public_ip" "firewall" {
  name                = "pip-firewall-cloudshield"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_public_ip" "bastion" {
  name                = "pip-bastion-cloudshield"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_public_ip" "vpn_gateway" {
  name                = "pip-vpngw-cloudshield"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

# ----------------------------
# Azure Firewall Premium
# (Simulation PoC : remplacer par une VM Linux proxy si budget limité)
# ----------------------------

resource "azurerm_firewall_policy" "main" {
  name                = "fwpol-cloudshield"
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = "Premium"
  tags                = var.tags
}

resource "azurerm_firewall" "main" {
  name                = "fw-cloudshield"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku_name            = "AZFW_VNet"
  sku_tier            = "Premium"
  firewall_policy_id  = azurerm_firewall_policy.main.id
  tags                = var.tags

  ip_configuration {
    name                 = "fw-ipconfig"
    subnet_id            = azurerm_subnet.firewall.id
    public_ip_address_id = azurerm_public_ip.firewall.id
  }
}

# Règle Firewall : autoriser HTTPS sortant vers destinations légitimes (whitelist FQDN)
resource "azurerm_firewall_policy_rule_collection_group" "egress" {
  name               = "rcg-egress-whitelist"
  firewall_policy_id = azurerm_firewall_policy.main.id
  priority           = 100

  application_rule_collection {
    name     = "arc-egress-allowed"
    priority = 100
    action   = "Allow"

    rule {
      name = "allow-windows-update"
      protocols {
        type = "Https"
        port = 443
      }
      source_addresses      = ["10.1.0.0/16"]
      destination_fqdn_tags = ["WindowsUpdate", "MicrosoftActiveProtectionService"]
    }

    rule {
      name = "allow-azure-services"
      protocols {
        type = "Https"
        port = 443
      }
      source_addresses  = ["10.1.0.0/16"]
      destination_fqdns = ["*.azure.com", "*.microsoft.com", "*.windows.net"]
    }
  }

  network_rule_collection {
    name     = "nrc-deny-all-outbound"
    priority = 200
    action   = "Deny"

    rule {
      name                  = "deny-all-internet-outbound"
      protocols             = ["Any"]
      source_addresses      = ["10.1.0.0/16"]
      destination_addresses = ["Internet"]
      destination_ports     = ["*"]
    }
  }
}

# ----------------------------
# Azure Bastion
# ----------------------------

resource "azurerm_bastion_host" "main" {
  name                = "bastion-cloudshield"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  ip_configuration {
    name                 = "bastion-ipconfig"
    subnet_id            = azurerm_subnet.bastion.id
    public_ip_address_id = azurerm_public_ip.bastion.id
  }
}

# ----------------------------
# VPN Gateway + Local Network Gateway (Lyon)
# ----------------------------

resource "azurerm_virtual_network_gateway" "main" {
  name                = "vpngw-cloudshield"
  location            = var.location
  resource_group_name = var.resource_group_name
  type                = "Vpn"
  vpn_type            = "RouteBased"
  sku                 = "VpnGw1"
  tags                = var.tags

  ip_configuration {
    name                          = "vpngw-ipconfig"
    public_ip_address_id          = azurerm_public_ip.vpn_gateway.id
    private_ip_address_allocation = "Dynamic"
    subnet_id                     = azurerm_subnet.gateway.id
  }
}

# Représente le réseau On-Premise de Lyon côté Azure
resource "azurerm_local_network_gateway" "lyon" {
  name                = "lng-lyon-onpremise"
  location            = var.location
  resource_group_name = var.resource_group_name
  gateway_address     = var.onprem_lyon_public_ip
  address_space       = var.onprem_lyon_address_space
  tags                = var.tags
}

# Connexion VPN IPSec entre Azure et Lyon
resource "azurerm_virtual_network_gateway_connection" "lyon" {
  name                       = "vpncon-hub-to-lyon"
  location                   = var.location
  resource_group_name        = var.resource_group_name
  type                       = "IPsec"
  virtual_network_gateway_id = azurerm_virtual_network_gateway.main.id
  local_network_gateway_id   = azurerm_local_network_gateway.lyon.id
  shared_key                 = var.vpn_shared_key
  tags                       = var.tags
}

# ----------------------------
# DNS Privé Azure
# ----------------------------

resource "azurerm_private_dns_zone" "main" {
  name                = "fintech-global.internal"
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "hub" {
  name                  = "dns-link-hub"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.main.name
  virtual_network_id    = azurerm_virtual_network.hub.id
  registration_enabled  = true
  tags                  = var.tags
}
