🚀 Spec-Kit_TerraformTest01
Infrastructure-as-Code (IaC) project for deploying a modular Azure architecture using Terraform.
Includes a bastion-enabled VM setup and static website infrastructure, designed for reuse across environments.

📌 Overview
Project: Spec-Kit_TerraformTest01
Platform: Microsoft Azure
IaC Tool: Terraform
Architecture: Modular, reusable, environment-specific

🔧 Resources Provisioned
Virtual Machine (VM)
Virtual Network (VNet)
Network Security Groups (NSG)
Azure Bastion
Storage Account (logs/diagnostics)
NAT Gateway

📁 Repository Structure
specs/                  # Requirements, checklists, contracts
terraform/              # Terraform IaC code

  ├── main.tf
  ├── variables.tf
  ├── outputs.tf
  ├── providers.tf
  ├── backend.tf
  ├── locals.tf
  ├── versions.tf

  ├── modules/
  │     ├── networking/
  │     ├── compute/
  │     ├── bastion/
  │     └── storage/

  ├── environments/
  │     ├── dev/
  │     ├── staging/
  │     └── prod/

  └── scripts/
        ├── init-state-backend.sh
        └── validate.sh

README.md

⚡ Quick Start
cd terraform

# Login to Azure
az login
az account set --subscription "<subscription-id>"

# Initialize backend
./scripts/init-state-backend.sh

# Initialize Terraform
terraform init -backend-config="environments/dev/backend.hcl"

# Validate configuration
terraform validate

# Plan deployment
terraform plan \
  -var-file="environments/dev/terraform.tfvars" \
  -out=tfplan

# Apply deployment
terraform apply tfplan

✅ Prerequisites

Terraform >= 1.5.x

Azure CLI >= 2.40.x

Azure subscription with Contributor access

Git installed

(Optional) Bash shell

🌍 Environments

Supported environments:

dev

staging

prod

Each environment contains:

terraform.tfvars

backend.hcl

👉 Customize per environment:

Region

Naming conventions

IP ranges

Resource sizing

Security settings

🧩 Modules
Module	Responsibility
networking	VNet, subnets, NSGs, NAT Gateway
bastion	Bastion host + subnet + NSG
compute	VM, NIC, disks, identity
storage	Storage accounts + containers
🛠️ Common Commands
terraform plan -var-file=...
terraform apply -var-file=...
terraform destroy -var-file=...

# Target specific modules
terraform apply -target=module.networking
terraform apply -target=module.compute
🔐 Best Practices

❌ Do not commit secrets in .tfvars

✅ Use Azure Key Vault or secret manager

✅ Use feature branches + PR reviews

✅ Run before commit:

terraform fmt
terraform validate

✅ Store Terraform state in remote backend (Azure Storage)

📄 Documentation

README.md → Setup & architecture overview

spec.md → Requirements

VARIABLES.md → Input variables

OUTPUTS.md → Outputs

🔍 Validation & CI/CD
Local Validation
./scripts/validate.sh
Recommended GitHub Actions

terraform fmt -check

terraform validate

Optional Tools

tflint

checkov

tfsec

🧠 Notes

Root module orchestration is defined in main.tf

Acceptance criteria available at:
specs/checklists/requirements.md
VARIABLES.md
OUTPUTS.md
