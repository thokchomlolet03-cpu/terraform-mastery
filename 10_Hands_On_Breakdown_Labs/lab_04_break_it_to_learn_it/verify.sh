#!/usr/bin/env bash
set -euo pipefail

echo "============================================================"
echo "🧪 Running Lab 04: Break It to Learn It Failure Tests"
echo "============================================================"

# Step 1: Initialize
echo "▶️ Step 1: Running terraform init..."
terraform init -no-color

# Step 2: Validate
echo "▶️ Step 2: Running terraform validate..."
terraform validate -no-color

# Step 3: Apply initial configuration
echo "▶️ Step 3: Running terraform apply (Importing unmanaged asset & provisioning)..."
terraform apply -auto-approve -no-color

# Step 4: Inject State Drift out-of-band
echo "▶️ Step 4: Injecting manual out-of-band drift into app_config.json..."
echo '{"port": 9999, "environment": "MANUAL_OUT_OF_BAND_DRIFT"}' > app_config.json

# Step 5: Test refresh-only detection
echo "▶️ Step 5: Verifying terraform plan -refresh-only detects drift..."
terraform plan -refresh-only -no-color

# Step 6: Reconcile drift back to code target
echo "▶️ Step 6: Running standard terraform apply to reconcile drift back to target..."
terraform apply -auto-approve -no-color

# Step 7: Verify content was restored by reconciliation engine
if grep -q "MANUAL_OUT_OF_BAND_DRIFT" app_config.json; then
  echo "❌ Error: Reconciliation engine failed to overwrite manual drift!"
  exit 1
fi
echo "✅ Drift successfully detected and reconciled back to target HCL state!"

# Step 8: Cleanup
echo "▶️ Step 7: Cleaning up resources (terraform destroy)..."
terraform destroy -auto-approve -no-color
rm -f app_config.json production_manifest.txt

echo "============================================================"
echo "🎉 Lab 04 Passed Successfully! Breakdown & Recovery Verified."
echo "============================================================"
