#!/usr/bin/env bash
set -euo pipefail

echo "============================================================"
echo "🧪 Running Lab 02: Modular DAG & Graph Visualization Tests"
echo "============================================================"

# Step 1: Initialize
echo "▶️ Step 1: Running terraform init..."
terraform init -no-color

# Step 2: Validate
echo "▶️ Step 2: Running terraform validate..."
terraform validate -no-color

# Step 3: Run Native Unit & Integration Tests (.tftest.hcl)
echo "▶️ Step 3: Running native terraform test suite..."
terraform test -no-color

# Step 4: Generate DAG Graph
echo "▶️ Step 4: Generating DAG graph image with dot..."
terraform graph | dot -Tpng -o dag_graph.png

if [[ ! -f "dag_graph.png" ]]; then
  echo "❌ Error: dag_graph.png failed to render!"
  exit 1
fi
echo "✅ Successfully generated visual DAG graph: dag_graph.png"

# Step 5: Apply
echo "▶️ Step 5: Running terraform apply..."
terraform apply -auto-approve -no-color

# Step 6: Check module state output
echo "▶️ Step 6: Validating state module addressing..."
VPC_ID=$(terraform output -raw vpc_id)
if [[ -z "${VPC_ID}" ]]; then
  echo "❌ Error: VPC output is empty!"
  exit 1
fi
echo "✅ Verified modular topology output: ${VPC_ID}"

# Step 7: Cleanup
echo "▶️ Step 7: Cleaning up resources (terraform destroy)..."
terraform destroy -auto-approve -no-color

echo "============================================================"
echo "🎉 Lab 02 Passed Successfully! DAG, Modularity & Native Tests Verified."
echo "============================================================"
