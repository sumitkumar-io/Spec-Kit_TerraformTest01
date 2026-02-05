# Data Model: Azure Infrastructure Architecture

**Phase**: Phase 1 Design (Data Model)  
**Date**: 2026-02-05  
**Context**: Architecture for translating Azure diagram into Terraform IaC  
**Status**: ✅ Complete - Ready for contracts phase

---

## Entity Relationship Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                    Azure Resource Group                          │
│  (Container for all resources in single region)                  │
└─────────────────────────────────────────────────────────────────┘
                              │
                ┌─────────────┼─────────────┐
                │             │             │
    ┌─────────────────┐ ┌──────────────┐ ┌──────────────┐
    │   Virtual       │ │   Network    │ │   Storage    │
    │   Network       │ │   Security   │ │   Accounts   │
    │ (10.0.0.0/16)   │ │   Groups     │ │   (Diagnostics
    └────────┬────────┘ └──────────────┘ │  & Logs)
             │                            │
    ┌────────┴────────┐                   │
    │                 │                   │
┌───┴────┐       ┌────┴────┐         ┌───┴────┐
│ Subnet  │       │ Bastion │         │ Tags   │
│ Primary │       │ Subnet  │         │        │
│(10.0.1) │       │(10.0.2) │         │(Applied
└────┬────┘       └────┬────┘         │ to all)
     │                 │              └────────┘
     │            ┌────┴────────┐
     │            │             │
┌────┴──────┐ ┌──────────┐ ┌───────────────┐
│   Virtual │ │  Bastion │ │  Bastion NSG  │
│  Machine  │ │   Host   │ │  (HTTPS only) │
│  (VM)     │ └──────────┘ └───────────────┘
└────┬──────┘
     │
  ┌──┴──┬──────┬─────────┐
  │     │      │         │
┌─┴─┐ ┌─┴─┐ ┌──┴───┐ ┌────┴────┐
│NIC│ │OS │ │Data  │ │ Managed  │
│   │ │Disk│ │Disks │ │ Identity │
└───┘ └───┘ │(2)  │ └──────────┘
            └──────┘
```

---

## Entity Definitions

### 1. Resource Group

**Purpose**: Container for all Azure resources in single region

**Attributes**:
- `name`: String, unique within Azure subscription
- `location`: String, Azure region (e.g., eastus, westus2)
- `environment`: String, deployment tier (dev/staging/prod)
- `tags`: Object, metadata for cost tracking and compliance

**Terraform Resource**: `azurerm_resource_group`

**Validation Rules**:
- Location must be valid Azure region
- Name must follow pattern: `rg-{project}-{environment}`
- Tags must include Environment, Project, CostCenter, ManagedBy

**Lifecycle**:
1. Created during terraform apply
2. Marked with environment tag
3. Destroyed during terraform destroy

**Key Properties**:
- Single point of cleanup (destroying resource group destroys all contained resources)
- Region-locked (cannot span regions)

---

### 2. Virtual Network (VNet)

**Purpose**: Network boundary; enables subnet isolation and traffic control

**Attributes**:
- `name`: String (e.g., `vnet-terraform-dev-01`)
- `address_space`: CIDR block (e.g., `["10.0.0.0/16"]`)
- `location`: String, inherited from resource group
- `resource_group_name`: String, reference to parent resource group

**Terraform Resource**: `azurerm_virtual_network`

**Validation Rules**:
- Address space must be RFC1918 private range (10.x, 172.16-31.x, 192.168.x)
- Must not conflict with on-premises networks or peer VNets
- Recommended: /16 (65,536 addresses) for production scalability

**Relationships**:
- Contains: 2+ subnets (primary compute + bastion)
- Connected to: NAT Gateway (outbound routing)

**State Transitions**:
- Created → Subnets added → NSGs associated → In use

---

### 3. Subnet (Primary Compute)

**Purpose**: Isolates compute resources; enables network segmentation

**Attributes**:
- `name`: String (e.g., `subnet-terraform-dev-compute`)
- `address_prefix`: CIDR block (e.g., `["10.0.1.0/24"]`)
- `virtual_network_name`: String, reference to VNet
- `network_security_group_id`: String, reference to NSG

**Terraform Resource**: `azurerm_subnet`

**Validation Rules**:
- Address prefix must be subset of VNet address space
- Recommended: /24 (256 addresses) for small deployments
- Must not overlap with other subnets in VNet

**Relationships**:
- Parent: Virtual Network
- Contains: Network interfaces for VMs
- Protected by: Network Security Group (primary)
- Uses: NAT Gateway for outbound connectivity

**Connected Resources**:
- Virtual Machine (via NIC)
- Network Interface Card

---

### 4. Subnet (Azure Bastion)

**Purpose**: Dedicated subnet for Bastion host; required by Azure

**Attributes**:
- `name`: String, **MUST** be exactly `"AzureBastionSubnet"` (Azure requirement)
- `address_prefix`: CIDR block (e.g., `["10.0.2.0/26"]`)
- `virtual_network_name`: String, reference to VNet

**Terraform Resource**: `azurerm_subnet`

**Validation Rules**:
- **Name must be exactly "AzureBastionSubnet"** (Azure enforces this)
- Address prefix should be /26 (64 addresses, more than sufficient for Bastion)
- Should not include NAT Gateway (Bastion has its own routing)

**Relationships**:
- Parent: Virtual Network
- Contains: Azure Bastion host
- Protected by: Bastion NSG (HTTPS inbound, controlled outbound)

---

### 5. Network Security Group (Primary)

**Purpose**: Firewall rules for compute subnet; controls inbound/outbound traffic

**Attributes**:
- `name`: String (e.g., `nsg-terraform-dev-compute`)
- `location`: String, inherited from resource group
- `security_rules`: Array of rule objects

**Security Rules** (default deny-in, allow-out):

| Direction | Protocol | Port | Source | Destination | Action | Purpose |
|-----------|----------|------|--------|-------------|--------|---------|
| Inbound | SSH | 22 | Admin IPs | * | Allow | SSH access for management |
| Inbound | RDP | 3389 | Admin IPs | * | Allow | RDP for Windows access |
| Inbound | TCP | 443 | Bastion subnet | * | Allow | Application traffic from Bastion |
| Inbound | * | * | * | * | Deny | Implicit default deny |
| Outbound | TCP | 443 | * | 0.0.0.0/0 | Allow | HTTPS outbound (updates, queries) |
| Outbound | TCP | 53 | * | 0.0.0.0/0 | Allow | DNS queries |
| Outbound | UDP | 53 | * | 0.0.0.0/0 | Allow | DNS queries |
| Outbound | * | * | * | * | Deny | Implicit default deny |

**Terraform Resource**: `azurerm_network_security_group` + `azurerm_network_security_rule`

**Validation Rules**:
- Must follow principle of least privilege (deny by default)
- Source/destination CIDR must be valid IP range
- Port must be 1-65535
- No conflicting rules (e.g., allow + deny same traffic)

**Relationships**:
- Associated with: Primary compute subnet
- References: Bastion subnet CIDR for rule definition

---

### 6. Network Security Group (Bastion)

**Purpose**: Firewall rules for Bastion host; enables browser-based access

**Attributes**:
- `name`: String (e.g., `nsg-terraform-dev-bastion`)
- `location`: String, inherited from resource group
- `security_rules`: Array of rule objects

**Security Rules**:

| Direction | Protocol | Port | Source | Destination | Action | Purpose |
|-----------|----------|------|--------|-------------|--------|---------|
| Inbound | TCP | 443 | 0.0.0.0/0 | * | Allow | HTTPS from Internet (browser access) |
| Inbound | * | * | * | * | Deny | Implicit default deny |
| Outbound | TCP | 22 | * | Compute subnet | Allow | SSH to compute VM |
| Outbound | TCP | 3389 | * | Compute subnet | Allow | RDP to compute VM |
| Outbound | TCP | 443 | * | Internet | Allow | HTTPS for Azure API calls |
| Outbound | * | * | * | * | Deny | Implicit default deny |

**Relationships**:
- Associated with: Bastion subnet
- References: Compute subnet CIDR for outbound rules

---

### 7. Network Interface Card (NIC)

**Purpose**: Attachment point for VM to subnet; enables network communication

**Attributes**:
- `name`: String (e.g., `nic-terraform-dev-vm01`)
- `location`: String, inherited from resource group
- `subnet_id`: String, reference to primary subnet
- `network_security_group_id`: String, reference to primary NSG
- `private_ip_address_version`: String (IPv4 or IPv6; IPv4 default)
- `private_ip_address_allocation`: String (Dynamic or Static; Dynamic default)

**Terraform Resource**: `azurerm_network_interface`

**Validation Rules**:
- Subnet must exist in same VNet
- Private IP must be within subnet address space
- NSG must be associated

**Relationships**:
- Attached to: Primary compute subnet
- Protected by: Primary NSG
- Connected to: Virtual Machine

---

### 8. Virtual Machine

**Purpose**: Compute workload; runs applications or services

**Attributes**:
- `name`: String (e.g., `vm-terraform-dev-01`)
- `location`: String, inherited from resource group
- `vm_size`: String (e.g., Standard_B2s, Standard_D2s_v3)
- `os_disk`: Object with size, caching, managed_disk_type
- `os_profile`: Object with computer_name, admin_username, admin_password
- `storage_image_reference`: Object with publisher, offer, sku, version
- `network_interface_ids`: Array of NIC references

**Terraform Resource**: `azurerm_virtual_machine`

**Attributes - OS Image**:
- `publisher`: String (e.g., "Canonical" for Ubuntu)
- `offer`: String (e.g., "0001-com-ubuntu-server-focal")
- `sku`: String (e.g., "20_04-lts-gen2")
- `version`: String (e.g., "latest" or specific version)

**Validation Rules**:
- VM size must be valid for region
- OS image must be available in region
- admin_username must be between 1-64 characters
- admin_password must meet Azure complexity requirements
- Computer name must be 1-15 characters (Windows) or 64 chars (Linux)

**Relationships**:
- Contains: Network Interface Card (NIC)
- Has: OS Disk + Data Disks
- Has: Managed Identity (system-assigned)
- Located in: Resource group in specific region

**Lifecycle**:
1. Created with OS disk
2. NICs attached
3. Data disks attached
4. Managed identity assigned
5. Running and available
6. Deallocated or destroyed

---

### 9. Managed Disk (OS)

**Purpose**: Root filesystem for VM; contains operating system and core system files

**Attributes**:
- `name`: String (e.g., `disk-terraform-dev-vm-os`)
- `location`: String, inherited from resource group
- `size_gb`: Integer (e.g., 30 for OS disk)
- `account_type`: String (Premium_LRS, Standard_LRS, StandardSSD_LRS)
- `create_option`: String (FromImage, Empty, Copy, Restore, Import)
- `disk_encryption_set_id`: String (encryption key reference, optional)

**Terraform Resource**: `azurerm_managed_disk`

**Validation Rules**:
- Size must meet OS minimum (usually 30 GB minimum)
- Account type must be valid for region
- Premium_LRS requires Premium-capable VM size

**Relationships**:
- Attached to: Virtual Machine (OS disk)
- Type: Boot disk (contains OS)

**Disk Types**:
- Premium SSD (LRS): High performance, higher cost
- Standard SSD (LRS): Balanced, recommended for non-critical
- Standard HDD (LRS): Cost-optimized, not recommended for OS

---

### 10. Managed Disk (Data)

**Purpose**: Additional storage for applications; holds data separate from OS

**Attributes**:
- `name`: String (e.g., `disk-terraform-dev-vm-data1`, `disk-terraform-dev-vm-data2`)
- `location`: String, inherited from resource group
- `size_gb`: Integer (e.g., 100, 500)
- `account_type`: String (Standard_LRS typical for data)
- `create_option`: String ("Empty" for new blank disks)

**Terraform Resource**: `azurerm_managed_disk`

**Validation Rules**:
- Minimum 4 GB, maximum 32,767 GB
- Must match VM attachment requirements

**Relationships**:
- Attached to: Virtual Machine (data disk slot)
- Quantity: 2 disks per VM (Data1, Data2) per architecture

**Purpose in Architecture**:
- Data1: Application data or database storage
- Data2: Logs or backup storage

---

### 11. Managed Identity

**Purpose**: Authentication credential for Azure resources; eliminates key management

**Attributes**:
- `name`: String (e.g., `identity-terraform-dev-vm01`)
- `location`: String, inherited from resource group
- `type`: String (always "SystemAssigned" for VM-level identity)
- `principal_id`: String (auto-generated, used for RBAC role assignments)

**Terraform Resource**: `azurerm_user_assigned_identity` (system-assigned via VM profile)

**Validation Rules**:
- Name must be unique within resource group
- Type must be SystemAssigned (not UserAssigned in Phase 2)

**Relationships**:
- Assigned to: Virtual Machine
- Assigned roles via: RBAC role assignments (e.g., Storage Blob Data Contributor)

**Security Model**:
- No credentials stored locally
- Access tokens issued by Azure AD
- Automatic token refresh
- Scoped to specific resources via RBAC roles

---

### 12. Azure Bastion

**Purpose**: Secure, browser-based remote access to VMs; eliminates public IP exposure

**Attributes**:
- `name`: String (e.g., `bastion-terraform-dev`)
- `location`: String, inherited from resource group
- `sku`: String (Standard or Basic)
- `subnet_id`: String, reference to AzureBastionSubnet
- `ip_configuration`: Object with public_ip reference

**Terraform Resource**: `azurerm_bastion_host`

**Validation Rules**:
- SKU must be "Standard" or "Basic" (Standard recommended for production)
- Subnet must be named "AzureBastionSubnet" (Azure requirement)
- Public IP required (created with bastion resource)

**Relationships**:
- Located in: Bastion subnet
- Protected by: Bastion NSG
- Provides access to: VMs in compute subnet

**Public IP**:
- Auto-created with Bastion host
- Standard tier (required for Bastion)
- Static allocation recommended

---

### 13. Storage Accounts (Diagnostics & Logs)

**Purpose**: Centralized logging and diagnostic data collection

**Storage Account 1 - Diagnostics**:
- `name`: String (e.g., `saterraformdevdiag7k9x`)
- `account_tier`: String (Standard)
- `account_replication_type`: String (LRS - locally redundant)
- `https_traffic_only_enabled`: Boolean (true - security requirement)
- `min_tls_version`: String ("TLS1_2")
- `tags`: Object (Purpose: "diagnostics")

**Storage Account 2 - Logs**:
- `name`: String (e.g., `saterraformdevlogs2m5p`)
- `account_tier`: String (Standard)
- `account_replication_type`: String (LRS)
- `https_traffic_only_enabled`: Boolean (true)
- `min_tls_version`: String ("TLS1_2")
- `tags`: Object (Purpose: "application-logs")

**Terraform Resource**: `azurerm_storage_account`

**Validation Rules**:
- Name must be 3-24 lowercase alphanumeric characters
- Name must be globally unique across Azure
- Cannot contain hyphens (Azure naming requirement)
- Account tier must be "Standard" or "Premium"
- Replication type must be LRS, GRS, RAGRS, or GZRS

**Relationships**:
- Containers: Blob storage for logs/diagnostics
- Access: VM via managed identity RBAC role assignment
- Protected by: HTTPS-only, TLS 1.2 enforcement

**Data Lifecycle**:
1. Diagnostics written by Azure VM Guest Diagnostic Extension
2. Application logs written by app code using storage SDK
3. Data retained per organization policy (configurable)
4. Lifecycle policies can auto-archive/delete old data

---

### 14. Storage Containers (within accounts)

**Purpose**: Organization units within storage accounts; categorize logs

**Containers in Diagnostics Account**:
- `wadlogs`: Windows Azure Diagnostic logs (VM diagnostic extension output)
- `wadmetrics`: Performance metrics from VM
- `vmlogs`: Custom VM diagnostic logs

**Containers in Logs Account**:
- `application-logs`: Application error and event logs
- `audit-logs`: Security and audit trail logs

**Terraform Resource**: `azurerm_storage_container`

**Validation Rules**:
- Container name must be lowercase alphanumeric + hyphens
- Public access level: Private (default, recommended)

---

### 15. Tags (Metadata)

**Purpose**: Labels on resources for cost allocation, compliance, inventory

**Mandatory Tags** (Constitution Principle VI):
- `Environment`: String (dev/staging/prod)
- `Project`: String (project identifier)
- `CostCenter`: String (billing department code)
- `ManagedBy`: String (always "terraform" for IaC tracking)

**Optional Tags** (organizational):
- `Owner`: String (team or person responsible)
- `Purpose`: String (resource purpose, e.g., "diagnostics", "compute-workload")
- `CreatedDate`: String (creation timestamp)
- `Compliance`: String (compliance scope, e.g., "SOC2", "HIPAA")

**Terraform Implementation**:
```hcl
tags = {
  Environment = var.environment
  Project     = "terraform-azure-iac"
  CostCenter  = var.cost_center
  ManagedBy   = "terraform"
  Owner       = "infrastructure-team"
  Purpose     = "compute-workload"  # or "diagnostics", etc.
}
```

**Validation Rules**:
- All resources must include 4 mandatory tags
- Tag names must be 1-512 characters
- Tag values must be 0-256 characters (can be empty)
- Maximum 50 tags per resource

---

## Data Model Summary

**Resource Count**: 13-15 core resources
- 1x Resource Group (container)
- 1x Virtual Network
- 2x Subnets (primary + bastion)
- 2x Network Security Groups
- 1x Network Interface Card
- 1x Virtual Machine
- 3x Managed Disks (1 OS + 2 data)
- 1x Managed Identity
- 1x Azure Bastion Host
- 1x Bastion Public IP (auto-created)
- 2x Storage Accounts
- 2-3x Storage Containers (within accounts)
- ~50+ Tag assignments across all resources

**Typical Deployment Size**: ~100-120 Terraform-managed resources (including implicit resources)

---

## State Transitions & Lifecycle

### Resource Group
```
Create → Initialized → Resources Added → (Periodic: Drift checks) → Destroy
```

### Virtual Network & Subnets
```
Create → Subnets Added → NSGs Associated → In Use → (Periodic: No changes) → Destroy
```

### Network Security Groups
```
Create → Rules Added → Associated with Subnets → In Use → Destroy
```

### Virtual Machine
```
Create → NICs Attached → Disks Attached → Identity Assigned → Running → 
  (Periodic: Updates/patches via extension) → Deallocated/Destroyed
```

### Storage Accounts
```
Create → Containers Created → Lifecycle Policies Applied → Receiving Data →
  (Periodic: Retention management) → Destroy
```

---

## Validation Rules Summary

| Entity | Key Validation |
|--------|---|
| VNet | Address space must be RFC1918 private |
| Subnets | Must not overlap; must be within VNet |
| NSG Rules | Deny-by-default; explicit allows |
| VM | Size valid for region; OS image available |
| Disks | Size within limits; encryption optional |
| Storage | Name globally unique; HTTPS-only required |
| Tags | 4 mandatory on all resources |

---

## Relationships Matrix

```
Resource Group
  ├─ Virtual Network
  │    ├─ Subnet (Primary)
  │    │    ├─ NSG (Primary)
  │    │    └─ NIC → VM
  │    │         ├─ OS Disk
  │    │         ├─ Data Disk 1
  │    │         ├─ Data Disk 2
  │    │         └─ Managed Identity
  │    └─ Subnet (Bastion)
  │         └─ NSG (Bastion)
  │              └─ Bastion Host
  │                   └─ Public IP
  └─ Storage Accounts (2)
       ├─ Diagnostics → Containers (wadlogs, wadmetrics)
       └─ Logs → Containers (application-logs, audit-logs)
```

---

## Conclusion

Data model defines 15 core entities organized in a hierarchical structure enabling:
- **Modular provisioning**: Create networking (Phase 1), compute (Phase 2), bastion (Phase 3), storage (Phase 4)
- **Clear dependencies**: VNet before Subnets, NSGs before VM, etc.
- **Security-by-default**: NSG rules, managed identity, HTTPS-only storage
- **Cost tracking**: Mandatory tags on all resources
- **Disaster recovery**: Reproducible from Terraform code

**Model is ready for contract definition and implementation.**

