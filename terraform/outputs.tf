# Resource Group
output "resource_group_id" {
  description = "Azure Resource Group ID"
  value       = azurerm_resource_group.main.id
}

output "resource_group_name" {
  description = "Azure Resource Group name"
  value       = azurerm_resource_group.main.name
}

# Virtual Network Outputs
output "vnet_id" {
  description = "Virtual Network ID"
  value       = module.networking.vnet_id
}

output "vnet_name" {
  description = "Virtual Network name"
  value       = module.networking.vnet_name
}

output "vnet_address_space" {
  description = "Virtual Network address space"
  value       = module.networking.vnet_address_space
}

output "primary_subnet_id" {
  description = "Primary subnet ID (compute resources)"
  value       = module.networking.primary_subnet_id
}

output "primary_subnet_cidr" {
  description = "Primary subnet CIDR block"
  value       = module.networking.primary_subnet_cidr
}

output "bastion_subnet_id" {
  description = "Bastion subnet ID"
  value       = module.networking.bastion_subnet_id
}

output "bastion_subnet_cidr" {
  description = "Bastion subnet CIDR block"
  value       = module.networking.bastion_subnet_cidr
}

output "primary_nsg_id" {
  description = "Primary Network Security Group ID"
  value       = module.networking.primary_nsg_id
}

output "bastion_nsg_id" {
  description = "Bastion Network Security Group ID"
  value       = module.networking.bastion_nsg_id
}

output "nat_gateway_id" {
  description = "NAT Gateway ID"
  value       = module.networking.nat_gateway_id
}

output "nat_gateway_public_ip" {
  description = "NAT Gateway public IP address"
  value       = module.networking.nat_gateway_public_ip
}

# Compute Outputs
output "vm_id" {
  description = "Virtual Machine ID"
  value       = module.compute.vm_id
}

output "vm_name" {
  description = "Virtual Machine name"
  value       = module.compute.vm_name
}

output "vm_size" {
  description = "Virtual Machine SKU"
  value       = module.compute.vm_size
}

output "vm_private_ip" {
  description = "VM private IP address"
  value       = module.compute.vm_private_ip
}

output "vm_private_ip_all" {
  description = "All VM private IP addresses"
  value       = module.compute.vm_private_ip_all
}

output "network_interface_id" {
  description = "Primary Network Interface ID"
  value       = module.compute.network_interface_id
}

output "network_interface_private_ip" {
  description = "Primary NIC private IP"
  value       = module.compute.network_interface_private_ip
}

output "os_disk_id" {
  description = "VM OS disk ID"
  value       = module.compute.os_disk_id
}

output "os_disk_size_gb" {
  description = "VM OS disk size in GB"
  value       = module.compute.os_disk_size_gb
}

output "data_disk_ids" {
  description = "List of VM data disk IDs"
  value       = module.compute.data_disk_ids
}

output "data_disk_sizes_gb" {
  description = "List of VM data disk sizes in GB"
  value       = module.compute.data_disk_sizes_gb
}

output "managed_identity_id" {
  description = "Managed Identity ID"
  value       = module.compute.managed_identity_id
}

output "managed_identity_principal_id" {
  description = "Managed Identity principal ID (for RBAC)"
  value       = module.compute.managed_identity_principal_id
}

# Bastion Outputs
output "bastion_id" {
  description = "Azure Bastion ID"
  value       = module.bastion.bastion_id
}

output "bastion_name" {
  description = "Azure Bastion name"
  value       = module.bastion.bastion_name
}

output "bastion_public_ip_id" {
  description = "Bastion public IP ID"
  value       = module.bastion.bastion_public_ip_id
}

output "bastion_public_ip_address" {
  description = "Bastion public IP address (DNS name)"
  value       = module.bastion.bastion_public_ip_address
}

output "bastion_sku" {
  description = "Bastion SKU"
  value       = module.bastion.bastion_sku
}

# Storage Outputs
output "diagnostics_storage_account_id" {
  description = "Diagnostics storage account ID"
  value       = module.storage.diagnostics_storage_account_id
}

output "diagnostics_storage_account_name" {
  description = "Diagnostics storage account name"
  value       = module.storage.diagnostics_storage_account_name
}

output "diagnostics_storage_account_primary_blob_endpoint" {
  description = "Diagnostics storage blob endpoint URL"
  value       = module.storage.diagnostics_storage_account_primary_blob_endpoint
}

output "diagnostics_storage_account_https_only" {
  description = "Diagnostics storage HTTPS-only enforcement status"
  value       = module.storage.diagnostics_storage_account_https_only
}

output "logs_storage_account_id" {
  description = "Application logs storage account ID"
  value       = module.storage.logs_storage_account_id
}

output "logs_storage_account_name" {
  description = "Application logs storage account name"
  value       = module.storage.logs_storage_account_name
}

output "logs_storage_account_primary_blob_endpoint" {
  description = "Application logs storage blob endpoint URL"
  value       = module.storage.logs_storage_account_primary_blob_endpoint
}

output "logs_storage_account_https_only" {
  description = "Application logs storage HTTPS-only enforcement status"
  value       = module.storage.logs_storage_account_https_only
}

# Tags & Metadata
output "all_tags" {
  description = "All tags applied to resources"
  value       = local.common_tags
}

output "environment" {
  description = "Deployment environment"
  value       = var.environment
}

output "project_name" {
  description = "Project name"
  value       = var.project_name
}

output "azure_region" {
  description = "Azure region"
  value       = var.azure_region
}
