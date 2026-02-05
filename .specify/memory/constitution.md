# Azure Static Website Infrastructure Constitution

<!-- Sync Impact Report: v1.0.0 (Initial) | Defined 6 principles for Terraform-based static website on Azure | No breaking changes | All templates reviewed -->

## Core Principles

### I. Infrastructure-as-Code First

Every infrastructure component MUST be defined in Terraform configuration files. Manual Azure Portal operations are forbidden except for initial Azure subscription setup. All configurations must be version-controlled, reproducible, and peer-reviewed before deployment.

**Rationale**: Ensures infrastructure is auditable, repeatable, and consistent across all environments. Enables disaster recovery and infrastructure drift detection.

### II. State Management & Isolation

Terraform state files MUST be stored remotely in Azure Storage Account with versioning and access control enabled. State files MUST be encrypted at rest. Development, staging, and production environments MUST use separate state files and Azure subscriptions/resource groups. No local state files in version control.

**Rationale**: Prevents state conflicts, enables team collaboration, protects sensitive data (connection strings, keys), and provides audit trails.

### III. Minimal Core Infrastructure

Deploy only essential Azure resources required for static website hosting: Azure Storage Account with Static Website enabled, optionally Azure CDN for distribution, and Azure DNS for custom domains. No unnecessary resources (databases, app services, containers) unless explicitly required and documented.

**Rationale**: Reduces complexity, minimizes costs, and maintains operational simplicity. Aligns with YAGNI principle.

### IV. Security-by-Default

All resources MUST enforce: Storage Account public access disabled except for Static Website, HTTPS-only for custom domains via CDN, role-based access control (RBAC) for all identities, and encryption at rest. Secrets (storage account keys, CDN tokens) MUST NOT appear in code or state files—use Azure Key Vault references or managed identities.

**Rationale**: Protects customer data, prevents unauthorized access, meets industry compliance standards, and reduces breach surface.

### V. Modular Terraform Structure

Terraform configurations MUST be organized into logical modules: `storage` (storage account + static website setup), `cdn` (CDN endpoint + rules), `dns` (DNS zone + records), `monitoring` (optional). Each module MUST be independently testable and documented with clear inputs/outputs. Root module orchestrates module composition.

**Rationale**: Improves reusability, maintainability, and enables testing. Facilitates future multi-environment scalability.

### VI. Tagging & Cost Accountability

All resources MUST include mandatory tags: `Environment` (dev/staging/prod), `Project`, `CostCenter`, `ManagedBy` (terraform). Custom tags MAY be added per organizational policy. Tags enable cost tracking, resource auditing, and automated lifecycle management.

**Rationale**: Enables cost analysis, supports compliance audits, and simplifies resource inventory management.

## Deployment & Testing Standards

All Terraform configurations MUST pass `terraform validate` and `terraform fmt` checks. `terraform plan` output MUST be reviewed before `apply`. Deployments to production MUST require explicit approval and use separate Azure service principals with minimal required permissions. Development/staging environments MAY use relaxed approval gates.

## Minimum Infrastructure Requirements

Based on the approved Azure architecture for static website hosting:

- **Azure Storage Account**: Standard tier, LRS redundancy minimum, static website enabled
- **Custom Domain (optional)**: Azure DNS zone for domain management
- **Content Delivery (optional)**: Azure CDN with HTTPS enforcement for global distribution
- **Authentication**: Managed identities or service principals with minimal RBAC roles
- **Monitoring (future)**: Application Insights and Azure Monitor for availability/performance tracking

## Governance

**Amendment Process**: Constitution changes require documented justification, technical review, and team approval. Version MUST increment per semantic versioning (MAJOR: principle removals; MINOR: new principles/resources; PATCH: clarifications).

**Compliance Verification**: All pull requests containing infrastructure changes MUST reference which Core Principles they satisfy. Code reviewers MUST verify Terraform configurations against principles and validate no manual Azure Portal drift exists.

**Runtime Guidance**: See terraform-deployment-guide.md (pending creation) for step-by-step deployment procedures, troubleshooting, and emergency procedures.

**Version**: 1.0.0 | **Ratified**: 2026-02-05 | **Last Amended**: 2026-02-05
