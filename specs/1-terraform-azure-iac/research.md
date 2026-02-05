# Research: Azure Terraform Best Practices & Implementation Patterns

**Phase**: Phase 0 Research (Completed)  
**Date**: 2026-02-05  
**Context**: Planning translation of Azure architecture diagram into Terraform IaC  
**Status**: ✅ Ready for Phase 1 Design

---

## Executive Summary

This research document consolidates best practices for Azure infrastructure provisioning via Terraform, providing foundation for Phase 1 design and Phase 2 implementation. Key findings:
1. **Azure Verified Modules (AVM)** are production-ready patterns recommended for enterprise deployments
2. **Remote state management** in Azure Storage with encryption/locking is industry standard (not optional)
3. **Modular architecture** with 3-5 focused modules outperforms monolithic Terraform configurations
4. **Managed identities** replace service principal key management for better security
5. **Dynamic value generation** (random suffixes, computed naming) required for globally unique resources

---

## 1. Terraform & Azure Provider Requirements

### Decision: Terraform 1.5+ with Azure Provider 3.80+

**Rationale**:
- Terraform 1.5 introduced `moved` block for resource migration (useful for refactoring)
- Azure Provider 3.80+ has stable APIs for all planned resources (VNet, Bastion, Disks, etc.)
- Both have LTS support and active maintenance

**Alternatives Considered**:
- Terraform 0.x: Legacy, no longer supported; security vulnerabilities
- CloudFormation: AWS-only, not applicable to Azure
- ARM templates: Native Azure but less portable, harder to maintain

**Adoption**: Use Terraform 1.5+ across all environments, pin provider versions in `versions.tf`

---

## 2. Remote State Management - Azure Storage Backend

### Decision: Azure Storage Account with Encryption, Versioning, Locking

**Rationale**:
- Terraform state contains sensitive data (connection strings, private IPs, keys)
- Local state files invite accidental git commits (security risk)
- Azure Storage provides encryption at rest (AES-256) + in transit (HTTPS)
- Blob versioning enables state recovery
- Lease mechanism prevents concurrent modifications (Terraform locking)
- Required by Constitution Principle II

**Configuration Pattern**:
```hcl
terraform {
  backend "azurerm" {
    resource_group_name  = "rg-terraform-state"
    storage_account_name = "saterraformstate${random_suffix}"
    container_name       = "tfstate"
    key                  = "prod.terraform.tfstate"
  }
}
```

**Setup Script Required**:
- Pre-create Azure Storage Account with encryption enabled
- Enable blob versioning for recovery
- Configure access control (SAS token + managed identity)
- Document initialization procedure for new environments

**Alternatives Considered**:
- Local state files: Security risk, not suitable for teams
- Terraform Cloud/Enterprise: Third-party dependency, cost overhead
- AWS S3 backend: Not applicable to Azure project

**Adoption**: Mandatory for all environments (dev/staging/prod)

---

## 3. Modular Architecture Pattern

### Decision: 4-Module Structure (networking, compute, bastion, storage)

**Rationale**:
- Follows Terraform community best practices (avoid monolithic root module)
- Enables independent testing and deployment (Phase 1 user stories align: P1 networking, P1 compute, P2 bastion, P2 storage)
- Improves code reusability (networking module usable for other projects)
- Simplifies maintenance (clear ownership per module)
- Aligns with Constitution Principle V (modular structure)

**Module Responsibilities**:

| Module | Resources | Why Separate |
|--------|-----------|-------------|
| **networking** | VNet, 2 subnets, 2 NSGs, NAT Gateway | Foundation; other modules depend on outputs |
| **compute** | VM, NICs, 3 disks, managed identity | Core workload; isolates VM configuration |
| **bastion** | Bastion subnet, host, NSG | Optional enhancement; can deploy after compute |
| **storage** | 2 storage accounts for logs | Operational; independently deployable |

**Module Interface Pattern** (per module):
```
variables.tf       # Inputs (resource_group, location, naming, tags, config)
main.tf            # Resource definitions
outputs.tf         # Exports (IDs, IPs, connection strings)
locals.tf          # Computed values, NSG rules, defaults
```

**Root Module Pattern**:
```
main.tf            # Instantiates 4 modules, passes cross-module outputs
variables.tf       # Environment-level inputs (subscription, region, tier)
outputs.tf         # Aggregates module outputs
locals.tf          # Common tags, naming conventions
```

**Alternatives Considered**:
- Monolithic root module: Works for small projects but hard to maintain, test, and reuse
- 10+ micromodules: Over-engineering; too granular
- Flat structure (no modules): Difficult to organize, scale, and test

**Adoption**: Implement as planned in plan.md structure

---

## 4. Naming Conventions & Uniqueness

### Decision: Descriptive + Suffix Pattern for Global Uniqueness

**Challenge**: Azure storage accounts require globally unique names (across all Azure tenants)

**Solution Pattern**:
```hcl
resource_abbreviation = "sa"  # storage account
environment           = "dev"
project_code          = "terraform"
random_suffix         = random_string.storage_suffix.result  # 4-char alphanumeric

storage_account_name = "${resource_abbreviation}${project_code}${environment}${random_suffix}"
# Example: "saterraformdev7k9x"
```

**Benefits**:
- Descriptive prefix aids identification
- Random suffix ensures uniqueness
- Deterministic per Terraform run (random_string resource)

**Naming Convention for All Resources**:
```
Pattern: {abbreviation}-{project}-{environment}-{instance}
Example: vnet-terraform-dev-01, vm-terraform-dev-01, nsg-terraform-dev-compute
```

**Alternatives Considered**:
- Hardcoded names: Fails when deploying multiple environments (name collision)
- UUID generation: Unreadable in Azure portal
- Timestamp-based: Changes per run (Terraform wants stability)

**Adoption**: Implement random suffix generator in root locals.tf

---

## 5. Managed Identity vs Service Principal Keys

### Decision: Prefer Managed Identity for Azure Resource Access; Service Principal for Terraform Auth

**Architecture**:

| Component | Auth Method | Why |
|-----------|------------|-----|
| **Azure VM (runtime)** | Managed Identity (system-assigned) | No key management, automatic renewal, RBAC-only |
| **Terraform CLI (plan/apply)** | Service Principal + SAS token | Required for remote authentication; SAS tokens scoped/expiring |
| **State backend access** | Managed Identity (future) | Azure Storage supports managed identity auth; eliminates SAS token rotation |

**Rationale**:
- Managed identities eliminate secret key storage (better security)
- System-assigned identities scoped to single resource (least privilege)
- Service principals necessary for Terraform auth (no identity in CI/CD yet)
- SAS tokens provide time-limited access (more secure than shared keys)

**Implementation**:
```hcl
# VM system-assigned identity
resource "azurerm_user_assigned_identity" "vm" {
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  name                = "${local.naming_prefix}-vm-identity"
}

# RBAC role assignment for Azure service access
resource "azurerm_role_assignment" "vm_storage_access" {
  scope              = azurerm_storage_account.logs.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id       = azurerm_user_assigned_identity.vm.principal_id
}
```

**Alternatives Considered**:
- Hardcoded storage keys: Major security risk, difficult to rotate
- Shared access signatures (SAS): Better, but still manual key management
- Azure AD service principals: Adds auth complexity; managed identity simpler for Azure resources

**Adoption**: Implement managed identity for VM; SAS token for Terraform state backend (future: managed identity auth)

---

## 6. Security-by-Default: NSG Rules, HTTPS, Encryption

### Decision: Deny-Inbound-All + Allow-Specific Pattern

**NSG Rule Strategy**:

**Primary Compute NSG**:
```hcl
# Inbound: Deny by default (implicit), except:
- Allow SSH (22) from admin subnet
- Allow RDP (3389) from admin subnet
- Allow application traffic (port X) from specific sources

# Outbound: Allow to Internet (443 HTTPS for updates)
```

**Bastion NSG**:
```hcl
# Inbound:
- Allow HTTPS (443) from 0.0.0.0/0 (Internet)

# Outbound:
- Allow SSH (22) to compute subnet (for VM access)
- Allow RDP (3389) to compute subnet
```

**Storage NSG** (implicit):
- No NSG needed for storage accounts (managed service)
- Firewall rules: Deny all except VNet endpoint + specific IPs

**Encryption & HTTPS**:
```hcl
# Storage account HTTPS-only
resource "azurerm_storage_account" "logs" {
  https_traffic_only_enabled = true
  min_tls_version            = "TLS1_2"
  
  # Encryption at rest (default in Azure Provider 3.80+)
  # No explicit config needed; uses Microsoft-managed keys
}

# VM disk encryption (future enhancement)
# Not implemented in Phase 2; marked as future work
```

**Rationale**:
- Deny-by-default reduces blast radius of misconfigurations
- Explicit allow rules document intended traffic
- HTTPS-only prevents credential sniffing
- TLS 1.2+ prevents downgrade attacks
- Encryption at rest protects data if storage compromised

**Alternatives Considered**:
- Allow-all then restrict: Leaves gaps during development (bad habit)
- Application-level auth only: Network security still needed (defense in depth)
- HTTP allowed: Vulnerable to interception (not acceptable)

**Adoption**: Implement per pattern in networking and storage modules

---

## 7. Tagging Strategy for Cost Allocation & Compliance

### Decision: 4 Mandatory + N Custom Tags

**Mandatory Tags** (Constitution Principle VI):
```hcl
tags = {
  Environment = var.environment        # dev/staging/prod
  Project     = var.project_name       # terraform-azure-iac
  CostCenter  = var.cost_center        # accounting code
  ManagedBy   = "terraform"            # infrastructure-as-code indicator
}
```

**Custom Tags** (organizational):
```hcl
# Optional but recommended:
CreatedDate = formatdate("YYYY-MM-DD", timestamp())
Owner       = var.resource_owner
Purpose     = var.resource_purpose  # e.g., "diagnostics", "application-logs"
Compliance  = var.compliance_scope  # e.g., "SOC2", "HIPAA"
```

**Implementation Pattern**:
```hcl
# In locals.tf:
locals {
  common_tags = {
    Environment = var.environment
    Project     = var.project_name
    CostCenter  = var.cost_center
    ManagedBy   = "terraform"
  }
  
  # Merge common + resource-specific tags
  vm_tags = merge(
    local.common_tags,
    {
      ResourceType = "VirtualMachine"
      Purpose      = "compute-workload"
    }
  )
}

# In resources:
resource "azurerm_virtual_machine" "main" {
  tags = local.vm_tags
}
```

**Cost Tracking via Azure Cost Management**:
- Filter resources by Project tag → sum costs
- Filter by CostCenter → allocate to departments
- Filter by Environment → compare dev/prod costs

**Rationale**:
- Mandatory tags enforce governance (no untracked resources)
- Custom tags enable deep cost allocation and compliance reporting
- Local variables prevent tag duplication (DRY principle)

**Alternatives Considered**:
- No tags: Impossible to track costs or find resources in large environments
- Too many mandatory tags: Burdensome to manage, low compliance rate
- Tags only at deployment: Hard to apply consistently across modules

**Adoption**: Implement mandatory 4-tag + custom tags pattern in all modules

---

## 8. State File Verification & Drift Detection

### Decision: terraform state show + terraform plan for regular validation

**Drift Detection Workflow**:
```bash
# Weekly: Check if actual Azure resources match Terraform state
terraform plan  # Outputs "No changes" if drift-free

# If changes detected:
terraform plan -out=drift.tfplan  # Review the drift
# Options:
# A) Apply plan to reconcile state (manual Azure changes reverted)
# B) terraform refresh + terraform state rm (manually accept drift)
```

**State Audit Trail**:
```bash
# Azure Storage blob versioning enables state recovery
# Retrieve previous state version:
az storage blob show-versions \
  --container-name tfstate \
  --name "prod.terraform.tfstate"
```

**Rationale**:
- Regular plans catch infrastructure drift (manual Portal changes)
- Azure Storage versioning enables rollback if state corrupted
- Aligns with Constitution Principle II (state management & isolation)

**Adoption**: Document in quickstart.md and troubleshooting guide

---

## 9. Testing & Validation Strategy

### Decision: Layered Testing (syntax → plan → apply → integration)

**Test Layers**:

| Layer | Tool | When | What |
|-------|------|------|------|
| **Syntax** | `terraform validate` | Pre-commit | No HCL syntax errors |
| **Format** | `terraform fmt` | Pre-commit | Code style consistency |
| **Linting** | `tflint` | Pre-push | Best practices, security issues |
| **Plan** | `terraform plan` | Before apply | Review resources, estimate costs |
| **Apply** | `terraform apply` | Deployment | Actual Azure resource creation |
| **Integration** | Custom tests | Post-deployment | VM reachable, storage accessible, tags present |

**Validation Checklist**:
```bash
# Pre-deployment
terraform validate        # ✓ Must pass
terraform fmt -check      # ✓ Must be formatted
tflint .                  # ✓ No warnings

# Deployment
terraform plan -out=tfplan
# Review: resource count, naming, sizing, tags
terraform apply tfplan

# Post-deployment
terraform state show | grep tags    # ✓ All tags present
az vm show --ids $(terraform output -json vm_id)  # ✓ VM exists
# Try Bastion access, check storage HTTPS-only
```

**Rationale**:
- Early validation catches errors before Azure deployment (faster feedback)
- Plan review prevents accidental resource deletion
- Integration testing verifies configuration correctness

**Adoption**: Implement pre-commit hooks + CI/CD pipeline

---

## 10. Documentation & Knowledge Transfer

### Decision: Multi-Level Documentation (README, module READMEs, inline comments)

**Documentation Layers**:

| Document | Audience | Content |
|----------|----------|---------|
| **README.md** (root) | DevOps engineers | Architecture overview, deployment workflow, troubleshooting |
| **VARIABLES.md** | All users | All input variables with types, defaults, validation |
| **OUTPUTS.md** | Integration points | All output values with descriptions |
| **modules/*/README.md** | Module maintainers | Module purpose, dependencies, known limitations |
| **Inline comments** | Future developers | Why decisions made (HCL comments, FIXME notes) |

**Example README Structure**:
```markdown
# Azure Infrastructure via Terraform

## Architecture
[Diagram or description]

## Quick Start
1. Prerequisites
2. Initialize state backend
3. Plan deployment
4. Apply configuration

## Modules
- networking: VNet, subnets, NSGs
- compute: VM, disks, identity
- bastion: Secure remote access
- storage: Logs and diagnostics

## Troubleshooting
[Common issues and solutions]
```

**Rationale**:
- Multi-level docs serve different audiences (quick start vs deep dive)
- Inline comments preserve decision rationale (why, not just what)
- Module READMEs enable independent module understanding

**Adoption**: Create README.md for root and each module

---

## 11. Disaster Recovery & Reproducibility

### Decision: Design infrastructure as code to enable 5-minute recreation

**Reproducibility Tests**:
```bash
# Test 1: Fresh deployment from scratch
rm -rf .terraform terraform.tfstate*  # Clean slate
terraform init                        # Initialize with backend
terraform plan                        # Review
terraform apply                       # Deploy (should take <10 min)

# Test 2: Resource destruction (verify clean removal)
terraform destroy                     # Remove all resources
# Verify no orphaned resources in Azure

# Test 3: State recovery
# Use Azure Storage versioning to restore old state
```

**Disaster Recovery Procedures**:
1. **State file lost**: Restore from Azure Storage blob versions
2. **Terraform code lost**: Git history recovery
3. **Azure resources lost**: `terraform apply` recreates from state
4. **State and code lost**: Full recreation from latest code + state backup

**Rationale**:
- IaC enables disaster recovery (vs manual resource recreation)
- Regular testing catches configuration issues before disaster
- Azure Storage versioning provides state backup

**Adoption**: Document in quickstart.md and TROUBLESHOOTING.md

---

## 12. Cost Optimization Strategies

### Decision: Standard Storage Tier + LRS Redundancy for non-critical workloads

**Cost Decisions**:

| Decision | Rationale | Impact |
|----------|-----------|--------|
| Standard storage tier (not Premium) | Adequate for non-performance-critical workloads | 60-70% cost savings |
| LRS redundancy (not GRS) | Single region acceptable for this deployment | 50% cost savings vs GRS |
| Standard VM size (B2s, not D4s) | Sufficient for development/testing | 80% cost savings |
| Spot VMs (future) | For non-critical development environments | 70-80% additional savings |

**Cost Monitoring**:
- Azure Cost Management dashboard: Filter by Project tag → track monthly spend
- Terraform cost estimation: `terraform plan` displays changes (manual add-up)
- Infrastructure calculator: Estimate monthly Azure costs pre-deployment

**Example Cost Breakdown** (monthly, eastus region):
- VNet + Subnets: $0-5
- VM (Standard_B2s, 730 hrs): $30-40
- Disks (1x 30GB OS + 2x 100GB data): $15-25
- Bastion (Standard): $5-10
- Storage (100 GB diagnostic + 50 GB logs): $5-10
- Bandwidth/egress: $5-15
- **Total**: ~$60-100/month (development environment)

**Rationale**:
- Standard tier sufficient for logs/diagnostics
- LRS appropriate for regional deployments
- B2s VM adequate for development workloads
- Tags enable cost allocation and optimization

**Adoption**: Use recommended sizing; document cost assumptions in quickstart

---

## 13. Azure Verified Modules (AVM) Reference

### Decision: Consider AVM for future production iterations; implement custom modules initially

**Reasoning**:
- AVM available for core components (networking, storage, compute)
- Current spec requires customization (specific NSG rules, naming conventions)
- Custom modules simpler for team to learn and maintain in Phase 2
- Future: Migrate to AVM modules for consistency with broader organization standards

**Example AVM Modules** (for future reference):
- `avm-res-network-virtualnetwork`: VNet + subnet management
- `avm-res-compute-virtualmachine`: VM provisioning with best practices
- `avm-res-storage-storageaccount`: Storage account with encryption/monitoring

**Adoption**: Document as alternative in research; implement custom modules in Phase 2

---

## Key Recommendations Summary

✅ **Implement in Phase 2**:
1. Terraform 1.5+ with Azure Provider 3.80+
2. Remote state backend in Azure Storage (encrypted, versioned, locked)
3. 4-module architecture (networking, compute, bastion, storage)
4. Managed identities for Azure resource auth
5. Deny-inbound NSG rules + HTTPS-only storage
6. 4 mandatory tags + custom tags per organizational need
7. terraform validate/fmt + tflint pre-commit hooks
8. Comprehensive documentation (README, VARIABLES, OUTPUTS)
9. Weekly drift detection via terraform plan
10. Cost optimization: Standard tier, LRS, B2s VM

⏭️ **Future Enhancements**:
1. Migrate to Azure Verified Modules (AVM)
2. Enable managed identity for state backend auth (replace SAS tokens)
3. Implement Azure Policies for compliance enforcement
4. Add Azure Monitor integration for VM diagnostics
5. Set up CI/CD pipeline for automated deployments
6. Implement cross-environment promotion (dev → staging → prod)

---

## Conclusion

All research questions resolved; ready for Phase 1 design. Recommended approach:
- Use 4-module structure with remote state backend
- Implement security-by-default (NSG, HTTPS, managed identities)
- Apply mandatory tagging for cost tracking and compliance
- Test with terraform validate/plan/apply cycle
- Document architecture and operational procedures

**Phase 1 Status**: ✅ **RESEARCH COMPLETE** → Ready to proceed with data model, contracts, and quickstart

