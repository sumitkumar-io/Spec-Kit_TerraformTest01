# Production Backend Configuration
# File: terraform/environments/prod/backend.hcl

resource_group_name  = "rg-terraform-state"
storage_account_name = "saterraformstate"
container_name       = "tfstate"
key                  = "prod.terraform.tfstate"
