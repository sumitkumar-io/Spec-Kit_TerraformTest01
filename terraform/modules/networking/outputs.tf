# Networking Module - Outputs

output "vnet_id" {
  description = "Virtual Network ID"
  value       = azurerm_virtual_network.main.id
}

output "vnet_name" {
  description = "Virtual Network name"
  value       = azurerm_virtual_network.main.name
}

output "vnet_address_space" {
  description = "Virtual Network address space"
  value       = azurerm_virtual_network.main.address_space
}

output "primary_subnet_id" {
  description = "Primary subnet ID"
  value       = azurerm_subnet.primary.id
}

output "primary_subnet_name" {
  description = "Primary subnet name"
  value       = azurerm_subnet.primary.name
}

output "primary_subnet_cidr" {
  description = "Primary subnet CIDR block"
  value       = azurerm_subnet.primary.address_prefixes[0]
}

output "bastion_subnet_id" {
  description = "Bastion subnet ID"
  value       = azurerm_subnet.bastion.id
}

output "bastion_subnet_name" {
  description = "Bastion subnet name"
  value       = azurerm_subnet.bastion.name
}

output "bastion_subnet_cidr" {
  description = "Bastion subnet CIDR block"
  value       = azurerm_subnet.bastion.address_prefixes[0]
}

output "primary_nsg_id" {
  description = "Primary Network Security Group ID"
  value       = azurerm_network_security_group.primary.id
}

output "primary_nsg_name" {
  description = "Primary Network Security Group name"
  value       = azurerm_network_security_group.primary.name
}

output "bastion_nsg_id" {
  description = "Bastion Network Security Group ID"
  value       = azurerm_network_security_group.bastion.id
}

output "bastion_nsg_name" {
  description = "Bastion Network Security Group name"
  value       = azurerm_network_security_group.bastion.name
}

output "nat_gateway_id" {
  description = "NAT Gateway ID"
  value       = azurerm_nat_gateway.main.id
}

output "nat_gateway_name" {
  description = "NAT Gateway name"
  value       = azurerm_nat_gateway.main.name
}

output "nat_gateway_public_ip_id" {
  description = "NAT Gateway public IP ID"
  value       = azurerm_public_ip.nat_gateway.id
}

output "nat_gateway_public_ip" {
  description = "NAT Gateway public IP address"
  value       = azurerm_public_ip.nat_gateway.ip_address
}
