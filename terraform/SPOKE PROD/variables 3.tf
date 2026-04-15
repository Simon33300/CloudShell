# =============================================================
# modules/spoke-prod/variables.tf
# =============================================================

variable "resource_group_name"        { type = string }
variable "location"                   { type = string }
variable "tags"                       { type = map(string) }
variable "spoke_prod_vnet_name"       { type = string }
variable "spoke_prod_address_space"   { type = list(string) }
variable "spoke_prod_subnet_web"      { type = string }
variable "spoke_prod_subnet_app"      { type = string }
variable "spoke_prod_subnet_db"       { type = string }
variable "spoke_prod_subnet_pe"       { type = string }
variable "hub_vnet_id"                { type = string }
variable "hub_vnet_name"              { type = string }
variable "azure_firewall_private_ip"  { type = string }
variable "vm_admin_username"          { type = string }
variable "vm_size"                    { type = string }
variable "vm_admin_password" {
  type      = string
  sensitive = true
}
