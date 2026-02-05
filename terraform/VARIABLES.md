# Terraform Variables Documentation

This document describes all input variables used in the Terraform configuration.

## Root Module Variables

### Environment Configuration

#### `environment`
- **Type**: `string`
- **Description**: Deployment environment (dev, staging, prod)
- **Required**: `true`
- **Example**: `"dev"`
- **Validation**: Must be one of: dev, staging, prod

#### `azure_region`
- **Type**: `string`
- **Description**: Azure region for resource deployment
- **Required**: `true`
- **Default**: `"eastus"`
- **Example**: `"westus2"`, `"northeurope"`

#### `project_name`
- **Type**: `string`
- **Description**: Project name used in resource naming (lowercase, no spaces)
- **Required**: `true`
- **Example**: `"terraform"`
- **Validation**: Lowercase letters and hyphens only

### Billing & Cost Tracking

#### `cost_center`
- **Type**: `string`
- **Description**: Cost center code for chargeback and billing allocation
- **Required**: `true`
- **Example**: `"engineering"`
- **Note**: This tag is applied to all resources for cost tracking

#### `owner`
- **Type**: `string`
- **Description**: Owner/team responsible for infrastructure
- **Required**: `false`
- **Example**: `"cloud-platform-team"`

### Virtual Network Configuration

#### `vnet_address_space`
- **Type**: `list(string)`
- **Description**: Address space for Virtual Network (CIDR blocks)
- **Required**: `true`
- **Default**: `["10.0.0.0/16"]`
- **Example**: `["10.0.0.0/16"]`
- **Validation**: Must be valid CIDR notation

#### `vnet_name`
- **Type**: `string`
- **Description**: Name of Virtual Network
- **Required**: `false`
- **Default**: Generated from project name and environment
- **Example**: `"vnet-terraform-dev"`

#### `primary_subnet_cidr`
- **Type**: `string`
- **Description**: CIDR block for primary compute subnet
- **Required**: `true`
- **Default**: `"10.0.1.0/24"`
- **Example**: `"10.0.1.0/24"`
- **Note**: Must be within vnet_address_space

#### `bastion_subnet_cidr`
- **Type**: `string`
- **Description**: CIDR block for Azure Bastion subnet
- **Required**: `true`
- **Default**: `"10.0.2.0/26"`
- **Example**: `"10.0.2.0/26"`
- **Constraint**: Azure requires minimum /26 for Bastion subnet

### Virtual Machine Configuration

#### `vm_size`
- **Type**: `string`
- **Description**: Azure VM size/SKU
- **Required**: `true`
- **Default**: `"Standard_B2s"`
- **Example**: `"Standard_B2s"`, `"Standard_D2s_v3"`, `"Standard_B4ms"`
- **Note**: See [Azure VM Sizes](https://docs.microsoft.com/en-us/azure/virtual-machines/sizes)

#### `vm_admin_username`
- **Type**: `string`
- **Description**: Administrator username for VM
- **Required**: `true`
- **Example**: `"azureuser"`
- **Validation**: Must be 1-64 characters, alphanumeric and underscore only
- **Warning**: Do NOT use "admin", "administrator", "root", "sa"

#### `vm_admin_password`
- **Type**: `string` (sensitive)
- **Description**: Administrator password for VM
- **Required**: `true`
- **Validation**: Must be 12-123 characters with uppercase, lowercase, digit, and special character
- **Warning**: Use Azure Key Vault in production environments!
- **Example**: `"P@ssw0rd1234!"`

#### `vm_image_publisher`
- **Type**: `string`
- **Description**: VM image publisher
- **Required**: `false`
- **Default**: `"Canonical"`
- **Example**: `"Canonical"` (Ubuntu), `"MicrosoftWindowsServer"` (Windows)

#### `vm_image_offer`
- **Type**: `string`
- **Description**: VM image offer
- **Required**: `false`
- **Default**: `"0001-com-ubuntu-server-focal"`
- **Example**: `"0001-com-ubuntu-server-focal"` (Ubuntu 20.04)

#### `vm_image_sku`
- **Type**: `string`
- **Description**: VM image SKU
- **Required**: `false`
- **Default**: `"20_04-lts-gen2"`
- **Example**: `"20_04-lts-gen2"` (Ubuntu 20.04 LTS Gen2)

#### `vm_image_version`
- **Type**: `string`
- **Description**: VM image version
- **Required**: `false`
- **Default**: `"Latest"`

#### `vm_os_disk_size_gb`
- **Type**: `number`
- **Description**: Size of VM OS disk in GB
- **Required**: `false`
- **Default**: `30`
- **Range**: 20-2048
- **Note**: Minimum 30GB recommended for Ubuntu

#### `vm_data_disk_size_gb`
- **Type**: `number`
- **Description**: Size of VM data disks in GB
- **Required**: `false`
- **Default**: `100`
- **Range**: 10-32767
- **Note**: Two data disks created with this size

#### `vm_data_disk_count`
- **Type**: `number`
- **Description**: Number of data disks to attach to VM
- **Required**: `false`
- **Default**: `2`
- **Range**: 0-64
- **Note**: Limited by VM SKU capabilities

### Storage Account Configuration

#### `storage_account_tier`
- **Type**: `string`
- **Description**: Storage account tier
- **Required**: `false`
- **Default**: `"Standard"`
- **Options**: `"Standard"`, `"Premium"`
- **Note**: Standard for cost efficiency, Premium for high I/O

#### `storage_account_replication_type`
- **Type**: `string`
- **Description**: Storage account replication type
- **Required**: `false`
- **Default**: `"LRS"`
- **Options**: 
  - `"LRS"` (Locally Redundant Storage - single region)
  - `"GRS"` (Geo-Redundant Storage - two regions)
  - `"RAGRS"` (Read-Access GRS)
  - `"ZRS"` (Zone-Redundant Storage - within region)

#### `storage_account_https_only`
- **Type**: `bool`
- **Description**: Enforce HTTPS-only access to storage
- **Required**: `false`
- **Default**: `true`
- **Note**: Required by Constitution Principle IV (Security-by-Default)

#### `storage_account_min_tls_version`
- **Type**: `string`
- **Description**: Minimum TLS version for storage connections
- **Required**: `false`
- **Default**: `"TLS1_2"`
- **Options**: `"TLS1_0"`, `"TLS1_1"`, `"TLS1_2"`
- **Recommendation**: Use TLS1_2 or higher

### Bastion Configuration

#### `bastion_sku`
- **Type**: `string`
- **Description**: Azure Bastion SKU
- **Required**: `false`
- **Default**: `"Standard"`
- **Options**: `"Standard"`, `"Basic"` (preview)
- **Note**: Standard for production, Basic for cost savings

#### `bastion_enable_shareable_link`
- **Type**: `bool`
- **Description**: Enable Bastion shareable link feature
- **Required**: `false`
- **Default**: `false`

#### `bastion_enable_session_recording`
- **Type**: `bool`
- **Description**: Enable session recording for audit
- **Required**: `false`
- **Default**: `false`

### NSG (Network Security Group) Configuration

#### `enable_nsg_flow_logs`
- **Type**: `bool`
- **Description**: Enable flow logs for NSG rules
- **Required**: `false`
- **Default**: `false`
- **Note**: Requires storage account for logs

#### `nsg_flow_logs_retention_days`
- **Type**: `number`
- **Description**: Retention period for NSG flow logs
- **Required**: `false`
- **Default**: `30`
- **Range**: 0-365 (0 = indefinite)

### Tags

#### `additional_tags`
- **Type**: `map(string)`
- **Description**: Additional tags to apply to all resources
- **Required**: `false`
- **Default**: `{}`
- **Example**: 
  ```hcl
  additional_tags = {
    Department = "Engineering"
    Application = "WebServer"
  }
  ```

## Module Variables

### Networking Module

See `terraform/modules/networking/VARIABLES.md` for module-specific variables.

### Compute Module

See `terraform/modules/compute/VARIABLES.md` for module-specific variables.

### Bastion Module

See `terraform/modules/bastion/VARIABLES.md` for module-specific variables.

### Storage Module

See `terraform/modules/storage/VARIABLES.md` for module-specific variables.

## Variable Precedence

Terraform loads variables in the following order (later overrides earlier):

1. Default values in `variables.tf`
2. `terraform.tfvars` file
3. `terraform.tfvars.json` file
4. Environment variables (TF_VAR_*)
5. Command line flags (-var)

## Example Configurations

### Development Environment

```hcl
# terraform/environments/dev/terraform.tfvars
environment            = "dev"
azure_region           = "eastus"
project_name           = "terraform"
cost_center            = "engineering"
owner                  = "dev-team"

vnet_address_space     = ["10.0.0.0/16"]
primary_subnet_cidr    = "10.0.1.0/24"
bastion_subnet_cidr    = "10.0.2.0/26"

vm_size                = "Standard_B2s"
vm_admin_username      = "azureuser"
vm_admin_password      = "P@ssw0rd1234!"
vm_os_disk_size_gb     = 30
vm_data_disk_size_gb   = 100
vm_data_disk_count     = 2

storage_account_tier          = "Standard"
storage_account_replication_type = "LRS"
storage_account_https_only    = true
storage_account_min_tls_version = "TLS1_2"

bastion_sku            = "Standard"

additional_tags = {
  Environment = "development"
  Team        = "platform"
}
```

### Production Environment

```hcl
# terraform/environments/prod/terraform.tfvars
environment            = "prod"
azure_region           = "eastus"
project_name           = "terraform"
cost_center            = "operations"
owner                  = "ops-team"

vnet_address_space     = ["10.0.0.0/16"]
primary_subnet_cidr    = "10.0.1.0/24"
bastion_subnet_cidr    = "10.0.2.0/26"

vm_size                = "Standard_D2s_v3"
vm_admin_username      = "azureuser"
vm_admin_password      = var.prod_vm_password  # From Key Vault
vm_os_disk_size_gb     = 50
vm_data_disk_size_gb   = 256
vm_data_disk_count     = 2

storage_account_tier          = "Premium"
storage_account_replication_type = "GRS"
storage_account_https_only    = true
storage_account_min_tls_version = "TLS1_2"

bastion_sku            = "Standard"

enable_nsg_flow_logs          = true
nsg_flow_logs_retention_days  = 90

additional_tags = {
  Environment = "production"
  Team        = "platform"
  Compliance  = "required"
}
```

---

**Last Updated**: 2026-02-05  
**Version**: 1.0.0
