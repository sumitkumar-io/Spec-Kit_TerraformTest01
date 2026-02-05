# Networking Module - Variables

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region for resources"
  type        = string
}

variable "vnet_name" {
  description = "Virtual Network name"
  type        = string
}

variable "vnet_address_space" {
  description = "Virtual Network address space (CIDR blocks)"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "primary_subnet_name" {
  description = "Name of primary compute subnet"
  type        = string
}

variable "primary_subnet_cidr" {
  description = "CIDR block for primary subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "bastion_subnet_name" {
  description = "Name of Bastion subnet (MUST be 'AzureBastionSubnet')"
  type        = string
  default     = "AzureBastionSubnet"
}

variable "bastion_subnet_cidr" {
  description = "CIDR block for Bastion subnet (must be /26 or larger)"
  type        = string
  default     = "10.0.2.0/26"
}

variable "primary_nsg_name" {
  description = "Name of primary Network Security Group"
  type        = string
}

variable "bastion_nsg_name" {
  description = "Name of Bastion Network Security Group"
  type        = string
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
