# Quickstart: Deploy Azure Infrastructure via Terraform

**Phase**: Phase 1 Design (Getting Started Guide)  
**Date**: 2026-02-05  
**Purpose**: Step-by-step instructions for deploying Terraform infrastructure  
**Duration**: ~30 minutes from environment setup to running infrastructure

---

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Step 1: Prepare Your Environment](#step-1-prepare-your-environment)
3. [Step 2: Initialize State Backend](#step-2-initialize-state-backend)
4. [Step 3: Configure Terraform](#step-3-configure-terraform)
5. [Step 4: Plan Infrastructure](#step-4-plan-infrastructure)
6. [Step 5: Deploy Infrastructure](#step-5-deploy-infrastructure)
7. [Step 6: Verify Deployment](#step-6-verify-deployment)
8. [Step 7: Test Access](#step-7-test-access)
9. [Common Commands](#common-commands)
10. [Troubleshooting](#troubleshooting)

---

## Prerequisites

### Required
- **Azure Subscription**: Active subscription with owner or contributor role
- **Azure CLI**: Installed and authenticated (`az login`)
- **Terraform**: Version 1.5+ installed (`terraform version`)
- **Text Editor**: VS Code, Vim, or preferred editor
- **Terminal/Shell**: PowerShell, Bash, or preferred shell

### Recommended
- **Git**: Version control for Terraform code
- **tflint**: Terraform linting (`tflint --version`)
- **Azure Storage Explorer**: Browse state files and storage accounts
- **Service Principal**: Pre-created for CI/CD (optional for dev)

### Verification
```bash
# Verify prerequisites
az --version          # Azure CLI version
terraform version     # Terraform version (should be 1.5+)
az account show       # Verify Azure authentication
```

---

## Step 1: Prepare Your Environment

### 1A. Clone Repository (if using version control)

```bash
git clone https://github.com/your-org/terraform-azure-iac.git
cd terraform-azure-iac
git checkout 1-terraform-azure-iac
```

### 1B. Set Azure Subscription (if multiple subscriptions)

```bash
# List subscriptions
az account list --output table

# Set active subscription
az account set --subscription "YOUR-SUBSCRIPTION-ID-OR-NAME"
az account show  # Verify
```

### 1C. Create Resource Group (for state backend)

State backend requires a resource group and storage account. Create these first:

```bash
# Variables
BACKEND_RG_NAME="rg-terraform-state"
BACKEND_LOCATION="eastus"
BACKEND_STORAGE_ACCOUNT="saterraformstate$(openssl rand -hex 4)"  # Generate unique name

# Create resource group for state
az group create \
  --name $BACKEND_RG_NAME \
  --location $BACKEND_LOCATION

# Create storage account for state
az storage account create \
  --resource-group $BACKEND_RG_NAME \
  --name $BACKEND_STORAGE_ACCOUNT \
  --location $BACKEND_LOCATION \
  --sku Standard_LRS \
  --kind StorageV2 \
  --https-only true \
  --min-tls-version TLS1_2

# Create blob container for state files
az storage container create \
  --name tfstate \
  --account-name $BACKEND_STORAGE_ACCOUNT

# Enable versioning
az storage account blob-service-properties update \
  --account-name $BACKEND_STORAGE_ACCOUNT \
  --resource-group $BACKEND_RG_NAME \
  --enable-change-feed true \
  --enable-versioning true
```

### 1D. Get Storage Account Access Key

```bash
# Get storage account access key for backend configuration
az storage account keys list \
  --account-name $BACKEND_STORAGE_ACCOUNT \
  --resource-group $BACKEND_RG_NAME \
  --query "[0].value" --output tsv

# Save this key securely; you'll need it for backend configuration
```

---

## Step 2: Initialize State Backend

### 2A. Create backend.tf

Create a file `terraform/backend.tf`:

```hcl
terraform {
  required_version = ">= 1.5"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80"
    }
  }

  backend "azurerm" {
    resource_group_name  = "rg-terraform-state"
    storage_account_name = "saterraformstate<your-suffix>"  # Replace with your storage account name
    container_name       = "tfstate"
    key                  = "dev.terraform.tfstate"  # Change for staging/prod
  }
}
```

### 2B. Create backend-config.hcl

Create a file `terraform/backend-config.hcl`:

```hcl
resource_group_name  = "rg-terraform-state"
storage_account_name = "saterraformstate<your-suffix>"
container_name       = "tfstate"
key                  = "dev.terraform.tfstate"
```

### 2C. Initialize Terraform with Backend

```bash
cd terraform/

# Initialize with backend configuration
# Option 1: Interactive (will prompt for storage key)
terraform init

# Option 2: Using backend-config file
terraform init -backend-config=backend-config.hcl

# Option 3: Using environment variable
export ARM_ACCESS_KEY="<your-storage-account-key>"
terraform init
```

**Expected Output**:
```
Initializing the backend...
Successfully configured the Azure Storage Account backend.
Terraform has been successfully initialized!
```

---

## Step 3: Configure Terraform

### 3A. Create terraform.tfvars

Create a file `terraform/environments/dev/terraform.tfvars`:

```hcl
# Environment Configuration
location            = "eastus"
environment         = "dev"
project_name        = "terraform-azure-iac"
cost_center         = "engineering"
resource_group_name = "rg-terraform-dev"

# Network Configuration
vnet_address_space        = ["10.0.0.0/16"]
primary_subnet_cidr       = "10.0.1.0/24"
bastion_subnet_cidr       = "10.0.2.0/26"

# Compute Configuration
vm_size                = "Standard_B2s"
vm_admin_username      = "azureuser"
# vm_admin_password    # Set via -var or environment variable for security
vm_os_disk_size        = 30
vm_data_disk_size      = 100

# OS Configuration (Ubuntu 20.04 LTS)
os_publisher = "Canonical"
os_offer     = "0001-com-ubuntu-server-focal"
os_sku       = "20_04-lts-gen2"

# Bastion Configuration
bastion_sku = "Standard"

# Storage Configuration
storage_account_tier    = "Standard"
storage_replication     = "LRS"

# Tags
tags = {
  Owner        = "DevOps Team"
  Department   = "Infrastructure"
  CostCenter   = "engineering"
  Compliance   = "None"
}
```

### 3B. Set Admin Password (Secure Method)

**Option 1: Environment Variable**
```bash
export TF_VAR_vm_admin_password="MySecurePassword123!"
```

**Option 2: Interactive Prompt**
```bash
terraform plan -var 'vm_admin_password=MySecurePassword123!'
```

**Option 3: Azure KeyVault (Recommended for Production)**
```bash
# Store password in Azure KeyVault
az keyvault secret set \
  --vault-name "kv-terraform" \
  --name "vm-admin-password" \
  --value "MySecurePassword123!"

# Retrieve for Terraform
export TF_VAR_vm_admin_password=$(az keyvault secret show \
  --vault-name "kv-terraform" \
  --name "vm-admin-password" \
  --query value --output tsv)
```

### 3C. Create versions.tf (if not already present)

Create a file `terraform/versions.tf`:

```hcl
terraform {
  required_version = ">= 1.5"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5"
    }
  }
}

provider "azurerm" {
  features {}

  # Authentication via:
  # 1. az login (uses Azure CLI credentials)
  # 2. Environment variables (ARM_CLIENT_ID, ARM_CLIENT_SECRET, ARM_TENANT_ID, ARM_SUBSCRIPTION_ID)
  # 3. Service Principal
}

provider "random" {}
```

---

## Step 4: Plan Infrastructure

### 4A. Validate Terraform Code

```bash
# Check syntax
terraform validate

# Expected output: Success! The configuration is valid.
```

### 4B. Check Code Formatting

```bash
# Check formatting
terraform fmt -check -recursive .

# Auto-format if needed
terraform fmt -recursive .
```

### 4C. Run Terraform Plan

```bash
# Generate plan (non-destructive)
terraform plan -out=tfplan

# Or with variable file
terraform plan -var-file=environments/dev/terraform.tfvars -out=tfplan
```

**Review Output**:
- Expected resource count: ~13-15 resources
- Review resource names and configuration
- Verify no unexpected deletions
- Check estimated monthly cost (if supported by provider)

### 4D. Save Plan for Review

```bash
# Export plan summary
terraform plan -out=tfplan
terraform show tfplan > tfplan.txt

# Review tfplan.txt before applying
```

---

## Step 5: Deploy Infrastructure

### 5A. Review Plan Output

```bash
# Show plan details
terraform show tfplan

# Key things to verify:
# - Resource Group: rg-terraform-dev in eastus
# - Virtual Network: 10.0.0.0/16
# - Primary Subnet: 10.0.1.0/24
# - Bastion Subnet: 10.0.2.0/26 (named AzureBastionSubnet)
# - Virtual Machine: Standard_B2s with OS + 2 data disks
# - Storage Accounts: 2 accounts (diagnostics + logs)
```

### 5B. Apply Configuration

```bash
# Apply the saved plan (safest method)
terraform apply tfplan

# Or apply with auto-approval (less safe)
terraform apply -auto-approve

# Or apply specific module (for testing)
terraform apply -target=module.networking
```

**Expected Duration**: 5-10 minutes for complete infrastructure creation

**Expected Output**:
```
Apply complete! Resources: 15 added, 0 changed, 0 destroyed.

Outputs:
resource_group_name = "rg-terraform-dev"
vnet_id = "/subscriptions/.../Microsoft.Network/virtualNetworks/vnet-terraform-dev"
vm_id = "/subscriptions/.../Microsoft.Compute/virtualMachines/vm-terraform-dev-01"
vm_private_ip = "10.0.1.10"
bastion_host_id = "/subscriptions/.../Microsoft.Network/bastionHosts/bastion-terraform-dev"
diagnostics_storage_account_name = "saterraformdevdiag7k9x"
logs_storage_account_name = "saterraformdevlogs2m5p"
```

---

## Step 6: Verify Deployment

### 6A. Check Terraform State

```bash
# List resources
terraform state list

# Show resource details
terraform state show azurerm_resource_group.main
terraform state show azurerm_virtual_machine.main
terraform state show azurerm_bastion_host.main
```

### 6B. Verify in Azure Portal

```bash
# Using Azure CLI
az resource list --resource-group rg-terraform-dev --output table

# Verify specific resources
az network vnet show --resource-group rg-terraform-dev --name vnet-terraform-dev
az vm show --resource-group rg-terraform-dev --name vm-terraform-dev-01
az network bastion show --resource-group rg-terraform-dev --name bastion-terraform-dev
```

### 6C. Check Resource Tags

```bash
# Verify all resources have required tags
az resource list --resource-group rg-terraform-dev --query "[].tags" --output table

# Expected tags:
# Environment: dev
# Project: terraform-azure-iac
# CostCenter: engineering
# ManagedBy: terraform
```

### 6D. Verify Networking

```bash
# Check VNet
az network vnet show --resource-group rg-terraform-dev --name vnet-terraform-dev --output table

# Check subnets
az network vnet subnet list --resource-group rg-terraform-dev --vnet-name vnet-terraform-dev --output table

# Check NSGs
az network nsg list --resource-group rg-terraform-dev --output table
```

---

## Step 7: Test Access

### 7A. Connect to VM via Bastion

```bash
# Using Azure Portal:
1. Navigate to VM in portal
2. Click "Connect" → "Bastion"
3. Enter username: azureuser
4. Enter password: (from terraform.tfvars)
5. Click "Connect"

# Using Azure CLI (future enhancement):
az network bastion rdp --resource-group rg-terraform-dev \
  --name bastion-terraform-dev \
  --target-resource-id /subscriptions/.../vm-terraform-dev-01
```

### 7B. Verify Storage Access

```bash
# Get storage account connection string
az storage account show-connection-string \
  --resource-group rg-terraform-dev \
  --name saterraformdevdiag7k9x

# Verify HTTPS-only
az storage account show --resource-group rg-terraform-dev \
  --name saterraformdevdiag7k9x --query "supportsHttpsTrafficOnly"
# Expected: true
```

### 7C. Test Outbound Connectivity

```bash
# SSH to VM and test internet access
ssh -i /path/to/private/key azureuser@<vm-private-ip> -J bastion

# Once connected to VM:
curl https://www.microsoft.com  # Should succeed
curl http://www.example.com     # May fail depending on NSG rules
```

---

## Common Commands

### Workspace Management

```bash
# Create separate workspace for staging
terraform workspace new staging

# List workspaces
terraform workspace list

# Switch workspace
terraform workspace select staging

# Current workspace
terraform workspace show
```

### State Management

```bash
# Backup state file
terraform state pull > terraform.tfstate.backup

# Restore from backup
terraform state push terraform.tfstate.backup

# Check state for specific resource
terraform state show module.compute.azurerm_virtual_machine.main

# List all resources in state
terraform state list
```

### Planning & Updates

```bash
# Plan with new variable values
terraform plan -var 'vm_size=Standard_D2s_v3'

# Plan to destroy (review before destroy)
terraform plan -destroy

# Refresh state without changes
terraform refresh
```

### Resource-Specific Operations

```bash
# Target specific resource for plan/apply
terraform apply -target=module.compute

# Taint resource to force recreation
terraform taint azurerm_virtual_machine.main
terraform apply

# Untaint resource
terraform untaint azurerm_virtual_machine.main
```

### Debugging

```bash
# Enable verbose logging
TF_LOG=DEBUG terraform plan

# Log levels: TRACE, DEBUG, INFO, WARN, ERROR
TF_LOG=INFO terraform plan

# Save logs to file
TF_LOG=DEBUG TF_LOG_PATH=terraform-debug.log terraform plan
```

---

## Troubleshooting

### Issue: "Backend initialization failed"

**Symptoms**: Error about storage account authentication

**Solution**:
```bash
# Verify storage account exists
az storage account show --resource-group rg-terraform-state \
  --name saterraformstate<your-suffix>

# Verify container exists
az storage container exists --account-name saterraformstate<your-suffix> \
  --name tfstate

# Re-initialize backend
terraform init -reconfigure \
  -backend-config=backend-config.hcl
```

### Issue: "Quota exceeded" or "Region unavailable"

**Symptoms**: Azure error about resource quota or region availability

**Solution**:
```bash
# Check quota for region
az vm list-usage --location eastus --query \
  "[?name.value=='StandardBSFamily'].{limit:limit, usage:currentValue}"

# Try different region
terraform plan -var 'location=westus2'

# Check region availability
az vm list-skus --location westus2 --query \
  "[?name=='Standard_B2s']"
```

### Issue: "Invalid credentials" or "Authentication failed"

**Symptoms**: Error during terraform init or apply

**Solution**:
```bash
# Verify Azure authentication
az login
az account show

# Use service principal (for automation)
export ARM_CLIENT_ID="<service-principal-id>"
export ARM_CLIENT_SECRET="<service-principal-secret>"
export ARM_TENANT_ID="<tenant-id>"
export ARM_SUBSCRIPTION_ID="<subscription-id>"

terraform init
```

### Issue: "Storage account name already exists"

**Symptoms**: Error that storage account name is globally unique

**Solution**:
```bash
# Generate different random suffix
# Edit terraform/locals.tf and change random_string seed

# Or use environment variable to override
terraform apply -var 'storage_account_base_name=saterraformdev999'
```

### Issue: "NSG rule conflicts" or "Resource already exists"

**Symptoms**: Terraform reports resource already exists despite fresh deployment

**Solution**:
```bash
# Check state for orphaned resources
terraform state list

# Remove orphaned resource
terraform state rm azurerm_network_security_rule.example

# Refresh state and retry
terraform refresh
terraform apply
```

### Issue: "Bastion access fails" or "Cannot reach VM"

**Symptoms**: Cannot connect to VM via Bastion portal

**Solution**:
1. Verify VM is running: `az vm get-instance-view --resource-group rg-terraform-dev --name vm-terraform-dev-01 --query "instanceView.statuses"`
2. Verify NSG rules: `az network nsg rule list --resource-group rg-terraform-dev --nsg-name nsg-terraform-dev-bastion --output table`
3. Verify subnet is "AzureBastionSubnet": `az network vnet subnet show --resource-group rg-terraform-dev --vnet-name vnet-terraform-dev --name AzureBastionSubnet`
4. Wait 5 minutes for Bastion to fully deploy
5. Refresh Azure portal browser

### Issue: Cost higher than expected

**Symptoms**: Monthly Azure bill higher than estimated

**Solution**:
```bash
# Review resource types and sizing
terraform show | grep -i "size\|tier\|sku"

# Use lower-cost alternatives
terraform plan -var 'vm_size=Standard_B1s' \
               -var 'bastion_sku=Basic' \
               -var 'storage_account_tier=Standard'

# Check running time and deallocate if not needed
az vm deallocate --resource-group rg-terraform-dev --name vm-terraform-dev-01
```

### Issue: "Plan shows unexpected changes"

**Symptoms**: Terraform plan shows resource modifications you didn't request

**Solution**:
```bash
# Refresh state to match actual Azure resources
terraform refresh

# Check for local Terraform configuration changes
git diff *.tf

# Verify variable values match expectations
terraform plan -var-file environments/dev/terraform.tfvars

# If drift detected, review changes before applying
terraform plan -out=tfplan
terraform show tfplan
```

---

## Next Steps After Deployment

1. **Configure Monitoring**: Set up Azure Monitor alerts for VM health
2. **Enable Diagnostics**: Configure VM Guest Diagnostic Extension
3. **Automate Deployments**: Integrate with CI/CD pipeline (GitHub Actions, Azure DevOps)
4. **Multi-Environment**: Replicate for staging and production
5. **Backup Strategy**: Set up disk snapshots and backup policies
6. **Documentation**: Update README with deployment procedures and team runbooks

---

## Cleanup (Destroy Infrastructure)

```bash
# Plan destruction (non-destructive)
terraform plan -destroy

# Destroy infrastructure
terraform destroy

# Or destroy specific module
terraform destroy -target=module.bastion

# Force destroy without confirmation
terraform destroy -auto-approve
```

**Warning**: Destroying removes all resources and data. Ensure backups exist before destroying production environments.

---

## Support & Resources

- [Terraform Documentation](https://www.terraform.io/docs/)
- [Azure Provider Docs](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
- [Azure CLI Reference](https://learn.microsoft.com/en-us/cli/azure/reference-index)
- [Azure Architecture Center](https://learn.microsoft.com/en-us/azure/architecture/)

---

**Status**: ✅ **QUICKSTART COMPLETE** - Ready for production deployment

