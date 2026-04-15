# Cloud Shield — Infrastructure as Code (Terraform)
## Projet FinTech Global · Module Conformité, Référentiels & Protocoles Réseaux

---

## Structure du projet

```
terraform/
├── main.tf            # Point d'entrée — appelle les modules
├── variables.tf       # Toutes les variables paramétrables
├── outputs.tf         # Valeurs exportées après déploiement
└── modules/
    ├── hub/           # VNet Hub (Firewall, Bastion, VPN Gateway, AGW)
    ├── spoke-prod/    # VNet Spoke Production (Web/App/DB + NSG + UDR)
    └── spoke-preprod/ # VNet Spoke Pré-Prod
```

---

## Prérequis

- Terraform >= 1.5.0
- Azure CLI installé et connecté (`az login`)
- Un abonnement Azure actif (Azure for Students)

---

## Déploiement

### 1. Initialiser Terraform
```bash
terraform init
```

### 2. Vérifier le plan de déploiement
```bash
terraform plan
```

### 3. Déployer l'infrastructure
```bash
terraform apply
```

### 4. Détruire l'infrastructure (économie de crédits)
```bash
terraform destroy
```

---

## Gestion FinOps (crédits étudiants)

Les ressources coûteuses (Azure Firewall Premium, VPN Gateway, Bastion)
tournent à l'heure. Pour économiser les crédits :

```bash
# Le soir — détruire toute l'infrastructure
terraform destroy

# Le matin — recréer en ~10 minutes
terraform apply
```

---

## Variables importantes à modifier

Dans `variables.tf` :

| Variable | Description | Valeur par défaut |
|----------|-------------|-------------------|
| `onprem_lyon_public_ip` | IP publique du routeur Lyon | `0.0.0.0` (à remplacer) |
| `vpn_shared_key` | Clé IPSec partagée | À changer impérativement |
| `vm_admin_password` | Mot de passe VMs | À changer impérativement |

---

## Architecture déployée

- **VNet Hub** (10.0.0.0/16) : Azure Firewall Premium, VPN Gateway, Bastion, App Gateway WAF, DNS Privé
- **VNet Spoke Production** (10.1.0.0/16) : VMs Web/App/DB, NSG inter-tiers, UDR Egress Forcing, Private Endpoint Storage
- **VNet Spoke Pré-Prod** (10.2.0.0/16) : Même architecture, environnement de validation
- **VPN IPSec** : Tunnel chiffré AES-256 vers l'agence de Lyon (192.168.0.0/16)
