# Tasks: Translate Azure Architecture Diagram into Terraform IaC

**Input**: Design documents from `/specs/1-terraform-azure-iac/`  
**Prerequisites**: plan.md ✅, spec.md ✅, research.md ✅, data-model.md ✅, contracts/module-interface.md ✅

**Organization**: Tasks are grouped by **Phase** (Setup → Foundational → User Stories 1-5) enabling independent implementation and testing.

**Execution Model**:
- Setup & Foundational phases MUST complete before User Stories begin
- User Stories can proceed in parallel once Foundational tasks finish
- All [P] tasks within a phase can run in parallel (different files, no dependencies)
- Estimated delivery: 3-4 weeks with 2-3 developers

---

## Format Reference: `- [ ] [ID] [P?] [Story?] Description with file paths`

- **[P]**: Task can run in parallel (different files, no inter-task dependencies)
- **[Story]**: User story label (US1, US2, US3, US4, US5 for implementation phases)
- **File paths**: All terraform files relative to `terraform/` directory

---

## Phase 1: Setup (Shared Infrastructure & Project Initialization)

**Purpose**: Create project structure, initialize git, configure tools  
**Duration**: 1-2 days | **Blockers**: None | **Parallel**: YES (most tasks marked [P])

- [x] T001 Create Terraform project directory structure per plan.md in `terraform/` with modules/ and environments/ subdirectories
- [x] T002 [P] Create root `terraform/versions.tf` with Terraform 1.5+ requirement and Azure Provider 3.80+ pinning
- [x] T003 [P] Create `terraform/.gitignore` excluding state files, .terraform, .tfvars with secrets, *.tfstate*, crash.log
- [ ] T004 [P] Initialize git hooks for pre-commit: terraform validate, terraform fmt, tflint checks
- [x] T005 [P] Create module directories: `terraform/modules/networking/`, `terraform/modules/compute/`, `terraform/modules/bastion/`, `terraform/modules/storage/`
- [x] T006 [P] Create environments directories: `terraform/environments/dev/`, `terraform/environments/staging/`, `terraform/environments/prod/`
- [x] T007 Create `terraform/scripts/validate.sh` for terraform validate + fmt + tflint checks
- [x] T008 [P] Create `terraform/scripts/init-state-backend.sh` for Azure Storage state backend initialization
- [x] T009 Create `terraform/README.md` with project overview, architecture diagram link, quick start reference
- [x] T010 Create `terraform/VARIABLES.md` template (will be filled during module development)
- [x] T011 Create `terraform/OUTPUTS.md` template (will be filled during module development)
- [x] T012 [P] Create `terraform/locals.tf` stub with common_tags, naming_prefix variables for future use

**Checkpoint**: Project structure ready; all files in place for module development

---

## Phase 2: Foundational (Terraform Core & Backend Configuration)

**Purpose**: Set up state backend, provider configuration, root module orchestration  
**Duration**: 2-3 days | **Blockers**: None | **Depends on**: Phase 1 completion  
**Parallel**: YES (backend and root module work can overlap)

### Backend Configuration (State Management)

- [x] T013 Create `terraform/backend.tf` with azurerm backend configuration for Azure Storage state storage
- [x] T014 [P] Create `terraform/backend-config.hcl` with state backend parameters (resource_group_name, storage_account_name, container_name, key)
- [x] T015 Create `terraform/environments/dev/backend-config.hcl` for dev state file location (dev.terraform.tfstate)
- [x] T016 [P] Create `terraform/environments/staging/backend-config.hcl` for staging state file location (staging.terraform.tfstate)
- [x] T017 [P] Create `terraform/environments/prod/backend-config.hcl` for prod state file location (prod.terraform.tfstate)
- [ ] T018 Document state backend initialization in `terraform/BACKEND-SETUP.md` with step-by-step Azure Storage creation

### Root Module Configuration

- [x] T019 Create `terraform/main.tf` root module calling four sub-modules (networking, compute, bastion, storage) with variable passing
- [x] T020 [P] Create `terraform/variables.tf` with 19 root-level inputs per contracts/module-interface.md (location, environment, project_name, etc.)
- [x] T021 [P] Create `terraform/outputs.tf` with 23 root-level outputs aggregating all module outputs (resource_group_id, vnet_id, vm_id, etc.)
- [x] T022 [P] Create `terraform/locals.tf` with common_tags block and naming conventions (e.g., resource naming pattern)
- [x] T023 Create `terraform/terraform.tfvars` example with sample values for each environment variable

### Provider Configuration

- [x] T024 [P] Create `terraform/providers.tf` configuring azurerm provider with features block and random provider
- [ ] T025 Document Azure authentication methods in `terraform/AUTHENTICATION.md` (Azure CLI, service principal, managed identity)

**Checkpoint**: State backend configured; root module ready to orchestrate sub-modules; foundations for all resources in place

---

## Phase 3: User Story 1 - Provision Core Networking Infrastructure (Priority: P1) 🎯 MVP

**Goal**: Deploy VNet, subnets, NSGs, NAT Gateway - foundational layer for all other resources  
**Independent Test**: `terraform apply -target=module.networking` creates all networking resources; verify VNet, subnets, NSGs exist; `terraform destroy -target=module.networking` cleanly removes all

**Duration**: 3-4 days | **Team Size**: 1-2 developers | **Can Start**: After Phase 2 completion

### Networking Module Implementation

- [x] T026 Create `terraform/modules/networking/main.tf` with azurerm_virtual_network, azurerm_subnet, azurerm_network_security_group resources (~120 lines)
- [x] T027 [P] Create `terraform/modules/networking/variables.tf` with 12 module inputs (vnet_name, vnet_address_space, subnet CIDRs, NSG names, environment, tags)
- [x] T028 [P] Create `terraform/modules/networking/outputs.tf` with 11 outputs (vnet_id, subnet IDs, NSG IDs) per contracts
- [x] T029 [P] Create `terraform/modules/networking/locals.tf` with NSG security rules definitions, deny-inbound-all default rules, allow-specific rules for SSH/RDP

### NSG Rule Implementation

- [x] T030 [P] [US1] Implement Primary NSG rules in `terraform/modules/networking/main.tf`:
  - Deny all inbound (implicit default)
  - Allow SSH (22) from admin subnet
  - Allow RDP (3389) from admin subnet
  - Allow HTTPS (443) outbound to Internet
  - Allow DNS (53) outbound for name resolution
  - Document each rule's purpose

- [x] T031 [P] [US1] Implement Bastion NSG rules in `terraform/modules/networking/main.tf`:
  - Allow HTTPS (443) inbound from 0.0.0.0/0 (Internet)
  - Allow SSH (22) outbound to compute subnet
  - Allow RDP (3389) outbound to compute subnet

### NAT Gateway & Public IP

- [x] T032 [P] [US1] Create azurerm_public_ip for NAT Gateway in `terraform/modules/networking/main.tf` with Standard SKU and Static allocation
- [x] T033 [US1] Create azurerm_nat_gateway in `terraform/modules/networking/main.tf` for outbound connectivity on primary subnet

### Validation & Testing

- [ ] T034 [US1] Run `terraform validate` on networking module (should pass zero errors)
- [ ] T035 [US1] Run `terraform fmt -check` on networking module (should show zero violations)
- [ ] T036 [US1] Run `terraform plan -target=module.networking` from dev environment tfvars (verify 5-7 resources for VNet, subnets, NSGs, NAT)
- [ ] T037 [US1] Run `terraform apply -target=module.networking` to dev environment and verify all resources in Azure
- [ ] T038 [US1] Verify NSG rules using Azure CLI: `az network nsg rule list --resource-group rg-terraform-dev --nsg-name nsg-terraform-dev-compute`
- [ ] T039 [US1] Verify NAT Gateway public IP: `az network public-ip show --resource-group rg-terraform-dev --name pip-nat-gateway-terraform-dev`

**Checkpoint**: Networking foundation complete and tested; compute and bastion can now attach to these subnets

**Parallel Opportunities**: T026-T033 can run in parallel (different rules, resources); different developers can work on NSG rules and NAT Gateway

---

## Phase 4: User Story 2 - Deploy Azure Virtual Machine with Disks (Priority: P1)

**Goal**: Deploy VM with OS disk + 2 data disks + managed identity + NIC in networking from US1  
**Independent Test**: `terraform apply -target=module.compute` creates VM, disks, NIC, managed identity; verify VM reachable and disks attached; `terraform destroy -target=module.compute` removes all compute resources

**Duration**: 3-4 days | **Team Size**: 1-2 developers | **Can Start**: After Phase 2 + Phase 3 networking complete | **Parallel with**: US3, US4, US5

### Compute Module Implementation

- [x] T040 Create `terraform/modules/compute/main.tf` with azurerm_network_interface, azurerm_virtual_machine, azurerm_managed_disk, azurerm_user_assigned_identity resources (~150 lines)
- [x] T041 [P] Create `terraform/modules/compute/variables.tf` with 17 module inputs (vm_name, vm_size, subnet_id, nsg_id, admin credentials, disk sizing, OS image, environment, tags)
- [x] T042 [P] Create `terraform/modules/compute/outputs.tf` with 10 outputs (vm_id, private IP, public IP, disk IDs, managed identity ID/principal_id)
- [x] T043 [P] Create `terraform/modules/compute/locals.tf` with VM sizing defaults, OS image selection logic

### Network Interface & VM Core Resources

- [x] T044 [P] [US2] Create azurerm_network_interface in `terraform/modules/compute/main.tf` attaching to primary subnet from networking module (depends on subnet_id input)
- [x] T045 [P] [US2] Create azurerm_virtual_machine in `terraform/modules/compute/main.tf` with:
  - Configurable size (default: Standard_B2s per research findings)
  - OS profile with admin_username, admin_password (from variables, NOT hardcoded)
  - Storage image reference with publisher/offer/sku/version (default: Ubuntu 20.04 LTS per spec)
  - Document why VM size selection matters for cost

- [x] T046 [P] [US2] Create azurerm_managed_disk for OS disk in `terraform/modules/compute/main.tf` with:
  - Configurable size (default: 30 GB)
  - Storage account type (default: Standard_LRS per research)
  - Encryption at rest (Azure default)
  - Tag with Purpose: os-disk

- [x] T047 [P] [US2] Create 2x azurerm_managed_disk for data disks in `terraform/modules/compute/main.tf`:
  - Data Disk 1: Default 100 GB, Standard_LRS (tagged Purpose: data-disk-1)
  - Data Disk 2: Default 100 GB, Standard_LRS (tagged Purpose: data-disk-2)

### Managed Identity (for Azure Service Access)

- [x] T048 [US2] Create azurerm_user_assigned_identity in `terraform/modules/compute/main.tf` for VM authentication to Azure services (e.g., storage account access)
- [x] T049 [US2] Create azurerm_role_assignment in `terraform/modules/compute/main.tf` granting managed identity Storage Blob Data Contributor role on logs storage account (requires storage_account_id input from root module)

### Tagging & Outputs

- [x] T050 [P] [US2] Apply tags to all compute resources in `terraform/modules/compute/main.tf` including mandatory tags (Environment, Project, CostCenter, ManagedBy) plus custom tags (ResourceType: VirtualMachine, Purpose: compute-workload)
- [x] T051 [US2] Export outputs: vm_id, vm_name, vm_size, vm_private_ip, nic_id, os_disk_id, data_disk_ids list, managed_identity_principal_id (for RBAC assignments in root module)

### Validation & Testing

- [ ] T052 [US2] Run `terraform validate` on compute module (should pass)
- [ ] T053 [US2] Run `terraform fmt -check` on compute module (should show zero violations)
- [ ] T054 [US2] Run `terraform plan -target=module.compute` from dev tfvars (verify 8-10 resources: NIC, VM, OS disk, 2x data disks, managed identity, role assignment)
- [ ] T055 [US2] Run `terraform apply -target=module.compute` to dev environment (5-7 minute wait for VM creation)
- [ ] T056 [US2] Verify VM in Azure: `az vm show --resource-group rg-terraform-dev --name vm-terraform-dev-01 --query "instanceView.statuses"`
- [ ] T057 [US2] Verify disks attached: `az vm disk list --resource-group rg-terraform-dev --vm-name vm-terraform-dev-01`
- [ ] T058 [US2] Verify managed identity: `az vm identity show --resource-group rg-terraform-dev --name vm-terraform-dev-01`
- [ ] T059 [US2] Verify RBAC role assignment: `az role assignment list --scope /subscriptions/.../vm-terraform-dev-01`

**Checkpoint**: Compute workload deployed; networking (US1) + compute (US2) together form MVP; Bastion access (US3) now can be added

**Parallel Opportunities**: T044-T050 can run in parallel; NIC, VM, disks, and identity can be developed concurrently by different team members

---

## Phase 5: User Story 3 - Deploy Azure Bastion for Secure Remote Access (Priority: P2)

**Goal**: Deploy Bastion host in dedicated subnet for browser-based secure VM access  
**Independent Test**: `terraform apply -target=module.bastion` creates Bastion subnet, host, NSG; verify Bastion accessible in portal; test VM access via Bastion console

**Duration**: 2 days | **Team Size**: 1 developer | **Can Start**: After Phase 2 + Phase 3 networking complete | **Parallel with**: US4, US5

### Bastion Module Implementation

- [x] T060 Create `terraform/modules/bastion/main.tf` with azurerm_subnet (AzureBastionSubnet), azurerm_bastion_host, azurerm_public_ip resources (~100 lines)
- [x] T061 [P] Create `terraform/modules/bastion/variables.tf` with 7 module inputs (bastion_name, bastion_sku, bastion_subnet_id, public_ip_name, environment, tags)
- [x] T062 [P] Create `terraform/modules/bastion/outputs.tf` with 5 outputs (bastion_host_id, bastion_public_ip_id, bastion_public_ip_address, bastion_sku)
- [x] T063 [P] Create `terraform/modules/bastion/locals.tf` with Bastion configuration defaults, Azure-specific naming constraints

### Bastion Subnet & Security

- [x] T064 [P] [US3] Create azurerm_subnet named "AzureBastionSubnet" in `terraform/modules/bastion/main.tf`:
  - **CRITICAL**: Subnet name must be exactly "AzureBastionSubnet" (Azure requirement)
  - Address prefix: 10.0.2.0/26 (provides 62 usable addresses, sufficient for Bastion)
  - Attached to VNet from networking module (via vnet_id input)

- [x] T065 [P] [US3] Create azurerm_network_security_group for Bastion NSG in `terraform/modules/bastion/main.tf` with:
  - Rule 1: Allow HTTPS (443) inbound from 0.0.0.0/0 (Internet) - users connect via browser
  - Rule 2: Allow SSH (22) outbound to compute subnet CIDR (e.g., 10.0.1.0/24) - Bastion accesses VMs
  - Rule 3: Allow RDP (3389) outbound to compute subnet CIDR - for Windows VMs
  - Rule 4: Allow HTTPS (443) outbound to Internet - for Azure API calls

### Bastion Host Deployment

- [x] T066 [P] [US3] Create azurerm_public_ip for Bastion host in `terraform/modules/bastion/main.tf`:
  - SKU: Standard (required for Bastion)
  - Allocation: Static
  - Tag with Purpose: bastion-public-ip

- [x] T067 [US3] Create azurerm_bastion_host in `terraform/modules/bastion/main.tf`:
  - SKU: Standard (per spec; Basic alternative for cost-sensitive)
  - Attached to AzureBastionSubnet (depends on T064)
  - Attached to public IP (depends on T066)
  - Document Standard vs Basic SKU trade-offs

### Validation & Testing

- [ ] T068 [US3] Run `terraform validate` on bastion module (should pass)
- [ ] T069 [US3] Run `terraform fmt -check` on bastion module (should show zero violations)
- [ ] T070 [US3] Run `terraform plan -target=module.bastion` from dev tfvars (verify 4 resources: subnet, NSG, public IP, Bastion host)
- [ ] T071 [US3] Run `terraform apply -target=module.bastion` to dev environment (2-5 minute wait for Bastion deployment)
- [ ] T072 [US3] Verify Bastion host in Azure: `az network bastion show --resource-group rg-terraform-dev --name bastion-terraform-dev`
- [ ] T073 [US3] Verify Bastion subnet name: `az network vnet subnet show --resource-group rg-terraform-dev --vnet-name vnet-terraform-dev --name AzureBastionSubnet`
- [ ] T074 [US3] Test Bastion access from Azure portal: Navigate to VM, click Connect → Bastion, enter credentials, verify browser-based access works
- [ ] T075 [US3] Verify NSG rules: `az network nsg rule list --resource-group rg-terraform-dev --nsg-name nsg-terraform-dev-bastion`

**Checkpoint**: Secure remote access enabled; full compute access path available (US1 networking + US2 compute + US3 Bastion)

---

## Phase 6: User Story 4 - Configure Diagnostic and Logs Storage (Priority: P2)

**Goal**: Deploy 2 storage accounts for diagnostics and application logs with HTTPS-only and tagging  
**Independent Test**: `terraform apply -target=module.storage` creates 2 storage accounts; verify HTTPS-only, LRS redundancy, tags present; test container creation and blob storage

**Duration**: 2 days | **Team Size**: 1 developer | **Can Start**: After Phase 2 completion | **Parallel with**: US3, US5

### Storage Module Implementation

- [x] T076 Create `terraform/modules/storage/main.tf` with azurerm_storage_account, azurerm_storage_container resources for diagnostics and logs (~90 lines)
- [x] T077 [P] Create `terraform/modules/storage/variables.tf` with 6 module inputs (storage_account_base_name, account_tier, account_replication_type, environment, tags)
- [x] T078 [P] Create `terraform/modules/storage/outputs.tf` with 8 outputs (storage account IDs, names, endpoints, connection strings)
- [x] T079 [P] Create `terraform/modules/storage/locals.tf` with storage naming patterns using random suffix for global uniqueness

### Diagnostics Storage Account

- [x] T080 [P] [US4] Create azurerm_storage_account for diagnostics in `terraform/modules/storage/main.tf`:
  - Account tier: Standard (per research findings; adequate for logs)
  - Replication type: LRS locally-redundant storage (per spec; cost-optimized)
  - https_traffic_only_enabled: true (security requirement per Constitution Principle IV)
  - min_tls_version: TLS1_2 (prevent downgrade attacks)
  - Name pattern: saterraformdevdiag{random_suffix} (globally unique)
  - Tag with Purpose: diagnostics, for cost tracking

- [x] T081 [P] [US4] Create storage containers within diagnostics account in `terraform/modules/storage/main.tf`:
  - Container 1: wadlogs (Windows Azure Diagnostic logs)
  - Container 2: wadmetrics (VM performance metrics)
  - Container 3: vmlogs (custom VM diagnostic logs)
  - Access level: Private (default; secure)

### Logs Storage Account

- [x] T082 [P] [US4] Create azurerm_storage_account for application logs in `terraform/modules/storage/main.tf`:
  - Account tier: Standard
  - Replication type: LRS
  - https_traffic_only_enabled: true
  - min_tls_version: TLS1_2
  - Name pattern: saterraformdevlogs{random_suffix}
  - Tag with Purpose: application-logs

- [x] T083 [P] [US4] Create storage containers within logs account in `terraform/modules/storage/main.tf`:
  - Container 1: application-logs (application output, errors, traces)
  - Container 2: audit-logs (security events, configuration changes)
  - Access level: Private

### Encryption & Security

- [x] T084 [P] [US4] Verify encryption at rest (Azure default in Provider 3.80+) for both storage accounts in `terraform/modules/storage/main.tf` - no additional configuration needed but document in outputs

### Tagging & Outputs

- [x] T085 [P] [US4] Apply mandatory tags to all storage resources (Environment, Project, CostCenter, ManagedBy=terraform) plus custom Purpose tag
- [x] T086 [US4] Export outputs: Both storage account IDs, names, blob endpoints, connection strings (non-sensitive for monitoring)

### Validation & Testing

- [ ] T087 [US4] Run `terraform validate` on storage module (should pass)
- [ ] T088 [US4] Run `terraform fmt -check` on storage module (should show zero violations)
- [ ] T089 [US4] Run `terraform plan -target=module.storage` from dev tfvars (verify 2 storage accounts + 5 containers = 7 resources)
- [ ] T090 [US4] Run `terraform apply -target=module.storage` to dev environment
- [ ] T091 [US4] Verify storage accounts in Azure: `az storage account list --resource-group rg-terraform-dev --output table`
- [ ] T092 [US4] Verify HTTPS-only enforcement: `az storage account show --resource-group rg-terraform-dev --name saterraformdevdiag* --query supportsHttpsTrafficOnly`
- [ ] T093 [US4] Verify containers created: `az storage container list --account-name saterraformdevdiag* --auth-mode login --output table`
- [ ] T094 [US4] Verify tags on storage accounts: `az storage account show --resource-group rg-terraform-dev --name saterraformdevdiag* --query tags`
- [ ] T095 [US4] Test HTTPS-only enforcement by attempting HTTP access (should fail): `curl -v http://saterraformdevdiag*.blob.core.windows.net/wadlogs`

**Checkpoint**: Observability infrastructure deployed; storage ready for diagnostic logs and application logging

---

## Phase 7: User Story 5 - Apply Consistent Tagging and Cost Accountability (Priority: P3)

**Goal**: Validate all resources include mandatory tags (Environment, Project, CostCenter, ManagedBy) for cost tracking and compliance  
**Independent Test**: Query all resources and verify 100% have 4 mandatory tags; Azure Cost Management can filter by Project and CostCenter

**Duration**: 2-3 days | **Team Size**: 1 developer | **Can Start**: After Phase 2 + implementation of US1-US4 | **Parallel**: None (requires all other stories)

### Tag Validation & Enforcement

- [ ] T096 [US5] Create Terraform data sources in root `terraform/main.tf` to query all resources and validate tag compliance:
  - `data "azurerm_resources"` to list all resources in resource group
  - Validate each resource has mandatory tags: Environment, Project, CostCenter, ManagedBy
  - Document results in outputs

- [ ] T097 [US5] Update `terraform/locals.tf` with tag enforcement pattern preventing resource creation without mandatory tags (local validation)

- [ ] T098 [US5] Document tag strategy in `terraform/TAGGING.md`:
  - Mandatory tags: Environment, Project, CostCenter, ManagedBy
  - Custom tags available: Owner, Purpose, CreatedDate, Compliance
  - How tags map to Azure Cost Management filters
  - Cost allocation workflow

### Cost Tracking Integration

- [ ] T099 [US5] Add Terraform output in `terraform/outputs.tf` displaying all resources with their tags for cost allocation audit: `output "all_resources_with_tags"`

- [ ] T100 [US5] Document cost tracking procedures in `terraform/COST-TRACKING.md`:
  - Query monthly costs by Project tag: `az costmanagement query --scope /subscriptions/.../resourceGroups/rg-terraform-dev --timeframe MonthToDate`
  - Filter by CostCenter for department billing
  - Identify resources by Owner tag
  - Set up cost alerts based on budgets

### Testing & Validation

- [ ] T101 [US5] Run `terraform plan` for all resources and verify all have Environment, Project, CostCenter, ManagedBy tags in plan output
- [ ] T102 [US5] Run `terraform apply` and verify all resources created with correct tags
- [ ] T103 [US5] Query Azure for all resources and validate 100% have mandatory tags: 
  ```
  az resource list --resource-group rg-terraform-dev --query "[].{name:name, tags:tags}" --output table
  ```

- [ ] T104 [US5] Verify each tag value is non-empty and matches expected format (e.g., Environment should be dev/staging/prod)
- [ ] T105 [US5] Test Azure Cost Management filtering by Project tag (if access available)
- [ ] T106 [US5] Document actual vs expected resource count and tag coverage in validation report

**Checkpoint**: Full governance implemented; cost tracking and compliance audit ready

---

## Phase 8: Integration & Cross-Cutting Concerns

**Purpose**: Documentation, cross-module integration testing, quality gates  
**Duration**: 2-3 days | **Team Size**: 1-2 developers | **Can Start**: After US1-US5 implementation complete  
**Depends on**: All prior phases

### Documentation

- [ ] T107 [P] Update `terraform/VARIABLES.md` with all input variables from each module with types, descriptions, defaults, validation rules
- [ ] T108 [P] Update `terraform/OUTPUTS.md` with all output values from root module with descriptions and usage examples
- [ ] T109 [P] Create module README.md files:
  - `terraform/modules/networking/README.md`
  - `terraform/modules/compute/README.md`
  - `terraform/modules/bastion/README.md`
  - `terraform/modules/storage/README.md`

- [ ] T110 Create `terraform/ARCHITECTURE.md` with high-level diagram and component descriptions (reference to spec.md data model)
- [ ] T111 Update root `terraform/README.md` with complete architecture overview, quick start, and troubleshooting

### Quality & Testing

- [ ] T112 [P] Run full suite of quality checks:
  - `terraform validate` on root and all modules (zero errors)
  - `terraform fmt -check -recursive .` (zero violations)
  - `tflint .` for best practices

- [ ] T113 Run end-to-end `terraform plan` from dev tfvars (verify 13-15 resources total across all modules)
- [ ] T114 Run `terraform plan -target=module.networking` (5-7 resources)
- [ ] T115 Run `terraform plan -target=module.compute` (8-10 resources)
- [ ] T116 Run `terraform plan -target=module.bastion` (3-4 resources)
- [ ] T117 Run `terraform plan -target=module.storage` (7 resources)

### Multi-Environment Configuration

- [ ] T118 [P] Create `terraform/environments/staging/terraform.tfvars` with staging-appropriate values (vm_size: Standard_B2s, storage_tier: Standard, bastion_sku: Standard)
- [ ] T119 [P] Create `terraform/environments/prod/terraform.tfvars` with production-appropriate values (vm_size: Standard_D2s_v3, storage_tier: Premium, bastion_sku: Standard, enable backups: true - future)

### Disaster Recovery & Cleanup

- [ ] T120 Test `terraform destroy` on dev environment (all resources cleanly removed, no orphans)
- [ ] T121 Verify all resources removed from Azure: `az resource list --resource-group rg-terraform-dev --output table` (should be empty)
- [ ] T122 Test `terraform apply` on clean state to verify fresh infrastructure creation works end-to-end
- [ ] T123 Verify recreation time: Time `terraform apply` from initial state (target: <10 minutes for all resources)

### Compliance & Security Audit

- [ ] T124 Verify no hardcoded secrets in any .tf files: `grep -r "password\|secret\|key" terraform/ --include="*.tf" | grep -v "var\." | grep -v "#"`
- [ ] T125 Verify no local state files committed: `git log --all --oneline --grep=".tfstate" | wc -l` (should be 0)
- [ ] T126 Verify all modules follow module interface contract from contracts/module-interface.md
- [ ] T127 Security audit: Verify NSG deny-by-default, HTTPS-only storage, managed identities, encryption at rest

### Quickstart Validation

- [ ] T128 Run quickstart.md step-by-step (all 7 steps) and verify each succeeds:
  - Step 1: Prerequisites check
  - Step 2: Environment preparation
  - Step 3: Backend initialization
  - Step 4: Terraform configuration
  - Step 5: Plan infrastructure
  - Step 6: Deploy infrastructure
  - Step 7: Verify deployment

- [ ] T129 Document any deviations or clarifications needed in quickstart.md based on actual deployment experience

**Checkpoint**: All infrastructure deployed; documentation complete; quality gates passed; production-ready

---

## Phase 9: Polish & Optimization (Optional - Future Enhancements)

**Purpose**: Performance improvements, advanced features, team training  
**Duration**: 1-2 weeks (optional, not blocking release) | **Can Start**: After Phase 8 completion

### Advanced Features (Future Work, Not in MVP)

- [ ] T130 Add Azure Monitor integration for VM diagnostics and alerts (future phase)
- [ ] T131 Add VM backup and disaster recovery policies (future phase)
- [ ] T132 Implement managed disk snapshots for data protection (future phase)
- [ ] T133 Add Azure Policies for compliance enforcement (future phase)
- [ ] T134 Migrate to Azure Verified Modules (AVM) for consistency with organization standards (future)

### Performance Optimization

- [ ] T135 Profile Terraform plan/apply performance (target: plan <5s, apply <10min)
- [ ] T136 Optimize variable defaults to reduce typing for common deployments
- [ ] T137 Add workspace support for multi-environment management without state file duplication

### Team Training & Knowledge Transfer

- [ ] T138 Conduct team training session on Terraform architecture and modules (60 min)
- [ ] T139 Pair programming session: Deploy staging environment with team participation
- [ ] T140 Create video walkthrough of quickstart.md deployment (10 min recording)

### Code Cleanup

- [ ] T141 Code review: All modules reviewed against Constitution principles
- [ ] T142 Remove debug outputs and development comments
- [ ] T143 Final validation: All quality gates passing, security audit complete

**Checkpoint**: Infrastructure production-ready; team trained; future enhancements identified

---

## Summary: Parallel Execution Opportunities

### Setup Phase Parallelism (Phase 1)
All tasks marked [P] can run in parallel:
- T002, T003, T004, T005, T006, T007, T008, T010, T012 (9 tasks)
- **Estimated time**: 1 day (parallel) vs 2 days (sequential)

### Foundational Phase Parallelism (Phase 2)
Split into two workstreams:
- **Workstream A** (Backend): T013-T018 (backend configuration)
- **Workstream B** (Root Module): T019-T025 (root module & providers)
- Both can proceed in parallel: 2-3 days

### User Story Parallelism (Phases 3-7)
Once Phase 2 complete:
- **US1 & US2** both P1, can start immediately
- **US3, US4, US5** can start after Phase 2, do NOT require US1/US2 completion
- **Recommended**: 2 developers → US1+US3 (one dev) + US2+US4 (other dev) → US5 (either)
- **Result**: ~4-5 days vs ~10 days sequential

### Example 2-Developer 3-Week Timeline

**Week 1**:
- Both: Phase 1 setup (1 day)
- Both: Phase 2 foundation (2 days)

**Week 2**:
- Dev 1: US1 networking + US3 Bastion (4 days)
- Dev 2: US2 compute + US4 storage (4 days)

**Week 3**:
- Dev 1 or 2: US5 tagging + validation (2 days)
- Both: Phase 8 integration, testing, docs (2 days)
- **Result**: Fully functional, tested, documented infrastructure in 3 weeks

### Example 1-Developer Sequential Timeline

**Week 1**: Phase 1 (1 day) + Phase 2 (2 days) + US1 networking (2 days)  
**Week 2**: US2 compute (2 days) + US3 Bastion (2 days) + US4 storage (1 day)  
**Week 3**: US5 tagging (1 day) + Phase 8 integration (3 days)  
**Result**: Same deliverables in 3 weeks sequential

---

## Task Dependencies Graph

```
Phase 1: Setup
  └─ Phase 2: Foundational
      ├─ Phase 3: US1 Networking [P1]
      │   ├─ Phase 4: US2 Compute [P1]
      │   ├─ Phase 5: US3 Bastion [P2]
      │   ├─ Phase 6: US4 Storage [P2]
      │   └─ Phase 7: US5 Tagging [P3]
      │       └─ Phase 8: Integration & Testing
      │           └─ Phase 9: Polish (Optional)
```

**Critical Path** (longest dependency chain):
Setup → Foundational → Networking → Compute → Tagging → Integration (4 weeks minimum)

**Parallel Opportunities**: 
- All Phase 1 [P] tasks (9 tasks in 1 day)
- All Phase 2 workstreams (2 workstreams in parallel = 2-3 days)
- All User Stories in parallel after Phase 2 (3-4 days per story in parallel = 4 days total)

---

## Milestone Definition

| Milestone | Completion Criteria | Tasks | Timeline |
|-----------|-------------------|-------|----------|
| **MVP - Compute Ready** | US1 + US2 complete; VM deployable and reachable | T026-T059 | Week 2 |
| **MVP - Secure Access** | MVP + US3; Bastion deployed and tested | T060-T075 | Week 2 |
| **Observability Ready** | MVP + US4; Storage for logs operational | T076-T095 | Week 2 |
| **Governance Complete** | All user stories + US5; Tagging validated | T001-T106 | Week 3 |
| **Production Ready** | All phases complete; documentation, testing, quality gates | T107-T129 | Week 3 |
| **Enhanced (Future)** | Advanced features, optimization, training complete | T130-T143 | Weeks 4+ |

---

## Success Metrics

✅ **Completion Criteria**:

- [ ] All 129 tasks completed (or 143 including optional Phase 9)
- [ ] All modules pass `terraform validate`, `terraform fmt`, `tflint` checks
- [ ] All resources created successfully in dev environment
- [ ] All mandatory tags present on all resources (4 tags × 13-15 resources)
- [ ] VM reachable via Bastion (browser-based access confirmed)
- [ ] Storage accounts HTTPS-only and encrypted
- [ ] Documentation complete: README, VARIABLES, OUTPUTS, architecture diagrams
- [ ] Quickstart guide verified end-to-end
- [ ] Team trained on deployment procedures
- [ ] Disaster recovery tested: infrastructure recreated from scratch in <10 minutes

✅ **Quality Gates**:
- 0 errors from terraform validate
- 0 violations from terraform fmt
- 0 security issues from tflint
- 100% resource tagging compliance
- <10 minute infrastructure recreation time
- All user stories independently deployable and testable

---

## Notes & Assumptions

- **Task IDs**: T001-T143 for full scope (MVP ends at T106)
- **File paths**: All relative to `terraform/` directory
- **Team assumption**: 1-2 developers working in parallel
- **Slack assumption**: Include 20-30% buffer for learning, debugging, Azure API delays
- **Testing**: Focus on terraform validate, plan review, and Azure CLI verification (not automated tests in MVP)
- **Documentation**: Generate during implementation, not as afterthought

---

## Next Steps After Task Completion

1. ✅ **Phase 1**: Run all Setup tasks (T001-T012) → Verify project structure ready
2. ✅ **Phase 2**: Run all Foundational tasks (T013-T025) → Verify state backend configured
3. ✅ **Phases 3-7**: Run user story tasks (T026-T106) in parallel or sequence → Verify each story independently deployable
4. ✅ **Phase 8**: Run integration tasks (T107-T129) → Verify all systems working together
5. ✅ **Release**: Mark infrastructure production-ready; proceed to Phase 9 enhancements if desired

---

**Status**: ✅ **TASKS GENERATED AND READY FOR EXECUTION** - 129 core tasks (143 including optional Phase 9)

