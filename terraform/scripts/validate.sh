#!/bin/bash

# Terraform validation and formatting script
# Usage: ./scripts/validate.sh

set -e

echo "=== Terraform Validation Suite ==="
echo ""

# Check if terraform is installed
if ! command -v terraform &> /dev/null; then
    echo "❌ Terraform is not installed"
    exit 1
fi

# Initialize Terraform (required for validation)
echo "📦 Initializing Terraform..."
terraform init -backend=false > /dev/null 2>&1

# Validate Terraform syntax
echo "✓ Running terraform validate..."
terraform validate

echo ""
echo "✓ Running terraform fmt check..."
if terraform fmt -check -recursive .; then
    echo "✓ All files are properly formatted"
else
    echo "⚠️  Some files need formatting. Run: terraform fmt -recursive ."
fi

echo ""
echo "=== Validation Complete ==="
