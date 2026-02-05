# Bastion Module - Outputs

output "bastion_id" {
  description = "Azure Bastion host ID"
  value       = azurerm_bastion_host.main.id
}

output "bastion_name" {
  description = "Azure Bastion host name"
  value       = azurerm_bastion_host.main.name
}

output "bastion_sku" {
  description = "Azure Bastion SKU"
  value       = azurerm_bastion_host.main.sku
}

output "bastion_public_ip_id" {
  description = "Bastion public IP address ID"
  value       = azurerm_public_ip.bastion.id
}

output "bastion_public_ip_address" {
  description = "Bastion public IP address (FQDN for Azure Bastion)"
  value       = azurerm_public_ip.bastion.fqdn != "" ? azurerm_public_ip.bastion.fqdn : azurerm_public_ip.bastion.ip_address
}

output "bastion_dns_name" {
  description = "Bastion DNS name"
  value       = azurerm_public_ip.bastion.fqdn
}
