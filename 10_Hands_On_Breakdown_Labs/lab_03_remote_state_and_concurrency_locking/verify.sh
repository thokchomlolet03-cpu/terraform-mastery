#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${SCRIPT_DIR}"

cleanup() {
  if terraform destroy -auto-approve -no-color >/dev/null 2>&1; then
    rm -f terraform.tfstate terraform.tfstate.backup
  fi
  rm -f proc1.log proc2.log lock_test_output.json
}
trap cleanup EXIT INT TERM

echo "============================================================"
echo "🧪 Running Lab 03: State Concurrency Locking Tests"
echo "============================================================"

# Step 1: Initialize
echo "▶️ Step 1: Running terraform init..."
terraform init -no-color

# Step 2: Validate
echo "▶️ Step 2: Running terraform validate..."
terraform validate -no-color

# Step 3: Establish state so the race can force a slow replacement every run.
echo "▶️ Step 3: Establishing the initial local state..."
terraform apply -auto-approve -no-color

# Step 4: Run race condition simulation
echo "▶️ Step 4: Executing race condition simulation..."
./test_race_condition.sh

terraform state list | grep -Fxq "time_sleep.slow_provisioning" || {
  echo "Error: successful writer did not leave the expected state binding." >&2
  exit 1
}

# Step 4: Cleanup
echo "▶️ Step 5: Cleaning up resources (terraform destroy)..."
terraform destroy -auto-approve -no-color
rm -f proc1.log proc2.log lock_test_output.json terraform.tfstate terraform.tfstate.backup

echo "============================================================"
trap - EXIT INT TERM
echo "Lab 03 passed: local lock contention and normal lock release verified."
echo "============================================================"
