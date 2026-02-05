# Module Configuration Contract

**Phase**: Phase 1 Design (Module Interface Specification)  
**Date**: 2026-02-05  
**Purpose**: Define input/output contracts for Terraform modules

---

## Root Module Contract

### Inputs (variables.tf)

| Variable | Type | Required | Default | Description |
|----------|------|----------|---------|-------------|
| `location` | string | Yes | - | Azure region (e.g., "eastus", "westus2") |
| `environment` | string | Yes | - | Deployment tier (dev/staging/prod) |
| `project_name` | string | Yes | - | Project identifier (e.g., "terraform-azure-iac") |
| `cost_center` | string | Yes | - | Billing department code for cost allocation |
| `resource_group_name` | string | No | "${project_name}-${environment}" | Name of Azure resource group |
| `vnet_address_space` | list(string) | No | ["10.0.0.0/16"] | VNet CIDR block |
| `primary_subnet_cidr` | string | No | "10.0.1.0/24" | Primary compute subnet CIDR |
| `bastion_subnet_cidr` | string | No | "10.0.2.0/26" | Bastion subnet CIDR |
| `vm_size` | string | No | "Standard_B2s" | Azure VM size (e.g., Standard_D2s_v3) |
| `vm_admin_username` | string | No | "azureuser" | VM admin username |
| `vm_os_disk_size` | number | No | 30 | OS disk size in GB |
| `vm_data_disk_size` | number | No | 100 | Data disk size in GB each |
| `os_publisher` | string | No | "Canonical" | OS image publisher |
| `os_offer` | string | No | "0001-com-ubuntu-server-focal" | OS image offer |
| `os_sku` | string | No | "20_04-lts-gen2" | OS image SKU |
| `bastion_sku` | string | No | "Standard" | Bastion SKU (Standard/Basic) |
| `storage_account_tier` | string | No | "Standard" | Storage tier (Standard/Premium) |
| `storage_replication` | string | No | "LRS" | Replication type (LRS/GRS/RAGRS) |
| `tags` | map(string) | No | {} | Additional custom tags |

### Outputs (outputs.tf)

| Output | Type | Description |
|--------|------|-------------|
| `resource_group_id` | string | ID of resource group |
| `resource_group_name` | string | Name of resource group |
| `vnet_id` | string | ID of virtual network |
| `vnet_address_space` | list(string) | VNet address space |
| `primary_subnet_id` | string | ID of primary compute subnet |
| `bastion_subnet_id` | string | ID of bastion subnet |
| `primary_nsg_id` | string | ID of primary NSG |
| `bastion_nsg_id` | string | ID of bastion NSG |
| `vm_id` | string | ID of virtual machine |
| `vm_name` | string | Name of virtual machine |
| `vm_private_ip` | string | Private IP of VM |
| `vm_public_ip` | string | Public IP of VM (if applicable) |
| `vm_identity_principal_id` | string | Principal ID of VM managed identity |
| `nic_id` | string | ID of network interface |
| `os_disk_id` | string | ID of OS disk |
| `data_disk_ids` | list(string) | IDs of data disks |
| `bastion_host_id` | string | ID of bastion host |
| `bastion_public_ip` | string | Public IP of bastion host |
| `diagnostics_storage_account_id` | string | ID of diagnostics storage account |
| `diagnostics_storage_account_name` | string | Name of diagnostics storage account |
| `diagnostics_storage_endpoint` | string | Primary blob endpoint of diagnostics account |
| `logs_storage_account_id` | string | ID of logs storage account |
| `logs_storage_account_name` | string | Name of logs storage account |
| `logs_storage_endpoint` | string | Primary blob endpoint of logs account |
| `nat_gateway_id` | string | ID of NAT Gateway |
| `nat_gateway_public_ip` | string | Public IP of NAT Gateway |

---

## Networking Module Contract

### Inputs

| Variable | Type | Required | Default | Description |
|----------|------|----------|---------|-------------|
| `resource_group_name` | string | Yes | - | Name of resource group |
| `location` | string | Yes | - | Azure region |
| `vnet_name` | string | Yes | - | Name of virtual network |
| `vnet_address_space` | list(string) | Yes | - | VNet CIDR block (e.g., ["10.0.0.0/16"]) |
| `primary_subnet_name` | string | No | "subnet-primary-compute" | Primary subnet name |
| `primary_subnet_cidr` | string | Yes | - | Primary subnet CIDR (e.g., "10.0.1.0/24") |
| `bastion_subnet_name` | string | No | "AzureBastionSubnet" | **MUST be "AzureBastionSubnet"** |
| `bastion_subnet_cidr` | string | Yes | - | Bastion subnet CIDR (e.g., "10.0.2.0/26") |
| `primary_nsg_name` | string | No | "nsg-primary-compute" | Primary NSG name |
| `bastion_nsg_name` | string | No | "nsg-bastion" | Bastion NSG name |
| `nat_gateway_name` | string | No | "nat-gateway" | NAT Gateway name |
| `nat_gateway_public_ip_name` | string | No | "pip-nat-gateway" | Public IP for NAT Gateway |
| `environment` | string | Yes | - | Environment tag value (dev/staging/prod) |
| `tags` | map(string) | No | {} | Additional tags |

### Outputs

| Output | Type | Description |
|--------|------|-------------|
| `vnet_id` | string | ID of virtual network |
| `vnet_name` | string | Name of virtual network |
| `vnet_address_space` | list(string) | VNet address space |
| `primary_subnet_id` | string | ID of primary subnet |
| `primary_subnet_name` | string | Name of primary subnet |
| `primary_subnet_cidr` | string | CIDR of primary subnet |
| `bastion_subnet_id` | string | ID of bastion subnet |
| `bastion_subnet_name` | string | Name of bastion subnet |
| `bastion_subnet_cidr` | string | CIDR of bastion subnet |
| `primary_nsg_id` | string | ID of primary NSG |
| `bastion_nsg_id` | string | ID of bastion NSG |
| `nat_gateway_id` | string | ID of NAT Gateway |
| `nat_gateway_public_ip_address` | string | Public IP address of NAT Gateway |

---

## Compute Module Contract

### Inputs

| Variable | Type | Required | Default | Description |
|----------|------|----------|---------|-------------|
| `resource_group_name` | string | Yes | - | Name of resource group |
| `location` | string | Yes | - | Azure region |
| `vm_name` | string | Yes | - | Virtual machine name |
| `vm_size` | string | No | "Standard_B2s" | VM size (e.g., Standard_D2s_v3) |
| `subnet_id` | string | Yes | - | ID of subnet to attach VM NIC |
| `nsg_id` | string | Yes | - | ID of NSG to apply to NIC |
| `vm_admin_username` | string | No | "azureuser" | Admin username |
| `vm_admin_password` | string | Yes | - | Admin password (use Azure KeyVault) |
| `os_publisher` | string | No | "Canonical" | OS image publisher |
| `os_offer` | string | No | "0001-com-ubuntu-server-focal" | OS image offer |
| `os_sku` | string | No | "20_04-lts-gen2" | OS image SKU |
| `os_version` | string | No | "latest" | OS image version |
| `os_disk_size` | number | No | 30 | OS disk size in GB |
| `os_disk_type` | string | No | "Standard_LRS" | OS disk type (Premium_LRS/Standard_LRS/StandardSSD_LRS) |
| `data_disk_size` | number | No | 100 | Data disk size in GB each |
| `data_disk_type` | string | No | "Standard_LRS" | Data disk type |
| `data_disk_count` | number | No | 2 | Number of data disks |
| `environment` | string | Yes | - | Environment tag |
| `tags` | map(string) | No | {} | Additional tags |

### Outputs

| Output | Type | Description |
|--------|------|-------------|
| `vm_id` | string | ID of virtual machine |
| `vm_name` | string | Name of virtual machine |
| `vm_size` | string | Size of VM |
| `vm_private_ip` | string | Private IP address of VM |
| `vm_public_ip` | string | Public IP address (if assigned) |
| `nic_id` | string | ID of network interface |
| `nic_private_ip` | string | Private IP of NIC |
| `os_disk_id` | string | ID of OS disk |
| `data_disk_ids` | list(string) | IDs of data disks |
| `managed_identity_id` | string | ID of managed identity |
| `managed_identity_principal_id` | string | Principal ID for RBAC assignments |

---

## Bastion Module Contract

### Inputs

| Variable | Type | Required | Default | Description |
|----------|------|----------|---------|-------------|
| `resource_group_name` | string | Yes | - | Name of resource group |
| `location` | string | Yes | - | Azure region |
| `bastion_name` | string | Yes | - | Bastion host name |
| `bastion_sku` | string | No | "Standard" | Bastion SKU (Standard/Basic) |
| `bastion_subnet_id` | string | Yes | - | ID of AzureBastionSubnet |
| `bastion_public_ip_name` | string | No | "pip-bastion" | Bastion public IP name |
| `environment` | string | Yes | - | Environment tag |
| `tags` | map(string) | No | {} | Additional tags |

### Outputs

| Output | Type | Description |
|--------|------|-------------|
| `bastion_host_id` | string | ID of bastion host |
| `bastion_host_name` | string | Name of bastion host |
| `bastion_sku` | string | SKU of bastion host |
| `bastion_public_ip_id` | string | ID of bastion public IP |
| `bastion_public_ip_address` | string | Public IP address of bastion |

---

## Storage Module Contract

### Inputs

| Variable | Type | Required | Default | Description |
|----------|------|----------|---------|-------------|
| `resource_group_name` | string | Yes | - | Name of resource group |
| `location` | string | Yes | - | Azure region |
| `storage_account_base_name` | string | Yes | - | Base name for storage accounts (suffix added) |
| `account_tier` | string | No | "Standard" | Storage tier (Standard/Premium) |
| `account_replication_type` | string | No | "LRS" | Replication type (LRS/GRS/RAGRS/GZRS) |
| `environment` | string | Yes | - | Environment tag |
| `tags` | map(string) | No | {} | Additional tags |

### Outputs

| Output | Type | Description |
|--------|------|-------------|
| `diagnostics_storage_account_id` | string | ID of diagnostics storage account |
| `diagnostics_storage_account_name` | string | Name of diagnostics storage account |
| `diagnostics_primary_blob_endpoint` | string | Diagnostics account blob endpoint |
| `diagnostics_connection_string` | string | Diagnostics account connection string |
| `logs_storage_account_id` | string | ID of logs storage account |
| `logs_storage_account_name` | string | Name of logs storage account |
| `logs_primary_blob_endpoint` | string | Logs account blob endpoint |
| `logs_connection_string` | string | Logs account connection string |

---

## Module Dependencies

```
Root Module
  ├─ Networking Module
  │    ├─ Required inputs: location, VNet CIDR, subnet CIDRs
  │    ├─ Outputs exported: VNet ID, subnet IDs, NSG IDs
  │    └─ No module dependencies
  │
  ├─ Compute Module
  │    ├─ Required inputs: location, VM size, admin password
  │    ├─ Depends on: Networking Module outputs (subnet_id, nsg_id)
  │    ├─ Outputs exported: VM ID, IP addresses, disk IDs
  │    └─ Internal: Managed identity auto-created
  │
  ├─ Bastion Module
  │    ├─ Required inputs: location, bastion SKU
  │    ├─ Depends on: Networking Module outputs (bastion_subnet_id)
  │    ├─ Outputs exported: Bastion host ID, public IP
  │    └─ No dependency on Compute Module (can deploy independently)
  │
  └─ Storage Module
       ├─ Required inputs: location, storage account tier
       ├─ No module dependencies
       ├─ Outputs exported: Storage account IDs, endpoints
       └─ Integration: VM gets RBAC role for storage access (not specified here)
```

---

## Variable Validation Rules

### Location
- Must be valid Azure region (eastus, westus2, etc.)
- Terraform: `validation { condition = contains(var.valid_azure_regions, var.location) }`

### CIDR Notation
- Must be RFC3986 valid (e.g., 10.0.0.0/16, 10.0.1.0/24)
- Subnets must not overlap
- Must be private ranges (10.x, 172.16-31.x, 192.168.x)

### VM Size
- Must be available in selected region
- Validate via: `az vm list-sizes --location eastus --query "[].name"`

### Environment
- Must be one of: dev, staging, prod
- Terraform: `validation { condition = contains(["dev", "staging", "prod"], var.environment) }`

### Storage Account Name
- Must be 3-24 characters, lowercase alphanumeric only
- Must be globally unique
- Terraform: `validation { condition = length(var.storage_account_name) >= 3 && length(var.storage_account_name) <= 24 }`

---

## Contract Status

✅ **APPROVED** - Ready for implementation in Phase 2

All module interfaces defined with:
- Clear input requirements and types
- Optional parameters with sensible defaults
- Comprehensive output exports
- Dependency documentation
- Validation rules for critical inputs

