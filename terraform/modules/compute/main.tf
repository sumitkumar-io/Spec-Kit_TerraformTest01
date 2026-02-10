# Compute Module - Main Configuration
# This module creates:
# - Network Interface (NIC)
# - Virtual Machine
# - OS disk
# - Data disks (2 by default)
# - Managed Identity
# - RBAC role assignments

terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80"
    }
  }
}

# User-Assigned Managed Identity for VM authentication
resource "azurerm_user_assigned_identity" "vm" {
  name                = "mi-${local.naming_prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name

  tags = merge(
    var.tags,
    {
      ResourceType = "ManagedIdentity"
      Purpose      = "vm-azure-service-auth"
    }
  )
}

# Network Interface (NIC)
resource "azurerm_network_interface" "vm" {
  name                = "nic-${local.naming_prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
  }

  tags = merge(
    var.tags,
    {
      ResourceType = "NetworkInterface"
      Purpose      = "vm-primary-nic"
    }
  )
}

# Associate NSG with NIC
resource "azurerm_network_interface_security_group_association" "vm" {
  network_interface_id      = azurerm_network_interface.vm.id
  network_security_group_id = var.primary_nsg_id
}

# OS Disk
resource "azurerm_managed_disk" "os" {
  name                 = "disk-os-${local.naming_prefix}"
  location             = var.location
  resource_group_name  = var.resource_group_name
  storage_account_type = "Standard_LRS"
  create_option        = "Empty"
  disk_size_gb         = var.os_disk_size_gb

  tags = merge(
    var.tags,
    {
      ResourceType = "ManagedDisk"
      Purpose      = "os-disk"
      DiskType     = "OS"
    }
  )
}

# Data Disks
resource "azurerm_managed_disk" "data" {
  count                = var.data_disk_count
  name                 = "disk-data-${local.naming_prefix}-${count.index + 1}"
  location             = var.location
  resource_group_name  = var.resource_group_name
  storage_account_type = "Standard_LRS"
  create_option        = "Empty"
  disk_size_gb         = var.data_disk_size_gb

  tags = merge(
    var.tags,
    {
      ResourceType = "ManagedDisk"
      Purpose      = "data-disk"
      DiskType     = "Data"
      DiskNumber   = count.index + 1
    }
  )
}

# Virtual Machine
resource "azurerm_linux_virtual_machine" "main" {
  name                = var.vm_name
  location            = var.location
  resource_group_name = var.resource_group_name
  size                = var.vm_size

  # Disable SSH key for password authentication
  disable_password_authentication = false

  # Primary network interface configuration
  network_interface_ids = [azurerm_network_interface.vm.id]

  # OS disk configuration
  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
    disk_size_gb         = var.os_disk_size_gb
  }

  # OS image
  source_image_reference {
    publisher = var.vm_image_publisher
    offer     = var.vm_image_offer
    sku       = var.vm_image_sku
    version   = var.vm_image_version
  }

  # Admin user
  admin_username = var.vm_admin_username

  # Admin password
  admin_password = var.vm_admin_password

  # Managed Identity
  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.vm.id]
  }

  tags = merge(
    var.tags,
    {
      ResourceType = "VirtualMachine"
      Purpose      = "compute-workload"
    }
  )

  lifecycle {
    ignore_changes = [
      # Ignore changes to OS disk as we manage it separately
      os_disk,
    ]
  }

  depends_on = [azurerm_managed_disk.os]
}

# Attach data disks to VM
resource "azurerm_virtual_machine_data_disk_attachment" "data" {
  count              = var.data_disk_count
  managed_disk_id    = azurerm_managed_disk.data[count.index].id
  virtual_machine_id = azurerm_linux_virtual_machine.main.id
  lun                = count.index
  caching            = "ReadWrite"
}

# Role Assignment: Managed Identity -> Storage Account (Logs) access
# This allows the VM to authenticate to Azure services using managed identity
resource "azurerm_role_assignment" "vm_storage_logs_access" {
  scope                = var.logs_storage_account_id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_user_assigned_identity.vm.principal_id
}
