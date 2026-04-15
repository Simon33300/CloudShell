# =============================================================
# variables.tf — Projet Cloud Shield · FinTech Global
# Toutes les variables paramétrables de l'infrastructure
# =============================================================

# ----------------------------
# Général
# ----------------------------

variable "location" {
  description = "Région Azure cible"
  type        = string
  default     = "francecentral"
}

variable "resource_group_name" {
  description = "Nom du Resource Group principal"
  type        = string
  default     = "rg-cloudshield-prod"
}

variable "tags" {
  description = "Tags appliqués à toutes les ressources"
  type        = map(string)
  default = {
    projet      = "CloudShield"
    client      = "FinTechGlobal"
    environment = "production"
    owner       = "cabinet-conseil"
  }
}

# ----------------------------
# VNet Hub — 10.0.0.0/16
# ----------------------------

variable "hub_vnet_name" {
  description = "Nom du VNet Hub"
  type        = string
  default     = "vnet-hub-cloudshield"
}

variable "hub_vnet_address_space" {
  description = "Espace d'adressage du VNet Hub"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "hub_subnet_agw" {
  description = "Sous-réseau Application Gateway WAF v2"
  type        = string
  default     = "10.0.0.0/24"
}

variable "hub_subnet_firewall" {
  description = "Sous-réseau Azure Firewall (nom imposé par Azure)"
  type        = string
  default     = "10.0.1.0/26"
}

variable "hub_subnet_gateway" {
  description = "Sous-réseau VPN Gateway (nom imposé par Azure)"
  type        = string
  default     = "10.0.2.0/27"
}

variable "hub_subnet_bastion" {
  description = "Sous-réseau Azure Bastion (nom imposé par Azure)"
  type        = string
  default     = "10.0.3.0/26"
}

variable "hub_subnet_shared" {
  description = "Sous-réseau services partagés (DNS, Monitor)"
  type        = string
  default     = "10.0.4.0/24"
}

# ----------------------------
# VNet Spoke Production — 10.1.0.0/16
# ----------------------------

variable "spoke_prod_vnet_name" {
  description = "Nom du VNet Spoke Production"
  type        = string
  default     = "vnet-spoke-prod-cloudshield"
}

variable "spoke_prod_address_space" {
  description = "Espace d'adressage du Spoke Production"
  type        = list(string)
  default     = ["10.1.0.0/16"]
}

variable "spoke_prod_subnet_web" {
  description = "Sous-réseau Tier Web"
  type        = string
  default     = "10.1.1.0/24"
}

variable "spoke_prod_subnet_app" {
  description = "Sous-réseau Tier App"
  type        = string
  default     = "10.1.2.0/24"
}

variable "spoke_prod_subnet_db" {
  description = "Sous-réseau Tier DB"
  type        = string
  default     = "10.1.3.0/24"
}

variable "spoke_prod_subnet_pe" {
  description = "Sous-réseau Private Endpoints"
  type        = string
  default     = "10.1.4.0/28"
}

# ----------------------------
# VNet Spoke Pré-Prod — 10.2.0.0/16
# ----------------------------

variable "spoke_preprod_vnet_name" {
  description = "Nom du VNet Spoke Pré-Prod"
  type        = string
  default     = "vnet-spoke-preprod-cloudshield"
}

variable "spoke_preprod_address_space" {
  description = "Espace d'adressage du Spoke Pré-Prod"
  type        = list(string)
  default     = ["10.2.0.0/16"]
}

variable "spoke_preprod_subnet_web" {
  description = "Sous-réseau Web Pré-Prod"
  type        = string
  default     = "10.2.1.0/24"
}

variable "spoke_preprod_subnet_app" {
  description = "Sous-réseau App Pré-Prod"
  type        = string
  default     = "10.2.2.0/24"
}

variable "spoke_preprod_subnet_db" {
  description = "Sous-réseau DB Pré-Prod"
  type        = string
  default     = "10.2.3.0/24"
}

# ----------------------------
# VPN — On-Premise Lyon
# ----------------------------

variable "vpn_shared_key" {
  description = "Clé partagée IPSec pour le tunnel Lyon (à stocker dans Azure Key Vault en prod)"
  type        = string
  sensitive   = true
  default     = "ChangeMe-SecretKey-Lyon2024!"
}

variable "onprem_lyon_public_ip" {
  description = "IP publique du routeur de l'agence de Lyon"
  type        = string
  default     = "0.0.0.0" # A remplacer par l'IP réelle du routeur Lyon
}

variable "onprem_lyon_address_space" {
  description = "Espace d'adressage On-Premise Lyon"
  type        = list(string)
  default     = ["192.168.0.0/16"]
}

# ----------------------------
# VMs de test (PoC)
# ----------------------------

variable "vm_admin_username" {
  description = "Nom d'utilisateur administrateur des VMs"
  type        = string
  default     = "azureadmin"
}

variable "vm_admin_password" {
  description = "Mot de passe administrateur des VMs (à stocker dans Key Vault en prod)"
  type        = string
  sensitive   = true
  default     = "ChangeMe-P@ssw0rd2024!"
}

variable "vm_size" {
  description = "Taille des VMs de test (petite taille pour économiser les crédits étudiants)"
  type        = string
  default     = "Standard_B1s"
}
