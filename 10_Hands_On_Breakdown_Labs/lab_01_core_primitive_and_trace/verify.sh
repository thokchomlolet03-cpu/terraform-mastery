#!/usr/bin/env bash
set -euo pipefail

echo "============================================================"
echo "🧪 Running Lab 01: Core Primitives & Engine Tracing Tests"
echo "============================================================"

# Step 1: Initialize
echo "▶️ Step 1: Running terraform init..."
terraform init -no-color

# Step 2: Validate
echo "▶️ Step 2: Running terraform validate..."
terraform validate -no-color

# Step 3: Apply
echo "▶️ Step 3: Running terraform apply..."
terraform apply -auto-approve -no-color

# Step 4: Assert physical artifacts exist
echo "▶️ Step 4: Verifying physical file creation & state database..."
if [[ ! -f "server_manifest.json" ]]; then
  echo "❌ Error: server_manifest.json was not created!"
  exit 1
fi

if [[ ! -f "terraform.tfstate" ]]; then
  echo "❌ Error: terraform.tfstate does not exist!"
  exit 1
fi

# Step 5: Check state contents
SERVER_ID=$(terraform output -raw allocated_server_id)
echo "✅ Successfully allocated simulated server ID: ${SERVER_ID}"

# Step 6: Cleanup
echo "▶️ Step 5: Cleaning up resources (terraform destroy)..."
terraform destroy -auto-approve -no-color

if [[ -f "server_manifest.json" ]]; then
  echo "❌ Error: server_manifest.json was not destroyed!"
  exit 1
fi

echo "============================================================"
echo "🎉 Lab 01 Passed Successfully! All Engine Mechanics Verified."
echo "============================================================"
