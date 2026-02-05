# Storage Module - Outputs

output "diagnostics_storage_account_id" {
  description = "Diagnostics storage account ID"
  value       = azurerm_storage_account.diagnostics.id
}

output "diagnostics_storage_account_name" {
  description = "Diagnostics storage account name"
  value       = azurerm_storage_account.diagnostics.name
}

output "diagnostics_storage_account_primary_blob_endpoint" {
  description = "Diagnostics storage account primary blob endpoint"
  value       = azurerm_storage_account.diagnostics.primary_blob_endpoint
}

output "diagnostics_storage_account_primary_connection_string" {
  description = "Diagnostics storage account primary connection string (sensitive)"
  value       = azurerm_storage_account.diagnostics.primary_connection_string
  sensitive   = true
}

output "diagnostics_storage_account_https_only" {
  description = "Diagnostics storage account HTTPS-only enforcement"
  value       = azurerm_storage_account.diagnostics.https_traffic_only_enabled
}

output "logs_storage_account_id" {
  description = "Application logs storage account ID"
  value       = azurerm_storage_account.logs.id
}

output "logs_storage_account_name" {
  description = "Application logs storage account name"
  value       = azurerm_storage_account.logs.name
}

output "logs_storage_account_primary_blob_endpoint" {
  description = "Application logs storage account primary blob endpoint"
  value       = azurerm_storage_account.logs.primary_blob_endpoint
}

output "logs_storage_account_primary_connection_string" {
  description = "Application logs storage account primary connection string (sensitive)"
  value       = azurerm_storage_account.logs.primary_connection_string
  sensitive   = true
}

output "logs_storage_account_https_only" {
  description = "Application logs storage account HTTPS-only enforcement"
  value       = azurerm_storage_account.logs.https_traffic_only_enabled
}

output "diagnostics_containers" {
  description = "Diagnostics storage containers"
  value       = keys(azurerm_storage_container.diagnostics)
}

output "logs_containers" {
  description = "Application logs storage containers"
  value       = keys(azurerm_storage_container.logs)
}
