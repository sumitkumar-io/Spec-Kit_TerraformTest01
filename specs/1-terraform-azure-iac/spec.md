# Feature Specification: Translate Azure Architecture Diagram into Terraform IaC

**Feature Branch**: `1-terraform-azure-iac`  
**Created**: 2026-02-05  
**Status**: Draft  
**Input**: Azure architecture diagram with resource group, virtual machines, bastion, networking, and storage components

## Overview

Translate the approved Azure architecture diagram into production-ready Terraform Infrastructure-as-Code (IaC) files that provision all resources shown in the diagram. The specification focuses on creating Terraform modules that align with the Project Constitution (IaC-First, State Management, Minimal Core, Security-by-Default, Modular Structure, Tagging & Cost Accountability).

**Architecture Diagram Source**: Provided in feature request  
**Target Output**: Modular Terraform code with `main.tf`, `variables.tf`, `outputs.tf`, and module subdirectories

---

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Provision Core Networking Infrastructure (Priority: P1)

**Scenario**: Infrastructure engineer needs to provision the virtual network, subnets, and network security groups as shown in the diagram to establish secure network boundaries.

**Why this priority**: P1 - Foundational. All other resources (VMs, Bastion, storage) depend on this networking layer.

**Independent Test**: Can be fully tested by running `terraform apply -target=module.networking` and verifying:
- Virtual network created with correct address space
- Subnet created with correct address prefix
- Two network security groups created and associated with appropriate resources
- NAT Gateway associated with subnet delivers value for outbound connectivity

**Acceptance Scenarios**:

1. **Given** a Terraform workspace with networking module configuration, **When** `terraform apply` executes, **Then** an Azure virtual network is created with the address space specified in architecture (recommend 10.0.0.0/16 unless specified)
2. **Given** the virtual network exists, **When** terraform apply targets the subnet resource, **Then** a subnet is created (recommend 10.0.1.0/24) with NAT Gateway for outbound traffic
3. **Given** subnets exist, **When** Terraform applies NSG rules, **Then** network security groups are created with deny-all inbound default and allow rules for specific traffic (SSH/RDP for admin access)
4. **Given** all networking resources created, **When** `terraform validate` runs, **Then** no syntax errors and resource references are valid

---

### User Story 2 - Deploy Azure Virtual Machine with Disks (Priority: P1)

**Scenario**: Infrastructure engineer provisions a virtual machine with OS disk and two additional data disks (Data 1, Data 2) as shown in the diagram for application workload hosting.

**Why this priority**: P1 - Core compute workload. Enables subsequent configuration and application deployment.

**Independent Test**: Can be fully tested by running `terraform apply -target=module.compute` and verifying:
- VM created with correct size and OS image
- NIC connected to subnet and NSG applied
- OS disk and 2 data disks attached and provisioned
- Managed identity assigned for Azure authentication

**Acceptance Scenarios**:

1. **Given** networking infrastructure exists, **When** `terraform apply` targets compute module, **Then** a virtual machine is created in the configured subnet
2. **Given** VM resource is created, **When** network interface is provisioned, **Then** NIC is attached to correct subnet and network security group is applied
3. **Given** VM is configured, **When** storage resources are provisioned, **Then** OS disk (Premium or Standard SSD) and two data disks are created and attached
4. **Given** VM deployment completes, **When** `terraform output` displays VM outputs, **Then** public IP or private IP is accessible and VM is reachable

---

### User Story 3 - Deploy Azure Bastion for Secure Remote Access (Priority: P2)

**Scenario**: Infrastructure engineer provisions Azure Bastion in a dedicated subnet to enable secure, browser-based access to the virtual machine without exposing it to the internet.

**Why this priority**: P2 - Security hardening. Enhances access control but not required for initial VM operation.

**Independent Test**: Can be fully tested by running `terraform apply -target=module.bastion` and verifying:
- Bastion subnet created with AzureBastionSubnet name (required by Azure)
- Bastion host provisioned with Standard SKU
- Bastion NSG allows inbound HTTPS only from required sources

**Acceptance Scenarios**:

1. **Given** virtual network exists, **When** Terraform creates bastion subnet, **Then** subnet is created with name "AzureBastionSubnet" and address space (recommend 10.0.2.0/26)
2. **Given** bastion subnet exists, **When** bastion NSG rules are applied, **Then** inbound rule allows HTTPS (443) from Internet and outbound rules allow connectivity to required services
3. **Given** bastion subnet and NSG configured, **When** `terraform apply` creates bastion resource, **Then** Azure Bastion Standard instance is provisioned successfully
4. **Given** bastion deployed, **When** portal access tested, **Then** users can access VM via Bastion console without direct internet exposure

---

### User Story 4 - Configure Diagnostic and Logs Storage (Priority: P2)

**Scenario**: Infrastructure engineer creates two storage accounts for operational requirements: one for diagnostic logs and one for application logs, enabling centralized observability per the architecture diagram.

**Why this priority**: P2 - Operational observability. Important for monitoring but deployable independently of compute.

**Independent Test**: Can be fully tested by running `terraform apply -target=module.storage` and verifying:
- Two storage accounts created with LRS redundancy
- Diagnostic logs storage account configured for VM diagnostic extension
- Logs storage account configured for application logging
- Both accounts enforce HTTPS and have encryption at rest

**Acceptance Scenarios**:

1. **Given** resource group exists, **When** `terraform apply` targets storage module, **Then** two separate storage accounts are created (diagnostic-logs and logs)
2. **Given** storage accounts created, **When** storage properties are validated, **Then** both have Standard tier, LRS redundancy, and HTTPS-only enforcement
3. **Given** diagnostic storage account exists, **When** `terraform output` displays, **Then** account is tagged with `Purpose: diagnostics` for cost tracking
4. **Given** logs storage account exists, **When** `terraform output` displays, **Then** account is tagged with `Purpose: application-logs`

---

### User Story 5 - Apply Consistent Tagging and Cost Accountability (Priority: P3)

**Scenario**: Infrastructure engineer ensures all resources include mandatory tags (Environment, Project, CostCenter, ManagedBy) for cost allocation, compliance audits, and lifecycle management.

**Why this priority**: P3 - Governance. Deployable independently but should be validated across all resources.

**Independent Test**: Can be fully tested by running `terraform output all_resources_with_tags` and verifying all resources include required tags per Constitution Principle VI.

**Acceptance Scenarios**:

1. **Given** all infrastructure modules complete, **When** `terraform apply` runs with complete configuration, **Then** all resources include tags: Environment, Project, CostCenter, ManagedBy=terraform
2. **Given** resources are tagged, **When** `terraform state show` is queried, **Then** tags propagate correctly (verify no resources missing mandatory tags)
3. **Given** cost tracking enabled, **When** Azure Cost Management queries resources, **Then** resources are properly categorized by Project and CostCenter
4. **Given** Terraform state exists, **When** `terraform plan` runs after tag updates, **Then** no drift detected in tag state

---

### Edge Cases

- **VM Creation in New Region**: What if deployment switches Azure regions? Terraform must detect and update vnet address space appropriately
- **Storage Account Name Collision**: Storage account names are globally unique in Azure; Terraform must handle random suffix generation
- **Bastion Subnet Naming**: Azure requires bastion subnet to be named exactly "AzureBastionSubnet"; Terraform must validate or enforce this naming
- **Disk Reuse**: What if Terraform plan detects existing disks with same names? Should preserve or recreate?
- **Service Principal Permissions**: What if service principal running Terraform lacks required RBAC permissions? Should fail gracefully with actionable error message

---

## Requirements *(mandatory)*

### Functional Requirements

**FR-001**: Terraform configuration MUST provision an Azure virtual network with address space and subnets exactly matching the architecture diagram (primary subnet + bastion subnet)

**FR-002**: Terraform configuration MUST create two network security groups with inbound/outbound rules that match diagram intent:
  - Primary NSG: Allow SSH (22) and RDP (3389) from admin sources, deny all other inbound
  - Bastion NSG: Allow HTTPS (443) inbound from Internet, allow outbound to VM subnet (port 3389/22)

**FR-003**: Terraform configuration MUST provision a virtual machine in the primary subnet with:
  - Configurable VM size (suggest Standard_B2s as minimum)
  - OS disk attached (Premium SSD or Standard HDD, configurable)
  - Two additional data disks attached (Data 1, Data 2)
  - System-assigned managed identity for Azure service authentication

**FR-004**: Terraform configuration MUST provision Azure Bastion in dedicated subnet with:
  - Standard SKU for production use
  - Appropriate NSG rules for secure access
  - Bastion subnet named "AzureBastionSubnet" (Azure requirement)

**FR-005**: Terraform configuration MUST create two storage accounts for:
  - Diagnostic logs storage (for VM diagnostics extension)
  - Application logs storage (for application logging)
  - Both with Standard tier, LRS redundancy, HTTPS-only

**FR-006**: Terraform configuration MUST apply mandatory tags to all resources per Constitution Principle VI:
  - `Environment` (dev/staging/prod)
  - `Project` (project identifier)
  - `CostCenter` (cost allocation)
  - `ManagedBy` (always "terraform" for IaC tracking)

**FR-007**: Terraform state files MUST be stored remotely in Azure Storage Account (per Constitution Principle II) with:
  - Encryption at rest enabled
  - Versioning enabled
  - Access control enforced

**FR-008**: Terraform code MUST pass validation checks:
  - `terraform validate` succeeds with no errors
  - `terraform fmt` confirms code is properly formatted
  - No hardcoded credentials, secrets, or environment-specific values in .tf files

**FR-009**: Terraform modules MUST be organized into logical subdirectories:
  - `modules/networking/` (vnet, subnets, NSGs, NAT Gateway)
  - `modules/compute/` (VM, NICs, disks, managed identity)
  - `modules/bastion/` (Bastion subnet, Bastion host, NSG)
  - `modules/storage/` (storage accounts for diagnostics and logs)
  - Root `main.tf` orchestrates module instantiation

**FR-010**: Terraform outputs MUST expose:
  - Virtual network ID and address space
  - Subnet IDs
  - VM private IP, public IP (if applicable), VM ID
  - Bastion host ID and resource URI
  - Storage account names and connection strings (non-sensitive)
  - All resource IDs for downstream reference

### Key Entities

- **Resource Group**: Container for all Azure resources (name, location derived from variables)
- **Virtual Network (VNet)**: Network boundary (address space, subnets)
- **Subnets**: Primary subnet for VM, AzureBastionSubnet for Bastion
- **Network Security Groups (NSGs)**: Firewall rules for network traffic control
- **Network Interface (NIC)**: Attachment point for VM to subnet
- **Virtual Machine**: Compute workload with OS and data disks
- **Managed Disks**: OS disk, Data Disk 1, Data Disk 2 (Premium or Standard)
- **Azure Bastion**: Secure remote access host
- **Storage Accounts**: Diagnostic logs, application logs (distinct accounts)
- **Managed Identity**: VM system-assigned identity for Azure service authentication
- **Tags**: Metadata for cost tracking, compliance, and resource management

---

## Success Criteria *(mandatory)*

### Measurable Outcomes

**SC-001**: Infrastructure Completeness - All resources shown in architecture diagram are provisioned by Terraform code; `terraform apply` creates 100% of required resources (VNet, 2 subnets, 2 NSGs, NAT Gateway, VM with 3 disks, Bastion, 2 storage accounts)

**SC-002**: IaC Compliance - Configuration passes all constitution checks:
  - Zero hardcoded values (all via variables)
  - Remote state storage configured
  - Modular structure with clear module boundaries
  - All resources tagged per Principle VI

**SC-003**: Terraform Code Quality - Code quality metrics achieved:
  - `terraform validate` returns zero errors
  - `terraform fmt` shows zero formatting violations
  - All modules have documented variables.tf with descriptions and defaults
  - All modules have outputs.tf with descriptions of exported values

**SC-004**: State Management Verification - Terraform state properly managed:
  - State file stored in remote Azure Storage Account (not local)
  - State file locked during apply operations (prevent concurrent modifications)
  - `terraform state list` shows 10-15 resources (verify no orphaned resources)

**SC-005**: Access & Connectivity - Deployed infrastructure is functional and secure:
  - VM is reachable via Bastion (browser-based access verified)
  - VM can reach Internet via NAT Gateway (outbound connectivity)
  - Storage accounts accessible only via HTTPS (port 443)

**SC-006**: Documentation Completeness - All Terraform modules are documented:
  - Each module has `variables.tf` with variable descriptions and type hints
  - Each module has `outputs.tf` with output descriptions
  - Root `main.tf` includes comments explaining module usage
  - README.md at root explains how to use Terraform configuration

**SC-007**: Disaster Recovery - Terraform enables infrastructure reproducibility:
  - `terraform destroy` cleanly removes all resources without orphans
  - `terraform apply` can recreate infrastructure from scratch in under 5 minutes
  - Terraform plan shows expected changes before apply (no surprises)

**SC-008**: Cost Visibility - Resource tagging enables cost allocation:
  - Azure Cost Management can group resources by Project and CostCenter
  - Monthly cost reports show breakdown by resource type and tag

---

## Assumptions

- **Azure Subscription**: User already has an Azure subscription with owner or contributor role
- **Service Principal**: Service principal or managed identity exists for Terraform authentication
- **Azure Region**: Primary region assumed to be eastus (user can override via variables)
- **VM Size**: Standard_B2s assumed as minimum viable size for testing (customizable)
- **OS Image**: Ubuntu 20.04 LTS assumed (customizable via variables)
- **Storage Tier**: Standard storage (not Premium) assumed for cost optimization (customizable)
- **Bastion SKU**: Standard SKU assumed for production use (Basic SKU available if cost is constraint)
- **Managed Identity**: System-assigned (not user-assigned) assumed; suffices for initial Azure service auth
- **RBAC Model**: Owner/Contributor service principal permissions assumed; will fail gracefully if insufficient
- **State Backend**: Azure Storage Account with SAS token or managed identity authentication available
- **Terraform Version**: Terraform 1.0+ assumed; may require `required_version` constraint in config
- **No Existing Resources**: Deployment assumes clean resource group; will fail if resources already exist with same names

---

## NEEDS CLARIFICATION *(if applicable)*

None - architecture diagram provides sufficient detail to specify requirements without ambiguity.

---

## Implementation Notes

- Reference Azure Verified Modules (AVM) for production-ready patterns where applicable
- Each module should follow Terraform best practices (DRY principle, clear variable passing)
- Consider `terraform workspace` for multi-environment management (dev/staging/prod)
- Implement pre-commit hooks for `terraform fmt` and `terraform validate` checks
- Plan for future enhancements: Azure Monitor integration, auto-scaling policies, backup/DR

