#!/bin/bash

# Azure Storage Backend Initialization Script
# Creates Azure Storage Account and container for Terraform state
# Usage: ./scripts/init-state-backend.sh

set -e

echo "=== Azure Storage Backend Initialization ==="
echo ""

# Check if Azure CLI is installed
if ! command -v az &> /dev/null; then
    echo "❌ Azure CLI is not installed"
    echo "📖 Please install Azure CLI: https://docs.microsoft.com/en-us/cli/azure/install-azure-cli"
    exit 1
fi

# Configuration
RESOURCE_GROUP=${1:-rg-terraform-state}
STORAGE_ACCOUNT=${2:-saterraformstate$(date +%s | tail -c 6)}
CONTAINER_NAME=${3:-tfstate}

echo "Creating Azure Storage backend for Terraform state..."
echo "Resource Group: $RESOURCE_GROUP"
echo "Storage Account: $STORAGE_ACCOUNT"
echo "Container: $CONTAINER_NAME"
echo ""

# Get current Azure subscription and location
SUBSCRIPTION_ID=$(az account show --query id -o tsv)
LOCATION="eastus"

echo "📍 Subscription ID: $SUBSCRIPTION_ID"
echo "📍 Location: $LOCATION"
echo ""

# Create resource group
echo "1️⃣  Creating resource group..."
az group create --name "$RESOURCE_GROUP" --location "$LOCATION" -o none

# Create storage account
echo "2️⃣  Creating storage account..."
az storage account create \
  --name "$STORAGE_ACCOUNT" \
  --resource-group "$RESOURCE_GROUP" \
  --location "$LOCATION" \
  --sku "Standard_LRS" \
  --kind "StorageV2" \
  --https-only true \
  --min-tls-version "TLS1_2" \
  -o none

# Enable versioning on storage account
echo "3️⃣  Enabling blob versioning..."
az storage account blob-service-properties update \
  --account-name "$STORAGE_ACCOUNT" \
  --resource-group "$RESOURCE_GROUP" \
  --enable-change-feed true \
  --enable-versioning true \
  -o none

# Create container
echo "4️⃣  Creating blob container..."
az storage container create \
  --name "$CONTAINER_NAME" \
  --account-name "$STORAGE_ACCOUNT" \
  --auth-mode login \
  -o none

echo ""
echo "✅ Backend initialization complete!"
echo ""
echo "📋 Backend Configuration (add to backend.hcl):"
echo "resource_group_name  = \"$RESOURCE_GROUP\""
echo "storage_account_name = \"$STORAGE_ACCOUNT\""
echo "container_name       = \"$CONTAINER_NAME\""
echo "key                  = \"terraform.tfstate\""
echo ""
echo "To use this backend in your terraform configuration:"
echo "terraform init -backend-config=backend.hcl"
echo ""
