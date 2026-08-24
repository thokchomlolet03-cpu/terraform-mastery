#!/usr/bin/env bash
set -euo pipefail

LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="${LAB_DIR}/bin"
CLI_CONFIG_FILE="$(mktemp)"
TEST_DIR="${LAB_DIR}/test_config"
APPLIED=false

cleanup() {
  if [[ "${APPLIED}" == "true" && -f "${TEST_DIR}/terraform.tfstate" ]]; then
    (
      cd "${TEST_DIR}"
      terraform destroy -auto-approve -no-color >/dev/null 2>&1 || true
    )
  fi
  rm -f \
    "${TEST_DIR}/initial.tfplan" \
    "${TEST_DIR}/replacement.tfplan" \
    "${TEST_DIR}/replacement.json" \
    "${TEST_DIR}/terraform.tfstate" \
    "${TEST_DIR}/terraform.tfstate.backup"
  rm -f "${CLI_CONFIG_FILE}"
}
trap cleanup EXIT

echo "============================================================"
echo "🧪 Running Module 11: Custom Go Provider Plugin Lab Tests"
echo "============================================================"

# Step 1: Compile the custom Go Provider binary
echo "▶️ Step 1: Compiling custom Go provider (Protocol v6)..."
mkdir -p "${BIN_DIR}"
go test ./...
go build -o "${BIN_DIR}/terraform-provider-dummy" "${LAB_DIR}/main.go"
chmod +x "${BIN_DIR}/terraform-provider-dummy"
echo "✅ Custom provider binary successfully compiled at: ${BIN_DIR}/terraform-provider-dummy"

# Step 2: Isolate the development override from the user's Terraform settings.
echo "▶️ Step 2: Creating an isolated dev_overrides configuration..."
printf 'provider_installation {\n  dev_overrides {\n    "custom/dummy" = "%s"\n  }\n  direct {}\n}\n' "${BIN_DIR}" > "${CLI_CONFIG_FILE}"
export TF_CLI_CONFIG_FILE="${CLI_CONFIG_FILE}"

# Step 3: Run terraform plan using our custom Go provider
echo "▶️ Step 3: Running terraform plan with custom provider..."
cd "${TEST_DIR}"
terraform plan -input=false -no-color -out=initial.tfplan

# Step 4: Run terraform apply and verify custom gRPC IPC allocation
echo "▶️ Step 4: Running terraform apply to create custom dummy_server resource..."
terraform apply -input=false -auto-approve -no-color initial.tfplan
APPLIED=true

server_id="$(terraform output -raw allocated_custom_server_id)"
server_status="$(terraform output -raw server_status)"
[[ "${server_id}" =~ ^srv-[0-9a-f]{8}$ ]] || {
  echo "Unexpected provider ID: ${server_id}" >&2
  exit 1
}
[[ "${server_status}" == "RUNNING" ]] || {
  echo "Unexpected create status: ${server_status}" >&2
  exit 1
}
echo "✅ Custom Provider allocated ID: ${server_id} (Status: ${server_status})"

echo "▶️ Step 5: Verifying in-place update semantics..."
terraform apply -input=false -auto-approve -no-color -var='server_name=learning-api-v2'
updated_id="$(terraform output -raw allocated_custom_server_id)"
updated_status="$(terraform output -raw server_status)"
[[ "${updated_id}" == "${server_id}" ]] || {
  echo "Mutable name update unexpectedly replaced the resource." >&2
  exit 1
}
[[ "${updated_status}" == "UPDATED_IN_PLACE" ]] || {
  echo "Update did not return UPDATED_IN_PLACE." >&2
  exit 1
}

echo "▶️ Step 6: Verifying replacement planning semantics..."
terraform plan -input=false -no-color \
  -var='server_name=learning-api-v2' \
  -var='instance_size=large' \
  -out=replacement.tfplan
terraform show -json replacement.tfplan > replacement.json
grep -Eq '"actions":\["delete","create"\]|"actions":\["create","delete"\]' replacement.json || {
  echo "instance_size did not plan a replacement." >&2
  exit 1
}

# Step 7: Clean up state & destroy
echo "▶️ Step 7: Destroying custom resource..."
terraform destroy -auto-approve -no-color -var='server_name=learning-api-v2'
APPLIED=false
rm -f \
  initial.tfplan \
  replacement.tfplan \
  replacement.json \
  terraform.tfstate \
  terraform.tfstate.backup

echo "============================================================"
echo "🎉 Module 11 Passed Successfully! Custom Go Provider Verified."
echo "============================================================"
