#!/usr/bin/env bash
set -euo pipefail

echo "============================================================"
echo "🧪 Running Lab 03: State Concurrency Locking Tests"
echo "============================================================"

# Step 1: Initialize
echo "▶️ Step 1: Running terraform init..."
terraform init -no-color

# Step 2: Validate
echo "▶️ Step 2: Running terraform validate..."
terraform validate -no-color

# Step 3: Run race condition simulation
echo "▶️ Step 3: Executing race condition simulation..."
chmod +x test_race_condition.sh
./test_race_condition.sh

# Step 4: Cleanup
echo "▶️ Step 4: Cleaning up resources (terraform destroy)..."
terraform destroy -auto-approve -no-color
rm -f proc1.log proc2.log lock_test_output.json

echo "============================================================"
echo "🎉 Lab 03 Passed Successfully! State Mutex Locking Verified."
echo "============================================================"
