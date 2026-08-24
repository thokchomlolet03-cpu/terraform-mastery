#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${SCRIPT_DIR}"

cleanup() {
  if terraform destroy -auto-approve -no-color >/dev/null 2>&1; then
    rm -f terraform.tfstate terraform.tfstate.backup
  fi
  rm -f lab01.tfplan lab01-debug.log
}
trap cleanup EXIT INT TERM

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
server_id="$(terraform output -raw allocated_server_id)"
if [[ -z "${server_id}" ]]; then
  echo "Error: allocated_server_id is empty." >&2
  exit 1
fi
terraform state list | grep -Fxq "local_file.server_manifest" || {
  echo "Error: local_file.server_manifest is missing from state." >&2
  exit 1
}
echo "Successfully allocated simulated server ID: ${server_id}"

# Step 6: Cleanup
echo "▶️ Step 5: Cleaning up resources (terraform destroy)..."
terraform destroy -auto-approve -no-color

if [[ -f "server_manifest.json" ]]; then
  echo "❌ Error: server_manifest.json was not destroyed!"
  exit 1
fi

echo "============================================================"
trap - EXIT INT TERM
rm -f lab01.tfplan lab01-debug.log terraform.tfstate terraform.tfstate.backup
echo "Lab 01 passed: workflow, binding, output, and cleanup verified."
echo "============================================================"
