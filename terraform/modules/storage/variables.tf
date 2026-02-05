# Storage Module - Variables

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region for resources"
  type        = string
}

variable "storage_account_base_name" {
  description = "Base name for storage accounts (will have suffix added)"
  type        = string
  default     = "terraform"
}

variable "account_tier" {
  description = "Storage account tier (Standard or Premium)"
  type        = string
  default     = "Standard"
  validation {
    condition     = can(regex("^(Standard|Premium)$", var.account_tier))
    error_message = "Account tier must be Standard or Premium"
  }
}

variable "account_replication_type" {
  description = "Storage account replication type (LRS, GRS, RAGRS, ZRS)"
  type        = string
  default     = "LRS"
  validation {
    condition     = can(regex("^(LRS|GRS|RAGRS|ZRS)$", var.account_replication_type))
    error_message = "Account replication type must be one of: LRS, GRS, RAGRS, ZRS"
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
    error_message = "Minimum TLS version must be one of: TLS1_0, TLS1_1, TLS1_2"
  }
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
  default     = "terraform"
}

locals {
  naming_prefix = "${var.project_name}-${var.environment}"
}
