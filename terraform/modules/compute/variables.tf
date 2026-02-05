# Compute Module - Variables

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region for resources"
  type        = string
}

variable "vm_name" {
  description = "Virtual Machine name"
  type        = string
}

variable "vm_size" {
  description = "Virtual Machine SKU"
  type        = string
  default     = "Standard_B2s"
}

variable "subnet_id" {
  description = "Subnet ID where VM NIC will be attached"
  type        = string
}

variable "primary_nsg_id" {
  description = "Primary Network Security Group ID"
  type        = string
}

variable "vm_admin_username" {
  description = "VM administrator username"
  type        = string
}

variable "vm_admin_password" {
  description = "VM administrator password"
  type        = string
  sensitive   = true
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

variable "os_disk_size_gb" {
  description = "OS disk size in GB"
  type        = number
  default     = 30
}

variable "data_disk_size_gb" {
  description = "Data disk size in GB"
  type        = number
  default     = 100
}

variable "data_disk_count" {
  description = "Number of data disks"
  type        = number
  default     = 2
}

variable "logs_storage_account_id" {
  description = "Storage account ID for logs (for RBAC assignment)"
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
