#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${SCRIPT_DIR}"

cleanup() {
  if terraform destroy -auto-approve -no-color >/dev/null 2>&1; then
    rm -f terraform.tfstate terraform.tfstate.backup
  fi
  rm -f dag_graph.dot dag_graph.png
}
trap cleanup EXIT INT TERM

command -v dot >/dev/null || {
  echo "Graphviz 'dot' is required for Lab 02 verification." >&2
  exit 1
}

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
terraform graph > dag_graph.dot
dot -Tpng dag_graph.dot -o dag_graph.png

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
vpc_id="$(terraform output -raw vpc_id)"
if [[ -z "${vpc_id}" ]]; then
  echo "❌ Error: VPC output is empty!"
  exit 1
fi
terraform state list | grep -q '^module\.network\.' || {
  echo "Error: network module addresses are missing from state." >&2
  exit 1
}
terraform state list | grep -q '^module\.compute\.' || {
  echo "Error: compute module addresses are missing from state." >&2
  exit 1
}
echo "Verified modular topology output: ${vpc_id}"

# Step 7: Cleanup
echo "▶️ Step 7: Cleaning up resources (terraform destroy)..."
terraform destroy -auto-approve -no-color

echo "============================================================"
trap - EXIT INT TERM
rm -f dag_graph.dot dag_graph.png terraform.tfstate terraform.tfstate.backup
echo "Lab 02 passed: tests, graph rendering, module addresses, and cleanup verified."
echo "============================================================"
