# Staging Backend Configuration
# File: terraform/environments/staging/backend.hcl

resource_group_name  = "rg-terraform-state"
storage_account_name = "saterraformstate"
container_name       = "tfstate"
key                  = "staging.terraform.tfstate"
