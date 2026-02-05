locals {
  # Common naming prefix for all resources
  naming_prefix = "${var.project_name}-${var.environment}"

  # Mandatory tags applied to all resources per Constitution Principle VI
  common_tags = {
    Environment = var.environment
    Project     = var.project_name
    CostCenter  = var.cost_center
    ManagedBy   = "terraform"
    CreatedDate = timestamp()
  }

  # Azure resource group name
  resource_group_name = "rg-${local.naming_prefix}"

  # Virtual Network configuration
  vnet_name           = "vnet-${local.naming_prefix}"
  vnet_address_space  = var.vnet_address_space
  primary_subnet_name = "subnet-primary-${local.naming_prefix}"
  bastion_subnet_name = "AzureBastionSubnet"

  # Network Security Groups
  primary_nsg_name = "nsg-${local.naming_prefix}-compute"
  bastion_nsg_name = "nsg-${local.naming_prefix}-bastion"

  # Virtual Machine configuration
  vm_name = "vm-${local.naming_prefix}-01"

  # Storage accounts
  storage_account_diagnostics_name = "sa${replace(local.naming_prefix, "-", "")}diag"
  storage_account_logs_name        = "sa${replace(local.naming_prefix, "-", "")}logs"

  # Bastion configuration
  bastion_name       = "bastion-${local.naming_prefix}"
  bastion_public_ip  = "pip-bastion-${local.naming_prefix}"
}
