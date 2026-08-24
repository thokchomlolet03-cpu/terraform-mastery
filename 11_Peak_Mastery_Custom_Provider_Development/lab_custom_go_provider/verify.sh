#!/usr/bin/env bash
set -euo pipefail

LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="${LAB_DIR}/bin"
CLI_CONFIG_FILE="$(mktemp)"

cleanup() {
  rm -f "${CLI_CONFIG_FILE}"
}
trap cleanup EXIT

echo "============================================================"
echo "🧪 Running Module 11: Custom Go Provider Plugin Lab Tests"
echo "============================================================"

# Step 1: Compile the custom Go Provider binary
echo "▶️ Step 1: Compiling custom Go provider (Protocol v6)..."
mkdir -p "${BIN_DIR}"
/usr/local/bin/go build -o "${BIN_DIR}/terraform-provider-dummy" "${LAB_DIR}/main.go"
chmod +x "${BIN_DIR}/terraform-provider-dummy"
echo "✅ Custom provider binary successfully compiled at: ${BIN_DIR}/terraform-provider-dummy"

# Step 2: Isolate the development override from the user's Terraform settings.
echo "▶️ Step 2: Creating an isolated dev_overrides configuration..."
printf 'provider_installation {\n  dev_overrides {\n    "custom/dummy" = "%s"\n  }\n  direct {}\n}\n' "${BIN_DIR}" > "${CLI_CONFIG_FILE}"
export TF_CLI_CONFIG_FILE="${CLI_CONFIG_FILE}"

# Step 3: Run terraform plan using our custom Go provider
echo "▶️ Step 3: Running terraform plan with custom provider..."
cd "${LAB_DIR}/test_config"
terraform plan -no-color

# Step 4: Run terraform apply and verify custom gRPC IPC allocation
echo "▶️ Step 4: Running terraform apply to create custom dummy_server resource..."
terraform apply -auto-approve -no-color

SERVER_ID=$(terraform output -raw allocated_custom_server_id)
SERVER_STATUS=$(terraform output -raw server_status)
echo "✅ Custom Provider allocated ID: ${SERVER_ID} (Status: ${SERVER_STATUS})"

# Step 5: Clean up state & destroy
echo "▶️ Step 5: Destroying custom resource..."
terraform destroy -auto-approve -no-color

echo "============================================================"
echo "🎉 Module 11 Passed Successfully! Custom Go Provider Verified."
echo "============================================================"
