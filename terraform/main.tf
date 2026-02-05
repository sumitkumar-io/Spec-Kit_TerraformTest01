# Azure Resource Group
resource "azurerm_resource_group" "main" {
  name       = local.resource_group_name
  location   = var.azure_region
  tags       = local.common_tags
}

# Module: Networking (VNet, Subnets, NSGs, NAT Gateway)
module "networking" {
  source = "./modules/networking"

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  vnet_name           = local.vnet_name
  vnet_address_space  = var.vnet_address_space
  primary_subnet_name = local.primary_subnet_name
  primary_subnet_cidr = var.primary_subnet_cidr
  bastion_subnet_name = local.bastion_subnet_name
  bastion_subnet_cidr = var.bastion_subnet_cidr

  primary_nsg_name = local.primary_nsg_name
  bastion_nsg_name = local.bastion_nsg_name

  tags = merge(
    local.common_tags,
    {
      ResourceType = "Networking"
      Purpose      = "foundational"
    }
  )
}

# Module: Compute (VM, NICs, Disks, Managed Identity)
module "compute" {
  source = "./modules/compute"

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  vm_name             = local.vm_name
  vm_size             = var.vm_size
  subnet_id           = module.networking.primary_subnet_id
  primary_nsg_id      = module.networking.primary_nsg_id
  vm_admin_username   = var.vm_admin_username
  vm_admin_password   = var.vm_admin_password

  vm_image_publisher = var.vm_image_publisher
  vm_image_offer     = var.vm_image_offer
  vm_image_sku       = var.vm_image_sku
  vm_image_version   = var.vm_image_version

  os_disk_size_gb    = var.vm_os_disk_size_gb
  data_disk_size_gb  = var.vm_data_disk_size_gb
  data_disk_count    = var.vm_data_disk_count

  # For managed identity RBAC to storage accounts
  logs_storage_account_id = module.storage.logs_storage_account_id

  tags = merge(
    local.common_tags,
    {
      ResourceType = "Compute"
      Purpose      = "workload-host"
    }
  )

  depends_on = [module.networking]
}

# Module: Bastion (Azure Bastion Host for secure VM access)
module "bastion" {
  source = "./modules/bastion"

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  bastion_name       = local.bastion_name
  bastion_sku        = var.bastion_sku
  bastion_subnet_id  = module.networking.bastion_subnet_id
  bastion_public_ip  = local.bastion_public_ip
  vnet_id            = module.networking.vnet_id

  tags = merge(
    local.common_tags,
    {
      ResourceType = "Security"
      Purpose      = "secure-access"
    }
  )

  depends_on = [module.networking]
}

# Module: Storage (Storage Accounts for diagnostics and logs)
module "storage" {
  source = "./modules/storage"

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  storage_account_tier             = var.storage_account_tier
  storage_account_replication_type = var.storage_account_replication_type
  storage_account_https_only       = var.storage_account_https_only
  storage_account_min_tls_version  = var.storage_account_min_tls_version

  environment  = var.environment
  project_name = var.project_name

  tags = merge(
    local.common_tags,
    {
      ResourceType = "Storage"
      Purpose      = "diagnostics-and-logs"
    }
  )
}
