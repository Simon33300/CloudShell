# =============================================================
# modules/spoke-prod/outputs.tf
# =============================================================

output "spoke_prod_vnet_id" {
  value = azurerm_virtual_network.spoke_prod.id
}

output "vm_web_private_ip" {
  value = azurerm_network_interface.web.private_ip_address
}

output "vm_app_private_ip" {
  value = azurerm_network_interface.app.private_ip_address
}

output "vm_db_private_ip" {
  value = azurerm_network_interface.db.private_ip_address
}
