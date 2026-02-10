# Storage Module - Main Configuration
# This module creates:
# - Diagnostics storage account (VM extension logs)
# - Application logs storage account
# - Storage containers for log organization

terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5"
    }
  }
}

# Generate random suffix for globally unique storage account names
resource "random_id" "storage" {
  byte_length = 3
}

# Diagnostics Storage Account (for VM extension logs)
resource "azurerm_storage_account" "diagnostics" {
  name                     = "${replace(var.storage_account_base_name, "-", "")}diag${random_id.storage.hex}"
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = var.account_tier
  account_replication_type = var.account_replication_type

  # Security: HTTPS-only access
  https_traffic_only_enabled = var.storage_account_https_only
  min_tls_version            = var.storage_account_min_tls_version

  # Enable versioning for state backup
  blob_properties {
    versioning_enabled            = true
    change_feed_enabled           = true
    change_feed_retention_in_days = 7
  }

  tags = merge(
    var.tags,
    {
      ResourceType = "StorageAccount"
      Purpose      = "diagnostics"
    }
  )
}

# Storage containers for diagnostics
resource "azurerm_storage_container" "diagnostics" {
  for_each = toset([
    "wadlogs",    # Windows Azure Diagnostic logs
    "wadmetrics", # VM performance metrics
    "vmlogs"      # Custom VM diagnostic logs
  ])

  name                  = each.value
  storage_account_name  = azurerm_storage_account.diagnostics.name
  container_access_type = "private"
}

# Application Logs Storage Account
resource "azurerm_storage_account" "logs" {
  name                     = "${replace(var.storage_account_base_name, "-", "")}logs${random_id.storage.hex}"
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = var.account_tier
  account_replication_type = var.account_replication_type

  # Security: HTTPS-only access
  https_traffic_only_enabled = var.storage_account_https_only
  min_tls_version            = var.storage_account_min_tls_version

  # Enable versioning
  blob_properties {
    versioning_enabled            = true
    change_feed_enabled           = true
    change_feed_retention_in_days = 7
  }

  tags = merge(
    var.tags,
    {
      ResourceType = "StorageAccount"
      Purpose      = "application-logs"
    }
  )
}

# Storage containers for application logs
resource "azurerm_storage_container" "logs" {
  for_each = toset([
    "application-logs", # Application output, errors, traces
    "audit-logs"        # Security events, configuration changes
  ])

  name                  = each.value
  storage_account_name  = azurerm_storage_account.logs.name
  container_access_type = "private"
}

# Note: Encryption at rest is enabled by default for all storage accounts in Azure
# TLS encryption in transit is enforced by https_traffic_only_enabled = true
