# Azure Networking Module - Main Configuration
# This module creates:
# - Virtual Network (VNet)
# - Primary compute subnet
# - Bastion subnet
# - Network Security Groups (NSGs)
# - NAT Gateway for outbound connectivity

terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80"
    }
  }
}

# Virtual Network
resource "azurerm_virtual_network" "main" {
  name                = var.vnet_name
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.vnet_address_space

  tags = merge(
    var.tags,
    {
      ResourceType = "VirtualNetwork"
      Purpose      = "core-infrastructure"
    }
  )
}

# Primary Subnet (for compute resources - VMs, etc.)
resource "azurerm_subnet" "primary" {
  name                 = var.primary_subnet_name
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = [var.primary_subnet_cidr]
}

# Bastion Subnet (MUST be named "AzureBastionSubnet" - Azure requirement)
resource "azurerm_subnet" "bastion" {
  name                 = var.bastion_subnet_name # Must be "AzureBastionSubnet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = [var.bastion_subnet_cidr]

  # Bastion requires minimum /26
  # Azure automatically disables service endpoints and network policies
}

# Primary Network Security Group (for compute subnet - deny-by-default policy)
resource "azurerm_network_security_group" "primary" {
  name                = var.primary_nsg_name
  location            = var.location
  resource_group_name = var.resource_group_name

  tags = merge(
    var.tags,
    {
      ResourceType = "NetworkSecurityGroup"
      Purpose      = "primary-compute-security"
    }
  )
}

# Primary NSG Rules: Deny all inbound (default), allow outbound

# Inbound Rule 1: Allow SSH from Bastion subnet
resource "azurerm_network_security_rule" "primary_allow_ssh_inbound" {
  name                        = "AllowSSHFromBastion"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = var.bastion_subnet_cidr
  destination_address_prefix  = "*"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.primary.name
}

# Inbound Rule 2: Allow RDP from Bastion subnet
resource "azurerm_network_security_rule" "primary_allow_rdp_inbound" {
  name                        = "AllowRDPFromBastion"
  priority                    = 110
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "3389"
  source_address_prefix       = var.bastion_subnet_cidr
  destination_address_prefix  = "*"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.primary.name
}

# Outbound Rule 1: Allow HTTPS to Internet (for Azure API calls, package downloads)
resource "azurerm_network_security_rule" "primary_allow_https_outbound" {
  name                        = "AllowHTTPSOutbound"
  priority                    = 100
  direction                   = "Outbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "443"
  source_address_prefix       = "*"
  destination_address_prefix  = "Internet"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.primary.name
}

# Outbound Rule 2: Allow DNS to Internet (for name resolution)
resource "azurerm_network_security_rule" "primary_allow_dns_outbound" {
  name                        = "AllowDNSOutbound"
  priority                    = 110
  direction                   = "Outbound"
  access                      = "Allow"
  protocol                    = "Udp"
  source_port_range           = "*"
  destination_port_range      = "53"
  source_address_prefix       = "*"
  destination_address_prefix  = "Internet"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.primary.name
}

# Bastion Network Security Group
resource "azurerm_network_security_group" "bastion" {
  name                = var.bastion_nsg_name
  location            = var.location
  resource_group_name = var.resource_group_name

  tags = merge(
    var.tags,
    {
      ResourceType = "NetworkSecurityGroup"
      Purpose      = "bastion-security"
    }
  )
}

# Bastion NSG Rules

# Inbound Rule: Allow HTTPS from Internet (users connect via browser)
resource "azurerm_network_security_rule" "bastion_allow_https_inbound" {
  name                        = "AllowHTTPSInbound"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "443"
  source_address_prefix       = "Internet"
  destination_address_prefix  = "*"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.bastion.name
}

# Outbound Rule 1: Allow SSH to primary subnet (Bastion accesses VMs)
resource "azurerm_network_security_rule" "bastion_allow_ssh_outbound" {
  name                        = "AllowSSHOutbound"
  priority                    = 100
  direction                   = "Outbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = "*"
  destination_address_prefix  = var.primary_subnet_cidr
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.bastion.name
}

# Outbound Rule 2: Allow RDP to primary subnet (for Windows VMs)
resource "azurerm_network_security_rule" "bastion_allow_rdp_outbound" {
  name                        = "AllowRDPOutbound"
  priority                    = 110
  direction                   = "Outbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "3389"
  source_address_prefix       = "*"
  destination_address_prefix  = var.primary_subnet_cidr
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.bastion.name
}

# Outbound Rule 3: Allow HTTPS to Internet (Azure API calls)
resource "azurerm_network_security_rule" "bastion_allow_https_outbound" {
  name                        = "AllowHTTPSOutbound"
  priority                    = 120
  direction                   = "Outbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "443"
  source_address_prefix       = "*"
  destination_address_prefix  = "Internet"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.bastion.name
}

# Associate NSGs with subnets
resource "azurerm_subnet_network_security_group_association" "primary" {
  subnet_id                 = azurerm_subnet.primary.id
  network_security_group_id = azurerm_network_security_group.primary.id
}

resource "azurerm_subnet_network_security_group_association" "bastion" {
  subnet_id                 = azurerm_subnet.bastion.id
  network_security_group_id = azurerm_network_security_group.bastion.id
}

# Public IP for NAT Gateway
resource "azurerm_public_ip" "nat_gateway" {
  name                = "pip-nat-gateway-${local.naming_prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = merge(
    var.tags,
    {
      ResourceType = "PublicIP"
      Purpose      = "nat-gateway-outbound"
    }
  )
}

# NAT Gateway for outbound connectivity
resource "azurerm_nat_gateway" "main" {
  name                = "nat-gateway-${local.naming_prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku_name            = "Standard"

  tags = merge(
    var.tags,
    {
      ResourceType = "NATGateway"
      Purpose      = "outbound-connectivity"
    }
  )
}

# Associate public IP with NAT Gateway
resource "azurerm_nat_gateway_public_ip_association" "main" {
  nat_gateway_id       = azurerm_nat_gateway.main.id
  public_ip_address_id = azurerm_public_ip.nat_gateway.id
}

# Associate NAT Gateway with primary subnet
resource "azurerm_subnet_nat_gateway_association" "primary" {
  subnet_id      = azurerm_subnet.primary.id
  nat_gateway_id = azurerm_nat_gateway.main.id
}
