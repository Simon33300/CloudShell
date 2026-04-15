# =============================================================
# modules/hub/variables.tf
# =============================================================

variable "resource_group_name"       { type = string }
variable "location"                  { type = string }
variable "tags"                      { type = map(string) }
variable "hub_vnet_name"             { type = string }
variable "hub_vnet_address_space"    { type = list(string) }
variable "hub_subnet_agw"            { type = string }
variable "hub_subnet_firewall"       { type = string }
variable "hub_subnet_gateway"        { type = string }
variable "hub_subnet_bastion"        { type = string }
variable "hub_subnet_shared"         { type = string }
variable "onprem_lyon_public_ip"     { type = string }
variable "onprem_lyon_address_space" { type = list(string) }
variable "vpn_shared_key" {
  type      = string
  sensitive = true
}
