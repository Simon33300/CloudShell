# =============================================================
# outputs.tf — Projet Cloud Shield · FinTech Global
# Valeurs exportées après terraform apply
# =============================================================

output "resource_group_name" {
  description = "Nom du Resource Group déployé"
  value       = azurerm_resource_group.main.name
}

output "hub_vnet_id" {
  description = "ID du VNet Hub"
  value       = module.hub.hub_vnet_id
}

output "spoke_prod_vnet_id" {
  description = "ID du VNet Spoke Production"
  value       = module.spoke_prod.spoke_prod_vnet_id
}

output "spoke_preprod_vnet_id" {
  description = "ID du VNet Spoke Pré-Prod"
  value       = module.spoke_preprod.spoke_preprod_vnet_id
}

output "bastion_public_ip" {
  description = "IP publique du Azure Bastion"
  value       = module.hub.bastion_public_ip
}

output "vpn_gateway_public_ip" {
  description = "IP publique de la VPN Gateway (à communiquer à l'agence de Lyon)"
  value       = module.hub.vpn_gateway_public_ip
}

output "firewall_private_ip" {
  description = "IP privée du Azure Firewall (utilisée dans les UDR)"
  value       = module.hub.firewall_private_ip
}

output "vm_web_private_ip" {
  description = "IP privée de la VM Web (Tier Présentation)"
  value       = module.spoke_prod.vm_web_private_ip
}

output "vm_app_private_ip" {
  description = "IP privée de la VM App (Tier Traitement)"
  value       = module.spoke_prod.vm_app_private_ip
}

output "vm_db_private_ip" {
  description = "IP privée de la VM DB (Tier Stockage)"
  value       = module.spoke_prod.vm_db_private_ip
}
