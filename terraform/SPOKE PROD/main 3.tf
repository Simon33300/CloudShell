# =============================================================
# modules/spoke-prod/main.tf — Spoke Production
# Déploie : VNet Spoke Prod, sous-réseaux, NSG, UDR,
#           VMs de test (Web/App/DB), Private Endpoint, peering
# =============================================================

# ----------------------------
# VNet Spoke Production
# ----------------------------

resource "azurerm_virtual_network" "spoke_prod" {
  name                = var.spoke_prod_vnet_name
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.spoke_prod_address_space
  tags                = var.tags
}

# ----------------------------
# Sous-réseaux Spoke Production
# ----------------------------

resource "azurerm_subnet" "web" {
  name                 = "snet-prod-web"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.spoke_prod.name
  address_prefixes     = [var.spoke_prod_subnet_web]
}

resource "azurerm_subnet" "app" {
  name                 = "snet-prod-app"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.spoke_prod.name
  address_prefixes     = [var.spoke_prod_subnet_app]
}

resource "azurerm_subnet" "db" {
  name                 = "snet-prod-db"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.spoke_prod.name
  address_prefixes     = [var.spoke_prod_subnet_db]
}

resource "azurerm_subnet" "pe" {
  name                 = "snet-prod-pe"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.spoke_prod.name
  address_prefixes     = [var.spoke_prod_subnet_pe]
}

# ----------------------------
# NSG — snet-prod-web
# Autorise : HTTP depuis App Gateway uniquement
# Bloque : tout accès direct depuis Internet
# ----------------------------

resource "azurerm_network_security_group" "web" {
  name                = "nsg-snet-prod-web"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  # Autorise HTTP entrant depuis le sous-réseau App Gateway
  security_rule {
    name                       = "allow-http-from-agw"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "10.0.0.0/24"
    destination_address_prefix = var.spoke_prod_subnet_web
  }

  # Autorise SSH depuis Bastion uniquement
  security_rule {
    name                       = "allow-ssh-from-bastion"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "10.0.3.0/26"
    destination_address_prefix = var.spoke_prod_subnet_web
  }

  # Bloque tout le reste en entrée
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
  network_security_group_id = azurerm_network_security_group.web.id
}

# ----------------------------
# NSG — snet-prod-app
# Autorise : port 8080 depuis Web uniquement
# ----------------------------

resource "azurerm_network_security_group" "app" {
  name                = "nsg-snet-prod-app"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  security_rule {
    name                       = "allow-app-from-web"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "8080"
    source_address_prefix      = var.spoke_prod_subnet_web
    destination_address_prefix = var.spoke_prod_subnet_app
  }

  security_rule {
    name                       = "allow-ssh-from-bastion"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "10.0.3.0/26"
    destination_address_prefix = var.spoke_prod_subnet_app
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

resource "azurerm_subnet_network_security_group_association" "app" {
  subnet_id                 = azurerm_subnet.app.id
  network_security_group_id = azurerm_network_security_group.app.id
}

# ----------------------------
# NSG — snet-prod-db
# Autorise : MySQL (3306) depuis App uniquement
# Bloque tout le reste — tier le plus sensible
# ----------------------------

resource "azurerm_network_security_group" "db" {
  name                = "nsg-snet-prod-db"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  security_rule {
    name                       = "allow-mysql-from-app"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "3306"
    source_address_prefix      = var.spoke_prod_subnet_app
    destination_address_prefix = var.spoke_prod_subnet_db
  }

  security_rule {
    name                       = "allow-ssh-from-bastion"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "10.0.3.0/26"
    destination_address_prefix = var.spoke_prod_subnet_db
  }

  # Bloque explicitement le Web vers la DB — Zero Trust
  security_rule {
    name                       = "deny-web-to-db"
    priority                   = 200
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = var.spoke_prod_subnet_web
    destination_address_prefix = var.spoke_prod_subnet_db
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

resource "azurerm_subnet_network_security_group_association" "db" {
  subnet_id                 = azurerm_subnet.db.id
  network_security_group_id = azurerm_network_security_group.db.id
}

# ----------------------------
# UDR — Egress Forcing
# Force tout le trafic sortant vers Azure Firewall
# Répond à l'exigence 4b du cahier des charges
# ----------------------------

resource "azurerm_route_table" "egress" {
  name                          = "udr-egress-forcing-prod"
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

# Association UDR sur les sous-réseaux de production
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

# ----------------------------
# VMs de test PoC (Standard_B1s pour économiser les crédits)
# ----------------------------

resource "azurerm_network_interface" "web" {
  name                = "nic-vm-web-prod"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  ip_configuration {
    name                          = "ipconfig-web"
    subnet_id                     = azurerm_subnet.web.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_linux_virtual_machine" "web" {
  name                            = "vm-web-prod"
  location                        = var.location
  resource_group_name             = var.resource_group_name
  size                            = var.vm_size
  admin_username                  = var.vm_admin_username
  admin_password                  = var.vm_admin_password
  disable_password_authentication = false
  network_interface_ids           = [azurerm_network_interface.web.id]
  tags                            = var.tags

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
}

resource "azurerm_network_interface" "app" {
  name                = "nic-vm-app-prod"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  ip_configuration {
    name                          = "ipconfig-app"
    subnet_id                     = azurerm_subnet.app.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_linux_virtual_machine" "app" {
  name                            = "vm-app-prod"
  location                        = var.location
  resource_group_name             = var.resource_group_name
  size                            = var.vm_size
  admin_username                  = var.vm_admin_username
  admin_password                  = var.vm_admin_password
  disable_password_authentication = false
  network_interface_ids           = [azurerm_network_interface.app.id]
  tags                            = var.tags

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
}

resource "azurerm_network_interface" "db" {
  name                = "nic-vm-db-prod"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  ip_configuration {
    name                          = "ipconfig-db"
    subnet_id                     = azurerm_subnet.db.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_linux_virtual_machine" "db" {
  name                            = "vm-db-prod"
  location                        = var.location
  resource_group_name             = var.resource_group_name
  size                            = var.vm_size
  admin_username                  = var.vm_admin_username
  admin_password                  = var.vm_admin_password
  disable_password_authentication = false
  network_interface_ids           = [azurerm_network_interface.db.id]
  tags                            = var.tags

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
}

# ----------------------------
# Storage Account + Private Endpoint
# Répond à l'exigence 5 du cahier des charges
# ----------------------------

resource "azurerm_storage_account" "backup" {
  name                            = "stftgbackupcloudshield"
  resource_group_name             = var.resource_group_name
  location                        = var.location
  account_tier                    = "Standard"
  account_replication_type        = "GRS"
  public_network_access_enabled   = false
  tags                            = var.tags
}

resource "azurerm_private_endpoint" "storage" {
  name                = "pe-storage-backup"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = azurerm_subnet.pe.id
  tags                = var.tags

  private_service_connection {
    name                           = "psc-storage-backup"
    private_connection_resource_id = azurerm_storage_account.backup.id
    subresource_names              = ["blob"]
    is_manual_connection           = false
  }
}

# ----------------------------
# Peering Hub <-> Spoke Production
# ----------------------------

resource "azurerm_virtual_network_peering" "spoke_to_hub" {
  name                      = "peer-spokeprod-to-hub"
  resource_group_name       = var.resource_group_name
  virtual_network_name      = azurerm_virtual_network.spoke_prod.name
  remote_virtual_network_id = var.hub_vnet_id
  allow_forwarded_traffic   = true
  use_remote_gateways       = true
}

resource "azurerm_virtual_network_peering" "hub_to_spoke" {
  name                      = "peer-hub-to-spokeprod"
  resource_group_name       = var.resource_group_name
  virtual_network_name      = var.hub_vnet_name
  remote_virtual_network_id = azurerm_virtual_network.spoke_prod.id
  allow_forwarded_traffic   = true
  allow_gateway_transit     = true
}
