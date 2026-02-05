# Implementation Plan: Translate Azure Architecture Diagram into Terraform IaC

**Branch**: `1-terraform-azure-iac` | **Date**: 2026-02-05 | **Spec**: [spec.md](spec.md)  
**Input**: Feature specification from `/specs/1-terraform-azure-iac/spec.md`

---

## Summary

Convert the approved Azure architecture diagram (featuring virtual network, virtual machine with data disks, bastion host, and storage accounts) into modular, production-ready Terraform Infrastructure-as-Code. The implementation will follow the Azure Static Website Infrastructure Constitution, organizing code into four logical modules (networking, compute, bastion, storage) with centralized state management, comprehensive tagging, and security-by-default enforcement.

**Technical Approach**: 
- Terraform 1.x with Azure Provider (v3.x+)
- Modular architecture with root `main.tf` orchestrating four independent modules
- Remote state storage in Azure Storage Account with encryption and locking
- Separate `variables.tf`, `outputs.tf`, and `locals.tf` per module for reusability
- Comprehensive tagging strategy enabling cost allocation and audit trails

---

## Technical Context

**Language/Version**: Terraform 1.5+ with Azure Provider 3.80+  
**Primary Dependencies**: 
- azurerm provider (Microsoft Azure Resource Manager)
- local provider (for file generation)
- random provider (for globally unique storage account names)

**Storage**: N/A (IaC storage via Azure Storage Account state backend)  
**Testing**: terraform validate, terraform plan, Azure CLI validation, integration tests via terraform apply to dev environment  
**Target Platform**: Azure cloud (all regions supported, primary: eastus)  
**Project Type**: Infrastructure-as-Code (IaC) - single root module orchestrating 4 sub-modules  
**Performance Goals**: 
- Deployment time: <10 minutes for complete infrastructure
- State operations: <5 seconds for plan/refresh cycles
- Terraform code execution: <2 seconds for validate/format checks

**Constraints**:
- Must comply with Constitution Principle I (IaC-First, no manual Portal operations)
- Must implement remote state per Principle II (encryption, versioning, locking)
- Must provision only diagram resources per Principle III (minimal core)
- Must enforce security defaults per Principle IV (HTTPS, RBAC, encryption)
- Must organize as modules per Principle V (4 modules: networking, compute, bastion, storage)
- Must include mandatory tags per Principle VI (Environment, Project, CostCenter, ManagedBy)

**Scale/Scope**: 
- 10-15 Azure resources (VNet, 2 subnets, 2 NSGs, NAT Gateway, VM, 3 disks, NIC, Bastion, 2 storage accounts, tags)
- 4 modules with ~100-150 lines each (400-600 lines total infrastructure code)
- 1 root module with ~50 lines orchestrating sub-modules
- ~200 lines of variable definitions and outputs across all modules

---

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

### Required Principles

| Principle | Requirement | Status |
|-----------|------------|--------|
| **I. IaC-First** | All infrastructure in Terraform; validate code quality | ✅ Plan includes terraform validate/fmt; no Portal ops |
| **II. State Management** | Remote encrypted state; versioning; per-environment isolation | ✅ Plan includes Azure Storage backend config |
| **III. Minimal Core** | Only diagram resources; no extras | ✅ Plan covers 4 modules (networking, compute, bastion, storage) |
| **IV. Security-by-Default** | NSG rules, HTTPS-only, RBAC, encryption at rest | ✅ Plan includes NSG defaults, HTTPS storage, managed identity |
| **V. Modular Structure** | Organized modules with clear I/O | ✅ Plan defines 4 modules with variable/output contracts |
| **VI. Tagging & Cost** | Mandatory tags on all resources | ✅ Plan enforces Environment, Project, CostCenter, ManagedBy |

**Gate Status**: ✅ **PASS** - All principles addressed in implementation plan

---

## Project Structure

### Documentation (this feature)

```text
specs/1-terraform-azure-iac/
├── spec.md                      # Feature specification (completed)
├── plan.md                       # This file (Phase 1 planning)
├── research.md                   # Phase 0: Best practices, patterns, decisions (TO DO)
├── data-model.md                # Phase 1: Entity relationships, architecture (TO DO)
├── quickstart.md                # Phase 1: Getting started guide (TO DO)
├── contracts/                    # Phase 1: Configuration and output contracts (TO DO)
│   ├── terraform-vars.schema.md  # Variable input contract
│   ├── terraform-outputs.schema.md # Output contract
│   └── module-interface.md       # Module I/O specification
└── checklists/
    └── requirements.md          # Quality validation (completed)
```

### Source Code (repository root)

```text
terraform/
├── main.tf                      # Root module orchestration (50 lines)
├── variables.tf                 # Root-level inputs (100 lines)
├── outputs.tf                   # Root-level outputs (80 lines)
├── locals.tf                    # Common locals, tags (30 lines)
├── terraform.tfvars             # Variable values (environment-specific)
├── backend.tf                   # State backend configuration
├── versions.tf                  # Provider versions, requirements
│
├── modules/
│   ├── networking/              # Virtual network, subnets, NSGs, NAT Gateway
│   │   ├── main.tf             # Resource definitions (120 lines)
│   │   ├── variables.tf        # Module inputs (80 lines)
│   │   ├── outputs.tf          # Module outputs (60 lines)
│   │   └── locals.tf           # NSG rules, tag defaults (40 lines)
│   │
│   ├── compute/                # VM, disks, NICs, managed identity
│   │   ├── main.tf             # Resource definitions (150 lines)
│   │   ├── variables.tf        # Module inputs (90 lines)
│   │   ├── outputs.tf          # Module outputs (50 lines)
│   │   └── locals.tf           # VM sizing, OS selection (30 lines)
│   │
│   ├── bastion/                # Bastion subnet, host, NSG
│   │   ├── main.tf             # Resource definitions (100 lines)
│   │   ├── variables.tf        # Module inputs (70 lines)
│   │   ├── outputs.tf          # Module outputs (30 lines)
│   │   └── locals.tf           # Bastion config (20 lines)
│   │
│   └── storage/                # Storage accounts for diagnostics and logs
│       ├── main.tf             # Resource definitions (90 lines)
│       ├── variables.tf        # Module inputs (70 lines)
│       ├── outputs.tf          # Module outputs (40 lines)
│       └── locals.tf           # Storage naming, defaults (20 lines)
│
├── environments/               # Environment-specific configuration
│   ├── dev/
│   │   ├── terraform.tfvars    # Dev environment variables
│   │   └── backend-config.hcl  # Dev state backend
│   ├── staging/
│   │   ├── terraform.tfvars
│   │   └── backend-config.hcl
│   └── prod/
│       ├── terraform.tfvars
│       └── backend-config.hcl
│
└── scripts/                    # Helper scripts
    ├── init-state-backend.sh   # Initialize Azure Storage for state
    ├── validate.sh             # Run terraform validate/format checks
    └── plan-check.sh           # Run terraform plan and verify
```

**Structure Decision**: Selected a modular, environment-aware structure that:
1. Separates infrastructure code from environment configuration (`modules/` vs `environments/`)
2. Enables independent testing of each module (`networking`, `compute`, `bastion`, `storage`)
3. Supports multi-environment deployments (dev/staging/prod) via separate tfvars files
4. Follows Terraform best practices from HashiCorp and Azure community
5. Aligns with Constitution Principle V (modular structure) and II (per-environment state isolation)

---

## Implementation Phases

### Phase 0: Research & Best Practices (Week 1)
**Deliverable**: `research.md`
- Terraform 1.x best practices for Azure
- Azure Verified Modules (AVM) availability and patterns
- State backend configuration (Azure Storage with encryption/locking)
- Module design patterns (inputs, outputs, sensible defaults)
- Naming conventions for globally unique resources (storage accounts)
- RBAC and managed identity patterns for Azure authentication
- Cost optimization strategies (Standard vs Premium, region selection)

**Output**: research.md with decisions and alternatives considered

### Phase 1: Design & Contracts (Week 1-2)
**Deliverables**: `data-model.md`, `contracts/`, `quickstart.md`

1. **Data Model** (`data-model.md`):
   - Entity definitions: VNet, Subnet, NSG, NIC, VM, Disks, Bastion, Storage, Tags
   - Relationships and dependencies (VNet contains Subnets, Subnet has NSG, VM uses NIC, etc.)
   - State transitions (creation → configuration → tagging → destruction)
   - Validation rules (IP CIDR ranges, naming conventions, tag requirements)

2. **Configuration Contracts** (`contracts/`):
   - `terraform-vars.schema.md`: Input variables for each module (type, description, validation, defaults)
   - `terraform-outputs.schema.md`: Output values exposing resource IDs, connection strings, endpoints
   - `module-interface.md`: Module dependency graph and inter-module communication

3. **Quickstart** (`quickstart.md`):
   - Prerequisites (Azure subscription, service principal, Terraform install)
   - Step-by-step initialization (backend setup, workspace creation, plan/apply)
   - Common commands (validate, plan, apply, destroy)
   - Troubleshooting guide for typical issues

### Phase 2: Implementation (Weeks 2-3)
**Deliverables**: Terraform source code in `terraform/` directory

1. **Infrastructure Code** (foundation - 800-1000 lines total):
   - `versions.tf`: Terraform and provider requirements
   - `backend.tf`: Azure Storage state backend configuration
   - `main.tf`: Root module instantiation of 4 sub-modules
   - `variables.tf`: Input variables with comprehensive descriptions
   - `outputs.tf`: Output definitions for downstream reference
   - `locals.tf`: Common tags, naming conventions

2. **Networking Module** (120-180 lines):
   - Virtual Network with configurable address space
   - Primary subnet with configurable CIDR
   - Bastion subnet (auto-named "AzureBastionSubnet" per Azure requirement)
   - Two Network Security Groups (primary + bastion-specific)
   - NAT Gateway for outbound connectivity
   - Outputs: VNet ID, subnet IDs, NSG IDs

3. **Compute Module** (150-200 lines):
   - Virtual Machine with configurable size (default: Standard_B2s)
   - Network Interface attached to primary subnet
   - OS Disk (configurable size, tier)
   - Two Data Disks (Data1, Data2)
   - System-assigned Managed Identity for Azure service auth
   - Resource groups and tagging
   - Outputs: VM ID, private IP, public IP (if applicable), disk IDs

4. **Bastion Module** (100-140 lines):
   - Bastion Subnet (exact name: "AzureBastionSubnet")
   - Azure Bastion host (Standard SKU)
   - Bastion NSG with HTTPS inbound, controlled outbound
   - Resource tagging per Constitution
   - Outputs: Bastion resource ID, subnet ID

5. **Storage Module** (90-130 lines):
   - Diagnostic logs storage account (Standard LRS, HTTPS-only)
   - Application logs storage account (Standard LRS, HTTPS-only)
   - Encryption at rest enabled
   - Access key outputs (non-sensitive connection strings)
   - Resource tagging per Constitution
   - Outputs: Storage account names, connection strings, endpoints

### Phase 3: Validation & Documentation (Week 3)
**Deliverables**: Tested infrastructure, documentation

1. **Code Quality**:
   - `terraform validate` passes zero errors
   - `terraform fmt` passes zero violations
   - Code review against Constitution principles
   - Security audit (no hardcoded secrets, RBAC validation)

2. **Testing**:
   - `terraform plan` against dev environment (review resource count and names)
   - `terraform apply` to dev environment (verify all resources create successfully)
   - Integration testing (VM reachable via Bastion, storage accessible, tags present)
   - `terraform destroy` validates clean resource removal

3. **Documentation**:
   - README.md with architecture overview, module descriptions, usage examples
   - VARIABLES.md documenting all input variables with examples
   - OUTPUTS.md documenting all output values
   - TROUBLESHOOTING.md with common issues and solutions

---

## Complexity Tracking

*No Constitution violations identified. All design decisions support and enhance principle compliance.*

| Design Decision | Alignment | Rationale |
|-----------------|-----------|-----------|
| 4 modules (networking, compute, bastion, storage) | Principle V (Modular) | Enables independent testing, clear responsibility boundaries, reusability across projects |
| Remote state in Azure Storage | Principle II (State Management) | Prevents state conflicts, enables team collaboration, encryption and locking required by principle |
| Mandatory tags on all resources | Principle VI (Tagging & Cost) | Enables cost allocation, compliance audits, lifecycle management |
| No manual Portal operations | Principle I (IaC-First) | All infrastructure defined in code, enables drift detection, reproducibility |
| HTTPS-only storage, NSG defaults to deny | Principle IV (Security) | Reduces attack surface, enforces principle of least privilege |

---

## Dependencies & External References

### Azure Resources
- **Azure Storage Account** (for Terraform state backend)
- **Azure Service Principal** (for authentication to Azure)
- **Azure Resource Group** (container for all resources)
- **Azure Virtual Network, Compute, Bastion, Storage** (target resources)

### Terraform Ecosystem
- **azurerm provider** (Microsoft.Azure resource manager)
- **terraform-docs** (generate module documentation)
- **tflint** (Terraform code linting)
- **pre-commit hooks** (automate validate/format checks)

### Documentation
- [Terraform Azure Provider Docs](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
- [Azure Verified Modules](https://github.com/Azure/terraform-azurerm-avm-res-*) (reference implementations)
- [Microsoft Azure Architecture Center](https://learn.microsoft.com/en-us/azure/architecture/)
- [Terraform Best Practices](https://www.terraform.io/docs/cloud/guides)

---

## Risk Assessment

| Risk | Impact | Mitigation |
|------|--------|-----------|
| Storage account name collisions (globally unique in Azure) | High | Use random suffix generator, validate naming uniqueness pre-deployment |
| Azure region availability variations | Medium | Document region-specific limitations, use variables for region selection |
| Service principal permission issues | High | Pre-validate RBAC permissions, fail with actionable error messages |
| State file security (contains secrets) | High | Encryption at rest + in transit, access control, never commit to git |
| Terraform version compatibility | Medium | Pin provider versions, test with minimum supported version |
| Resource creation timeout (VMs, etc.) | Low | Increase timeouts in module configs, async resource creation patterns |

---

## Success Metrics (Phase Completion)

### Phase 0 Complete When:
- [ ] `research.md` documents Azure/Terraform best practices, AVM patterns, design decisions
- [ ] All NEEDS CLARIFICATION items from spec resolved
- [ ] Constitution compliance confirmed for all design decisions

### Phase 1 Complete When:
- [ ] `data-model.md` defines all 12 entities (VNet, Subnets, NSGs, VM, Disks, NIC, Bastion, Storage, Tags, etc.)
- [ ] `contracts/terraform-vars.schema.md` documents all input variables with types, validations, defaults
- [ ] `contracts/terraform-outputs.schema.md` documents all output values
- [ ] `quickstart.md` provides end-to-end getting started instructions
- [ ] Module interface and dependency graph documented

### Phase 2 Complete When:
- [ ] 4 modules implemented with 100-200 lines each
- [ ] Root module orchestrates all 4 sub-modules
- [ ] `terraform validate` passes zero errors for all modules
- [ ] `terraform fmt` confirms all files properly formatted
- [ ] All variables have descriptions, types, and sensible defaults
- [ ] All outputs documented with descriptions
- [ ] No hardcoded values or secrets in code

### Phase 3 Complete When:
- [ ] `terraform plan` generates expected 10-15 resources
- [ ] `terraform apply` successfully deploys to dev environment
- [ ] All resources created with correct tags and settings
- [ ] VM reachable via Bastion (browser-based access verified)
- [ ] Storage accounts enforce HTTPS-only
- [ ] `terraform destroy` cleanly removes all resources
- [ ] Code quality review passes against Constitution
- [ ] README, VARIABLES, OUTPUTS, TROUBLESHOOTING documentation complete
- [ ] All acceptance scenarios from spec pass

---

## Next Steps

1. **Execute Phase 0**: Run research on Azure/Terraform best practices, compile findings into `research.md`
2. **Execute Phase 1**: Generate data model, contracts, and quickstart guide
3. **Proceed with `/speckit.tasks`**: Generate task breakdown for implementation sprints
4. **Begin implementation**: Develop Terraform modules in Phase 2
5. **Validate**: Run Phase 3 testing and documentation

