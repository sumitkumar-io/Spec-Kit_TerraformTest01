# Development Backend Configuration
# File: terraform/environments/dev/backend.hcl
# Usage: terraform init -backend-config="environments/dev/backend.hcl"

# Azure Storage backend configuration for state management
# These values should be updated based on your actual Azure Storage setup

# Resource group containing the state storage account
resource_group_name = "rg-terraform-state"

# Storage account name (must be globally unique)
# Format: saterraformstate<random>
storage_account_name = "saterraformstate"

# Blob container name for storing state files
container_name = "tfstate"

# State file name for this environment
key = "dev.terraform.tfstate"

# ℹ️  SETUP INSTRUCTIONS:
# 1. Create Azure Storage backend using the script:
#    ./scripts/init-state-backend.sh
#
# 2. Update the values above with your storage account details
#
# 3. Initialize Terraform with backend configuration:
#    terraform init \
#      -backend-config="resource_group_name=rg-terraform-state" \
#      -backend-config="storage_account_name=saterraformstate" \
#      -backend-config="container_name=tfstate" \
#      -backend-config="key=dev.terraform.tfstate"
