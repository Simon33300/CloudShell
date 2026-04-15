# =============================================================
# modules/spoke-preprod/main.tf — Spoke Pré-Prod
# Déploie : VNet Spoke Pré-Prod, sous-réseaux, NSG, UDR, peering
# =============================================================

resource "azurerm_virtual_network" "spoke_preprod" {
  name                = var.spoke_preprod_vnet_name
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.spoke_preprod_address_space
  tags                = var.tags
}

resource "azurerm_subnet" "web" {
  name                 = "snet-preprod-web"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.spoke_preprod.name
  address_prefixes     = [var.spoke_preprod_subnet_web]
}

resource "azurerm_subnet" "app" {
  name                 = "snet-preprod-app"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.spoke_preprod.name
  address_prefixes     = [var.spoke_preprod_subnet_app]
}

resource "azurerm_subnet" "db" {
  name                 = "snet-preprod-db"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.spoke_preprod.name
  address_prefixes     = [var.spoke_preprod_subnet_db]
}

# NSG basique Pré-Prod — même logique que Production
resource "azurerm_network_security_group" "preprod" {
  name                = "nsg-spoke-preprod"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  security_rule {
    name                       = "allow-ssh-from-bastion"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "10.0.3.0/26"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "deny-all-inbound"
    priority                   = 4096
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "web" {
  subnet_id                 = azurerm_subnet.web.id
  network_security_group_id = azurerm_network_security_group.preprod.id
}

resource "azurerm_subnet_network_security_group_association" "app" {
  subnet_id                 = azurerm_subnet.app.id
  network_security_group_id = azurerm_network_security_group.preprod.id
}

resource "azurerm_subnet_network_security_group_association" "db" {
  subnet_id                 = azurerm_subnet.db.id
  network_security_group_id = azurerm_network_security_group.preprod.id
}

# UDR Egress Forcing — même principe que Production
resource "azurerm_route_table" "egress" {
  name                          = "udr-egress-forcing-preprod"
  location                      = var.location
  resource_group_name           = var.resource_group_name
  disable_bgp_route_propagation = true
  tags                          = var.tags

  route {
    name                   = "route-all-to-firewall"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = var.azure_firewall_private_ip
  }
}

resource "azurerm_subnet_route_table_association" "web" {
  subnet_id      = azurerm_subnet.web.id
  route_table_id = azurerm_route_table.egress.id
}

resource "azurerm_subnet_route_table_association" "app" {
  subnet_id      = azurerm_subnet.app.id
  route_table_id = azurerm_route_table.egress.id
}

resource "azurerm_subnet_route_table_association" "db" {
  subnet_id      = azurerm_subnet.db.id
  route_table_id = azurerm_route_table.egress.id
}

# Peering Hub <-> Spoke Pré-Prod
resource "azurerm_virtual_network_peering" "spoke_to_hub" {
  name                      = "peer-spokepreprod-to-hub"
  resource_group_name       = var.resource_group_name
  virtual_network_name      = azurerm_virtual_network.spoke_preprod.name
  remote_virtual_network_id = var.hub_vnet_id
  allow_forwarded_traffic   = true
  use_remote_gateways       = true
}

resource "azurerm_virtual_network_peering" "hub_to_spoke" {
  name                      = "peer-hub-to-spokepreprod"
  resource_group_name       = var.resource_group_name
  virtual_network_name      = var.hub_vnet_name
  remote_virtual_network_id = azurerm_virtual_network.spoke_preprod.id
  allow_forwarded_traffic   = true
  allow_gateway_transit     = true
}
