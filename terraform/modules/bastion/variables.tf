# Bastion Module - Variables

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region for resources"
  type        = string
}

variable "bastion_name" {
  description = "Azure Bastion host name"
  type        = string
}

variable "bastion_sku" {
  description = "Azure Bastion SKU (Standard or Basic)"
  type        = string
  default     = "Standard"
}

variable "bastion_subnet_id" {
  description = "Bastion subnet ID (must be named 'AzureBastionSubnet')"
  type        = string
}

variable "bastion_public_ip" {
  description = "Public IP address name for Bastion"
  type        = string
}

variable "vnet_id" {
  description = "Virtual Network ID (for reference)"
  type        = string
  default     = ""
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
