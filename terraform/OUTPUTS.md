# Terraform Outputs Documentation

This document describes all output values produced by the Terraform configuration.

## Root Module Outputs

### Network Outputs

#### `resource_group_id`
- **Description**: Azure Resource Group ID
- **Type**: `string`
- **Usage**: Reference to resource group for role assignments, policies
- **Example**: `/subscriptions/12345678-1234-1234-1234-123456789012/resourceGroups/rg-terraform-dev`

#### `resource_group_name`
- **Description**: Azure Resource Group name
- **Type**: `string`
- **Usage**: Azure CLI commands, Azure Portal
- **Example**: `rg-terraform-dev`

#### `vnet_id`
- **Description**: Virtual Network ID
- **Type**: `string`
- **Usage**: Cross-resource references, peering, policies
- **Example**: `/subscriptions/.../resourceGroups/rg-terraform-dev/providers/Microsoft.Network/virtualNetworks/vnet-terraform-dev`

#### `vnet_name`
- **Description**: Virtual Network name
- **Type**: `string`
- **Example**: `vnet-terraform-dev`

#### `vnet_address_space`
- **Description**: Virtual Network address space (CIDR blocks)
- **Type**: `list(string)`
- **Example**: `["10.0.0.0/16"]`

#### `primary_subnet_id`
- **Description**: Primary subnet ID (compute resources)
- **Type**: `string`
- **Usage**: Attach NICs to primary subnet
- **Example**: `/subscriptions/.../resourceGroups/rg-terraform-dev/providers/Microsoft.Network/virtualNetworks/vnet-terraform-dev/subnets/subnet-primary-terraform-dev`

#### `primary_subnet_cidr`
- **Description**: Primary subnet CIDR block
- **Type**: `string`
- **Example**: `10.0.1.0/24`

#### `bastion_subnet_id`
- **Description**: Bastion subnet ID
- **Type**: `string`
- **Usage**: Azure Bastion configuration
- **Example**: `/subscriptions/.../resourceGroups/rg-terraform-dev/providers/Microsoft.Network/virtualNetworks/vnet-terraform-dev/subnets/AzureBastionSubnet`

#### `bastion_subnet_cidr`
- **Description**: Bastion subnet CIDR block
- **Type**: `string`
- **Example**: `10.0.2.0/26`

#### `primary_nsg_id`
- **Description**: Primary Network Security Group ID
- **Type**: `string`
- **Usage**: Update NSG rules, associate with subnets
- **Example**: `/subscriptions/.../resourceGroups/rg-terraform-dev/providers/Microsoft.Network/networkSecurityGroups/nsg-terraform-dev-compute`

#### `bastion_nsg_id`
- **Description**: Bastion Network Security Group ID
- **Type**: `string`
- **Usage**: Update Bastion NSG rules
- **Example**: `/subscriptions/.../resourceGroups/rg-terraform-dev/providers/Microsoft.Network/networkSecurityGroups/nsg-terraform-dev-bastion`

#### `nat_gateway_id`
- **Description**: NAT Gateway resource ID
- **Type**: `string`
- **Usage**: Monitor outbound connections, troubleshooting
- **Example**: `/subscriptions/.../resourceGroups/rg-terraform-dev/providers/Microsoft.Network/natGateways/nat-gateway-terraform-dev`

#### `nat_gateway_public_ip`
- **Description**: Public IP address of NAT Gateway
- **Type**: `string`
- **Usage**: Firewall rules, monitoring outbound traffic
- **Example**: `203.0.113.42`

### Compute Outputs

#### `vm_id`
- **Description**: Virtual Machine resource ID
- **Type**: `string`
- **Usage**: Azure Policy assignments, monitoring, role assignments
- **Example**: `/subscriptions/.../resourceGroups/rg-terraform-dev/providers/Microsoft.Compute/virtualMachines/vm-terraform-dev-01`

#### `vm_name`
- **Description**: Virtual Machine name
- **Type**: `string`
- **Usage**: Azure CLI commands, SSH/RDP access
- **Example**: `vm-terraform-dev-01`

#### `vm_size`
- **Description**: Virtual Machine SKU
- **Type**: `string`
- **Usage**: Capacity planning, cost analysis
- **Example**: `Standard_B2s`

#### `vm_private_ip`
- **Description**: VM private IP address (primary NIC)
- **Type**: `string`
- **Usage**: Internal routing, Bastion access
- **Example**: `10.0.1.4`

#### `vm_private_ip_all`
- **Description**: All private IP addresses assigned to VM
- **Type**: `list(string)`
- **Usage**: Multiple NICs configuration
- **Example**: `["10.0.1.4"]`

#### `network_interface_id`
- **Description**: Primary Network Interface ID
- **Type**: `string`
- **Usage**: Network configuration, NSG association
- **Example**: `/subscriptions/.../resourceGroups/rg-terraform-dev/providers/Microsoft.Network/networkInterfaces/nic-terraform-dev-01`

#### `network_interface_private_ip`
- **Description**: Primary NIC private IP
- **Type**: `string`
- **Example**: `10.0.1.4`

#### `os_disk_id`
- **Description**: VM OS disk ID
- **Type**: `string`
- **Usage**: Snapshots, disk management
- **Example**: `/subscriptions/.../resourceGroups/rg-terraform-dev/providers/Microsoft.Compute/disks/disk-os-terraform-dev`

#### `os_disk_size_gb`
- **Description**: OS disk size in GB
- **Type**: `number`
- **Example**: `30`

#### `data_disk_ids`
- **Description**: List of data disk IDs
- **Type**: `list(string)`
- **Usage**: Disk snapshots, capacity planning
- **Example**: 
  ```
  [
    "/subscriptions/.../resourceGroups/rg-terraform-dev/providers/Microsoft.Compute/disks/disk-data-terraform-dev-01",
    "/subscriptions/.../resourceGroups/rg-terraform-dev/providers/Microsoft.Compute/disks/disk-data-terraform-dev-02"
  ]
  ```

#### `data_disk_sizes_gb`
- **Description**: List of data disk sizes in GB
- **Type**: `list(number)`
- **Example**: `[100, 100]`

#### `managed_identity_id`
- **Description**: Managed Identity (User-Assigned) ID
- **Type**: `string`
- **Usage**: RBAC role assignments, service authentication
- **Example**: `/subscriptions/.../resourceGroups/rg-terraform-dev/providers/Microsoft.ManagedIdentity/userAssignedIdentities/mi-terraform-dev`

#### `managed_identity_principal_id`
- **Description**: Managed Identity principal ID (for RBAC)
- **Type**: `string`
- **Usage**: Azure role assignments
- **Example**: `a1b2c3d4-e5f6-7890-abcd-ef1234567890`

### Bastion Outputs

#### `bastion_id`
- **Description**: Azure Bastion resource ID
- **Type**: `string`
- **Usage**: Monitoring, resource management
- **Example**: `/subscriptions/.../resourceGroups/rg-terraform-dev/providers/Microsoft.Network/bastionHosts/bastion-terraform-dev`

#### `bastion_name`
- **Description**: Azure Bastion host name
- **Type**: `string`
- **Usage**: Connection configuration
- **Example**: `bastion-terraform-dev`

#### `bastion_public_ip_id`
- **Description**: Bastion public IP address ID
- **Type**: `string`
- **Usage**: DNS configuration, monitoring
- **Example**: `/subscriptions/.../resourceGroups/rg-terraform-dev/providers/Microsoft.Network/publicIPAddresses/pip-bastion-terraform-dev`

#### `bastion_public_ip_address`
- **Description**: Bastion public IP address (DNS name)
- **Type**: `string`
- **Usage**: Azure Portal, browser access
- **Example**: `bastion-terraform-dev.eastus.bastion.azure.com`

#### `bastion_sku`
- **Description**: Bastion SKU
- **Type**: `string`
- **Example**: `Standard`

### Storage Outputs

#### `diagnostics_storage_account_id`
- **Description**: Diagnostics storage account ID
- **Type**: `string`
- **Usage**: Blob storage configuration, policies
- **Example**: `/subscriptions/.../resourceGroups/rg-terraform-dev/providers/Microsoft.Storage/storageAccounts/saterraformdevdiag`

#### `diagnostics_storage_account_name`
- **Description**: Diagnostics storage account name
- **Type**: `string`
- **Usage**: Azure CLI commands, blob access
- **Example**: `saterraformdevdiag`

#### `diagnostics_storage_account_primary_blob_endpoint`
- **Description**: Diagnostics storage blob endpoint URL
- **Type**: `string`
- **Usage**: VM diagnostics configuration
- **Example**: `https://saterraformdevdiag.blob.core.windows.net/`

#### `diagnostics_storage_account_primary_connection_string`
- **Description**: Diagnostics storage connection string
- **Type**: `string` (sensitive)
- **Usage**: Application configuration, monitoring agents
- **Note**: May contain credentials - handle securely
- **Example**: `DefaultEndpointsProtocol=https;AccountName=...`

#### `diagnostics_storage_account_https_only`
- **Description**: HTTPS-only enforcement status
- **Type**: `bool`
- **Example**: `true`

#### `logs_storage_account_id`
- **Description**: Application logs storage account ID
- **Type**: `string`
- **Usage**: Blob storage configuration, policies
- **Example**: `/subscriptions/.../resourceGroups/rg-terraform-dev/providers/Microsoft.Storage/storageAccounts/saterraformdevlogs`

#### `logs_storage_account_name`
- **Description**: Application logs storage account name
- **Type**: `string`
- **Usage**: Azure CLI commands, blob access
- **Example**: `saterraformdevlogs`

#### `logs_storage_account_primary_blob_endpoint`
- **Description**: Application logs storage blob endpoint URL
- **Type**: `string`
- **Usage**: Application logging configuration
- **Example**: `https://saterraformdevlogs.blob.core.windows.net/`

#### `logs_storage_account_primary_connection_string`
- **Description**: Application logs storage connection string
- **Type**: `string` (sensitive)
- **Usage**: Application configuration, logging SDKs
- **Note**: May contain credentials - handle securely

#### `logs_storage_account_https_only`
- **Description**: HTTPS-only enforcement status
- **Type**: `bool`
- **Example**: `true`

### Tags & Metadata

#### `all_tags`
- **Description**: All tags applied to resources
- **Type**: `map(string)`
- **Usage**: Audit, cost tracking, compliance
- **Example**:
  ```hcl
  {
    Environment = "dev"
    Project     = "terraform"
    CostCenter  = "engineering"
    ManagedBy   = "terraform"
    CreatedDate = "2026-02-05T12:34:56Z"
  }
  ```

#### `environment`
- **Description**: Deployment environment
- **Type**: `string`
- **Example**: `dev`

#### `project_name`
- **Description**: Project name
- **Type**: `string`
- **Example**: `terraform`

## Accessing Outputs

### In Terraform

```hcl
# Reference output value
resource "local_file" "outputs" {
  content  = "VM ID: ${module.root.vm_id}"
  filename = "outputs.txt"
}

# In another module
vm_id = module.root.vm_id
```

### In Terraform CLI

```bash
# Display all outputs
terraform output

# Display specific output
terraform output vm_id

# Display JSON format
terraform output -json | jq .

# Save to file
terraform output -json > outputs.json
```

### In Azure CLI

```bash
# Query VM using Terraform output
VM_ID=$(terraform output -raw vm_id)
az vm show --ids "$VM_ID"

# Get Bastion connection details
BASTION_IP=$(terraform output -raw bastion_public_ip_address)
echo "Connect to Bastion: $BASTION_IP"
```

## Output Usage Examples

### Deploy to Bastion

```bash
# Get outputs
export VM_PRIVATE_IP=$(terraform output -raw vm_private_ip)
export VM_NAME=$(terraform output -raw vm_name)
export RESOURCE_GROUP=$(terraform output -raw resource_group_name)

# Connect via Bastion
az network bastion ssh \
  --name $(terraform output -raw bastion_name) \
  --resource-group "$RESOURCE_GROUP" \
  --target-resource-id $(terraform output -raw vm_id) \
  --auth-type password
```

### Configure Monitoring

```bash
# Get storage account for diagnostics
export DIAG_ACCOUNT=$(terraform output -raw diagnostics_storage_account_name)
export DIAG_KEY=$(az storage account keys list \
  --account-name "$DIAG_ACCOUNT" \
  --query '[0].value' -o tsv)

# Enable VM diagnostics
az vm diagnostics set \
  --resource-group $(terraform output -raw resource_group_name) \
  --vm-name $(terraform output -raw vm_name) \
  --storage-account "$DIAG_ACCOUNT"
```

### Cost Analysis

```bash
# Export for cost tracking
terraform output -json | jq -r '.all_tags.value | to_entries[] | "\(.key)=\(.value)"' | sort

# Query costs by project
az costmanagement query \
  --scope "/subscriptions/$(az account show -q id)/resourceGroups/$(terraform output -raw resource_group_name)" \
  --timeframe MonthToDate \
  --granularity Monthly
```

---

**Last Updated**: 2026-02-05  
**Version**: 1.0.0
