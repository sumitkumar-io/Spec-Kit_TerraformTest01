terraform {
  backend "azurerm" {
    # These values are configured during terraform init with -backend-config flag
    # Example: terraform init -backend-config="key=dev.terraform.tfstate" \
    #            -backend-config="resource_group_name=rg-terraform-state" \
    #            -backend-config="storage_account_name=saterraformstate" \
    #            -backend-config="container_name=tfstate"
  }
}
