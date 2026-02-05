# Compute Module - Outputs

output "vm_id" {
  description = "Virtual Machine ID"
  value       = azurerm_linux_virtual_machine.main.id
}

output "vm_name" {
  description = "Virtual Machine name"
  value       = azurerm_linux_virtual_machine.main.name
}

output "vm_size" {
  description = "Virtual Machine size"
  value       = azurerm_linux_virtual_machine.main.size
}

output "vm_private_ip" {
  description = "VM primary private IP address"
  value       = azurerm_network_interface.vm.private_ip_address
}

output "vm_private_ip_all" {
  description = "All VM private IP addresses"
  value       = azurerm_network_interface.vm.private_ip_addresses
}

output "network_interface_id" {
  description = "Primary Network Interface ID"
  value       = azurerm_network_interface.vm.id
}

output "network_interface_private_ip" {
  description = "Primary NIC private IP"
  value       = azurerm_network_interface.vm.private_ip_address
}

output "os_disk_id" {
  description = "OS disk ID"
  value       = azurerm_managed_disk.os.id
}

output "os_disk_size_gb" {
  description = "OS disk size in GB"
  value       = azurerm_managed_disk.os.disk_size_gb
}

output "data_disk_ids" {
  description = "List of data disk IDs"
  value       = [for disk in azurerm_managed_disk.data : disk.id]
}

output "data_disk_sizes_gb" {
  description = "List of data disk sizes in GB"
  value       = [for disk in azurerm_managed_disk.data : disk.disk_size_gb]
}

output "managed_identity_id" {
  description = "Managed Identity ID"
  value       = azurerm_user_assigned_identity.vm.id
}

output "managed_identity_principal_id" {
  description = "Managed Identity principal ID (for RBAC)"
  value       = azurerm_user_assigned_identity.vm.principal_id
}

output "managed_identity_client_id" {
  description = "Managed Identity client ID"
  value       = azurerm_user_assigned_identity.vm.client_id
}
