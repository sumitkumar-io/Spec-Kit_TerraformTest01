variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  validation {
    condition     = can(regex("^(dev|staging|prod)$", var.environment))
    error_message = "Environment must be one of: dev, staging, prod"
  }
}

variable "azure_region" {
  description = "Azure region for resources"
  type        = string
  default     = "eastus"
}

variable "project_name" {
  description = "Project name for resource naming (lowercase, no spaces)"
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.project_name))
    error_message = "Project name must contain only lowercase letters, numbers, and hyphens"
  }
}

variable "cost_center" {
  description = "Cost center code for billing allocation"
  type        = string
}

variable "owner" {
  description = "Owner/team responsible for infrastructure"
  type        = string
  default     = "infrastructure-team"
}

# Networking Variables
variable "vnet_address_space" {
  description = "Address space for Virtual Network (CIDR blocks)"
  type        = list(string)
  default     = ["10.0.0.0/16"]
  validation {
    condition = alltrue([
      for cidr in var.vnet_address_space : can(cidrhost(cidr, 0))
    ])
    error_message = "All vnet_address_space values must be valid CIDR blocks"
  }
}

variable "primary_subnet_cidr" {
  description = "CIDR block for primary compute subnet"
  type        = string
  default     = "10.0.1.0/24"
  validation {
    condition     = can(cidrhost(var.primary_subnet_cidr, 0))
    error_message = "primary_subnet_cidr must be a valid CIDR block"
  }
}

variable "bastion_subnet_cidr" {
  description = "CIDR block for Bastion subnet (must be /26 or larger)"
  type        = string
  default     = "10.0.2.0/26"
  validation {
    condition     = can(cidrhost(var.bastion_subnet_cidr, 0)) && tonumber(split("/", var.bastion_subnet_cidr)[1]) <= 26
    error_message = "bastion_subnet_cidr must be a valid CIDR block with /26 or larger"
  }
}

# Virtual Machine Variables
variable "vm_size" {
  description = "Azure VM size/SKU"
  type        = string
  default     = "Standard_B2s"
}

variable "vm_admin_username" {
  description = "Administrator username for VM"
  type        = string
  validation {
    condition     = can(regex("^[a-zA-Z0-9_]{1,64}$", var.vm_admin_username)) && !can(regex("^(admin|administrator|root|sa)$", var.vm_admin_username))
    error_message = "VM admin username must be 1-64 alphanumeric characters and not be admin, administrator, root, or sa"
  }
}

variable "vm_admin_password" {
  description = "Administrator password for VM (use Azure Key Vault in production!)"
  type        = string
  sensitive   = true
  validation {
    condition     = length(var.vm_admin_password) >= 12 && can(regex("[A-Z]", var.vm_admin_password)) && can(regex("[a-z]", var.vm_admin_password)) && can(regex("[0-9]", var.vm_admin_password)) && can(regex("[^a-zA-Z0-9]", var.vm_admin_password))
    error_message = "VM admin password must be 12+ characters with uppercase, lowercase, digit, and special character"
  }
}

variable "vm_image_publisher" {
  description = "VM image publisher"
  type        = string
  default     = "Canonical"
}

variable "vm_image_offer" {
  description = "VM image offer"
  type        = string
  default     = "0001-com-ubuntu-server-focal"
}

variable "vm_image_sku" {
  description = "VM image SKU"
  type        = string
  default     = "20_04-lts-gen2"
}

variable "vm_image_version" {
  description = "VM image version"
  type        = string
  default     = "Latest"
}

variable "vm_os_disk_size_gb" {
  description = "Size of VM OS disk in GB"
  type        = number
  default     = 30
  validation {
    condition     = var.vm_os_disk_size_gb >= 20 && var.vm_os_disk_size_gb <= 2048
    error_message = "VM OS disk size must be between 20 and 2048 GB"
  }
}

variable "vm_data_disk_size_gb" {
  description = "Size of VM data disks in GB"
  type        = number
  default     = 100
  validation {
    condition     = var.vm_data_disk_size_gb >= 10 && var.vm_data_disk_size_gb <= 32767
    error_message = "VM data disk size must be between 10 and 32767 GB"
  }
}

variable "vm_data_disk_count" {
  description = "Number of data disks to attach to VM"
  type        = number
  default     = 2
  validation {
    condition     = var.vm_data_disk_count >= 0 && var.vm_data_disk_count <= 64
    error_message = "VM data disk count must be between 0 and 64"
  }
}

# Storage Variables
variable "storage_account_tier" {
  description = "Storage account tier"
  type        = string
  default     = "Standard"
  validation {
    condition     = can(regex("^(Standard|Premium)$", var.storage_account_tier))
    error_message = "Storage account tier must be Standard or Premium"
  }
}

variable "storage_account_replication_type" {
  description = "Storage account replication type"
  type        = string
  default     = "LRS"
  validation {
    condition     = can(regex("^(LRS|GRS|RAGRS|ZRS)$", var.storage_account_replication_type))
    error_message = "Storage account replication type must be one of: LRS, GRS, RAGRS, ZRS"
  }
}

variable "storage_account_https_only" {
  description = "Enforce HTTPS-only access to storage"
  type        = bool
  default     = true
}

variable "storage_account_min_tls_version" {
  description = "Minimum TLS version for storage connections"
  type        = string
  default     = "TLS1_2"
  validation {
    condition     = can(regex("^(TLS1_0|TLS1_1|TLS1_2)$", var.storage_account_min_tls_version))
    error_message = "Storage account minimum TLS version must be one of: TLS1_0, TLS1_1, TLS1_2"
  }
}

# Bastion Variables
variable "bastion_sku" {
  description = "Azure Bastion SKU"
  type        = string
  default     = "Standard"
  validation {
    condition     = can(regex("^(Standard|Basic)$", var.bastion_sku))
    error_message = "Bastion SKU must be Standard or Basic"
  }
}

variable "bastion_enable_shareable_link" {
  description = "Enable Bastion shareable link feature"
  type        = bool
  default     = false
}

# NSG Variables
variable "enable_nsg_flow_logs" {
  description = "Enable flow logs for NSG rules"
  type        = bool
  default     = false
}

variable "nsg_flow_logs_retention_days" {
  description = "Retention period for NSG flow logs (0 = indefinite)"
  type        = number
  default     = 30
  validation {
    condition     = var.nsg_flow_logs_retention_days >= 0 && var.nsg_flow_logs_retention_days <= 365
    error_message = "NSG flow logs retention must be between 0 and 365 days"
  }
}

# Additional Tags
variable "additional_tags" {
  description = "Additional tags to apply to all resources"
  type        = map(string)
  default     = {}
}
