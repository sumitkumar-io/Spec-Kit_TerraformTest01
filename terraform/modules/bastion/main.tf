# Bastion Module - Main Configuration
# This module creates:
# - Public IP address
# - Azure Bastion host for secure remote access
# - Note: Bastion subnet is created in networking module

terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80"
    }
  }
}

# Public IP for Bastion host
resource "azurerm_public_ip" "bastion" {
  name                = var.bastion_public_ip
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = merge(
    var.tags,
    {
      ResourceType = "PublicIP"
      Purpose      = "bastion-host"
    }
  )
}

# Azure Bastion Host
# IMPORTANT: Bastion must be in a subnet named "AzureBastionSubnet"
# This is created in the networking module
resource "azurerm_bastion_host" "main" {
  name                = var.bastion_name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = var.bastion_sku
  ip_connect_enabled  = false

  # IP Configuration
  ip_configuration {
    name                 = "configuration"
    subnet_id            = var.bastion_subnet_id
    public_ip_address_id = azurerm_public_ip.bastion.id
  }

  # Note: Bastion supports several advanced features that can be enabled:
  # - shareable_link_enabled: Allow generating shareable links for Bastion connections
  # - tunneling_enabled: Enable browser-based tunneling (Standard SKU only)
  # - session_recording_enabled: Record Bastion sessions for audit

  tags = merge(
    var.tags,
    {
      ResourceType = "Bastion"
      Purpose      = "secure-remote-access"
    }
  )

  # Bastion creation takes 5-10 minutes
  timeouts {
    create = "20m"
    delete = "20m"
  }
}

# Note on Bastion Features:
# The Bastion host created above enables browser-based access to Azure VMs without exposing SSH/RDP ports to the Internet.
# Users can connect via Azure Portal, Azure CLI, or REST API.
#
# For advanced features (Standard SKU):
# - Native client access (Azure CLI, PowerShell)
# - IP-based filtering
# - Session recording
#
# Bastion automatically manages connectivity to the target VM through the Bastion NSG rules configured in networking module.
