provider "azurerm" {
  features {}

  # Ensure subscription is configured (can also use environment variables or Azure CLI)
  # subscription_id = var.subscription_id
  # tenant_id       = var.tenant_id
}

provider "random" {
  # No configuration needed for random provider
}
