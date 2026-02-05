# Terraform Infrastructure as Code: Azure Static Website Infrastructure

This repository contains the Terraform Infrastructure-as-Code for translating the approved Azure architecture diagram into modular, production-ready infrastructure.

## Overview

This Terraform configuration deploys the following Azure resources:

- **Virtual Network (VNet)**: 10.0.0.0/16 with 2 subnets
  - Primary subnet: 10.0.1.0/24 (compute workloads)
  - Bastion subnet: 10.0.2.0/26 (secure access)
- **Network Security Groups (NSGs)**: 
  - Primary NSG: Deny-by-default with explicit allows for SSH/RDP/HTTPS
  - Bastion NSG: Allow HTTPS inbound, SSH/RDP outbound to compute
- **Azure Virtual Machine (VM)**: 
  - SKU: Standard_B2s with Ubuntu 20.04 LTS
  - Disks: 30GB OS + 2× 100GB data disks
  - Managed identity for Azure service authentication
- **Azure Bastion**: Standard SKU for browser-based secure remote access
- **Storage Accounts**: 
  - Diagnostics account (VM extension logs)
  - Logs account (application logs)
  - Both: HTTPS-only, LRS redundancy, encryption at rest
- **NAT Gateway**: For outbound Internet connectivity from compute subnet

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│  Azure Resource Group (rg-terraform-{env})                   │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  Virtual Network (10.0.0.0/16)                      │   │
│  ├─────────────────────────────────────────────────────┤   │
│  │                                                       │   │
│  │  ┌──────────────────┐     ┌──────────────────────┐  │   │
│  │  │ Primary Subnet   │     │ Bastion Subnet       │  │   │
│  │  │ 10.0.1.0/24      │     │ 10.0.2.0/26          │  │   │
│  │  │                  │     │                      │  │   │
│  │  │ ┌──────────────┐ │     │ ┌────────────────┐  │  │   │
│  │  │ │     VM       │ │     │ │  Azure Bastion │  │  │   │
│  │  │ │ Standard_B2s │ │     │ │  Standard SKU  │  │  │   │
│  │  │ │ + 3 disks    │ │     │ │ (HTTPS inbound)│  │  │   │
│  │  │ └──────────────┘ │     │ └────────────────┘  │  │   │
│  │  │                  │     │                      │  │   │
│  │  │ NSG: Deny-All    │     │ NSG: Allow HTTPS    │  │   │
│  │  │  - SSH/RDP       │     │  - SSH/RDP out      │  │   │
│  │  │  - HTTPS out     │     │                      │  │   │
│  │  └──────────────────┘     └──────────────────────┘  │   │
│  │                                                       │   │
│  │  NAT Gateway (Outbound connectivity)                │   │
│  └─────────────────────────────────────────────────────┘   │
│                                                               │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  Storage Accounts                                   │   │
│  │  • Diagnostics (VM logs)      - HTTPS-only, LRS    │   │
│  │  • Application Logs (custom)  - HTTPS-only, LRS    │   │
│  └─────────────────────────────────────────────────────┘   │
│                                                               │
└─────────────────────────────────────────────────────────────┘
```

## Prerequisites

- **Terraform** 1.5.0 or higher ([install](https://www.terraform.io/downloads))
- **Azure CLI** 2.40.0 or higher ([install](https://docs.microsoft.com/cli/azure/install-azure-cli))
- **Azure Account** with appropriate permissions to create resources
- **Git** for version control

### Azure Permissions Required

- `Contributor` role on target subscription (for resource creation)
- Access to create resource groups and storage accounts
- Permission to create role assignments (for managed identity RBAC)

## Quick Start

### 1. Authentication

```bash
# Login to Azure
az login

# Set default subscription (if you have multiple)
az account set --subscription "your-subscription-id"
```

### 2. Initialize Backend

```bash
# Create Azure Storage backend for state management
./scripts/init-state-backend.sh

# This creates a storage account and blob container for terraform.tfstate
```

### 3. Configure Environment

```bash
# Copy example variables
cp terraform/environments/dev/terraform.tfvars.example \
   terraform/environments/dev/terraform.tfvars

# Edit with your specific values
nano terraform/environments/dev/terraform.tfvars
```

### 4. Initialize Terraform

```bash
cd terraform

# Initialize with backend configuration
terraform init -backend-config="environments/dev/backend.hcl"

# Validate configuration
terraform validate
```

### 5. Plan Infrastructure

```bash
# Review the infrastructure that will be created
terraform plan -var-file="environments/dev/terraform.tfvars" -out=tfplan
```

### 6. Apply Infrastructure

```bash
# Deploy infrastructure (requires confirmation)
terraform apply tfplan

# Save the state file (already in backend, but good for records)
terraform show > infrastructure-$(date +%Y%m%d).json
```

### 7. Access Virtual Machine

```bash
# Via Azure Bastion (browser-based)
# 1. Navigate to Azure Portal → Virtual Machine
# 2. Click "Connect" → "Bastion"
# 3. Enter credentials

# Via SSH/RDP (requires bastion port forwarding)
# Get VM private IP
az vm show -d --resource-group "rg-terraform-dev" --name "vm-terraform-dev-01" --query privateIps -o tsv

# SSH through bastion
ssh -o ProxyCommand="az network bastion ssh --name bastion-terraform-dev --resource-group rg-terraform-dev --target-resource-id /subscriptions/...{vm-id} --auth-type password" admin@10.0.1.4
```

## Project Structure

```
terraform/
├── main.tf                    # Root module orchestration
├── variables.tf              # Root-level inputs
├── outputs.tf                # Root-level outputs
├── locals.tf                 # Common tags and naming
├── versions.tf               # Terraform and provider versions
├── providers.tf              # Azure provider configuration
├── backend.tf                # Terraform state backend
│
├── modules/
│   ├── networking/           # VNet, Subnets, NSGs, NAT Gateway
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── locals.tf
│   ├── compute/              # VM, NICs, Managed Disks, Managed Identity
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── locals.tf
│   ├── bastion/              # Bastion Host, Subnet, NSG
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── locals.tf
│   └── storage/              # Storage Accounts, Containers
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│       └── locals.tf
│
├── environments/
│   ├── dev/
│   │   ├── terraform.tfvars
│   │   └── backend.hcl
│   ├── staging/
│   │   ├── terraform.tfvars
│   │   └── backend.hcl
│   └── prod/
│       ├── terraform.tfvars
│       └── backend.hcl
│
├── scripts/
│   ├── validate.sh           # Terraform validation script
│   └── init-state-backend.sh # Azure Storage backend initialization
│
├── README.md                 # This file
├── VARIABLES.md              # Variable documentation
├── OUTPUTS.md                # Output documentation
├── ARCHITECTURE.md           # Architecture reference
└── .gitignore                # Git ignore patterns
```

## Configuration

### Mandatory Variables

Edit `terraform/environments/{dev,staging,prod}/terraform.tfvars`:

```hcl
# Environment name (dev, staging, prod)
environment = "dev"

# Project name for resource naming
project_name = "terraform"

# Azure region
azure_region = "eastus"

# Cost center for chargeback
cost_center = "engineering"

# Virtual Network address space
vnet_address_space = ["10.0.0.0/16"]

# VM administrator username
vm_admin_username = "azureuser"

# VM administrator password (use Azure Key Vault in production!)
vm_admin_password = "P@ssw0rd1234!"
```

### Optional Variables

See `terraform/VARIABLES.md` for complete list of configuration options.

## Usage

### Deploy a Specific Module

```bash
# Deploy only networking infrastructure
terraform apply -target=module.networking

# Deploy only compute resources
terraform apply -target=module.compute

# Deploy multiple modules
terraform apply -target=module.networking -target=module.bastion
```

### Destroy Infrastructure

```bash
# Plan destruction
terraform plan -destroy

# Destroy all resources
terraform destroy

# Destroy specific module
terraform destroy -target=module.compute
```

### View Current Infrastructure

```bash
# Show all resources in current state
terraform state list

# Show specific resource details
terraform state show module.networking.azurerm_virtual_network.main

# Export state as JSON
terraform show -json | jq . > infrastructure-$(date +%Y%m%d).json
```

## Cost Tracking

All resources are tagged with mandatory cost allocation tags:

- **Environment**: dev, staging, prod
- **Project**: Project name
- **CostCenter**: Department/cost center code
- **ManagedBy**: terraform (indicates IaC-managed)

View costs by tag:

```bash
# Query costs for dev environment
az costmanagement query \
  --scope "/subscriptions/{subscription-id}/resourceGroups/rg-terraform-dev" \
  --timeframe MonthToDate \
  --granularity Monthly \
  --metrics "EstimatedCharges"
```

## Security

### Security Features

✅ **Network Security**:
- Deny-by-default NSG rules (explicit allows only)
- Bastion host for secure VM access (no public IP on VM)
- NAT Gateway for outbound connectivity

✅ **Storage Security**:
- HTTPS-only storage accounts
- TLS 1.2 minimum encryption
- Encryption at rest (Azure default)

✅ **Identity & Access**:
- Managed identity for VM Azure service access
- Role-based access control (RBAC) for storage
- No hardcoded credentials

✅ **State Management**:
- Remote state in encrypted Azure Storage
- State locking to prevent concurrent modifications
- Versioning enabled for state recovery

### Secrets Management

⚠️ **Important**: Do NOT store secrets in version control!

For production deployments:

```bash
# Use Azure Key Vault for passwords
export TF_VAR_vm_admin_password=$(az keyvault secret show \
  --vault-name "kv-terraform" \
  --name "vm-admin-password" \
  --query value -o tsv)

# Or use Terraform variable (-var flag)
terraform apply -var="vm_admin_password=$(az keyvault secret show ...)"
```

## Troubleshooting

### Issue: "InvalidTemplateDeployment" Error

**Solution**: Ensure all required variables are set and valid.

```bash
terraform validate
terraform plan -var-file="environments/dev/terraform.tfvars"
```

### Issue: State Lock Timeout

**Solution**: Someone else is running terraform apply. Wait or force unlock (careful!):

```bash
# Check lock status
terraform force-unlock <LOCK-ID>
```

### Issue: "Subscription Does Not Have Permissions"

**Solution**: Verify Azure authentication and subscription access.

```bash
# Check current authentication
az account show

# List available subscriptions
az account list --output table

# Switch subscription
az account set --subscription "<SUBSCRIPTION-ID>"
```

### Issue: Bastion Cannot Access VM

**Solution**: Verify NSG rules and network connectivity.

```bash
# Check primary subnet NSG rules
az network nsg rule list --resource-group "rg-terraform-dev" \
  --nsg-name "nsg-terraform-dev-compute" --output table

# Verify bastion subnet contains correct NSG
az network vnet subnet show --resource-group "rg-terraform-dev" \
  --vnet-name "vnet-terraform-dev" \
  --name "AzureBastionSubnet" --query networkSecurityGroup
```

## Documentation

- **[ARCHITECTURE.md](ARCHITECTURE.md)**: Detailed architecture reference
- **[VARIABLES.md](VARIABLES.md)**: Complete input variable documentation
- **[OUTPUTS.md](OUTPUTS.md)**: Complete output documentation
- **[Spec Document](../spec.md)**: Feature specification and requirements
- **[Quickstart Guide](../quickstart.md)**: Step-by-step deployment walkthrough

## Support & Contribution

For issues, questions, or contributions:

1. Review this README and troubleshooting section
2. Check [Terraform Azure Provider Documentation](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
3. Review [Terraform Best Practices](https://www.terraform.io/docs/cloud/guides/recommended-practices.html)

## License

This infrastructure code is part of the TerraformTest01 project.

---

**Last Updated**: 2026-02-05  
**Terraform Version**: 1.5.0+  
**Azure Provider Version**: 3.80.0+
