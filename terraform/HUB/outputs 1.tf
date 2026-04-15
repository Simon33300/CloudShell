# =============================================================
# modules/hub/outputs.tf
# =============================================================

output "hub_vnet_id" {
  value = azurerm_virtual_network.hub.id
}

output "hub_vnet_name" {
  value = azurerm_virtual_network.hub.name
}

output "firewall_private_ip" {
  value = azurerm_firewall.main.ip_configuration[0].private_ip_address
}

output "bastion_public_ip" {
  value = azurerm_public_ip.bastion.ip_address
}

output "vpn_gateway_public_ip" {
  value = azurerm_public_ip.vpn_gateway.ip_address
}

output "private_dns_zone_name" {
  value = azurerm_private_dns_zone.main.name
}

output "private_dns_zone_id" {
  value = azurerm_private_dns_zone.main.id
}
