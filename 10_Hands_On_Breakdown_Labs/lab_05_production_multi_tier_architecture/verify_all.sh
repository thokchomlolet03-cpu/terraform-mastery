#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
LABS_DIR="${ROOT_DIR}/10_Hands_On_Breakdown_Labs"
LAB05_DIR="${LABS_DIR}/lab_05_production_multi_tier_architecture"

destroy_if_initialized() {
  local stack_dir="$1"
  if [[ -d "${stack_dir}/.terraform" ]]; then
    if terraform -chdir="${stack_dir}" destroy -auto-approve -no-color >/dev/null 2>&1; then
      rm -f "${stack_dir}/terraform.tfstate" "${stack_dir}/terraform.tfstate.backup"
    fi
  fi
}

cleanup_lab05() {
  destroy_if_initialized "${LAB05_DIR}/30_compute"
  destroy_if_initialized "${LAB05_DIR}/20_database"
  destroy_if_initialized "${LAB05_DIR}/10_networking"
  destroy_if_initialized "${LAB05_DIR}/00_bootstrap"
  rm -f "${LAB05_DIR}/30_compute/app_deployment.json" \
    "${LAB05_DIR}/shared_params/bootstrap.json" \
    "${LAB05_DIR}/shared_params/network.json" \
    "${LAB05_DIR}/shared_params/database.json"
  rmdir "${LAB05_DIR}/shared_params" >/dev/null 2>&1 || true
}
trap cleanup_lab05 EXIT INT TERM

echo "================================================================================"
echo "🏛️ RUNNING MASTER TEST SUITE: TERRAFORM PREDICT-AND-VERIFY LABS"
echo "================================================================================"

# Lab 01
echo ""
echo "▶️ [1/5] Executing Lab 01: Core Primitives & Engine Tracing..."
"${LABS_DIR}/lab_01_core_primitive_and_trace/verify.sh"

# Lab 02
echo ""
echo "▶️ [2/5] Executing Lab 02: Modular DAG & Graph Visualization..."
"${LABS_DIR}/lab_02_modular_dag_and_graph_visualization/verify.sh"

# Lab 03
echo ""
echo "▶️ [3/5] Executing Lab 03: Local State Concurrency Locking..."
"${LABS_DIR}/lab_03_remote_state_and_concurrency_locking/verify.sh"

# Lab 04
echo ""
echo "▶️ [4/5] Executing Lab 04: Break It to Learn It Failure Engineering..."
"${LABS_DIR}/lab_04_break_it_to_learn_it/verify.sh"

# Lab 05 Multi-Tier Execution
echo ""
echo "▶️ [5/5] Executing Lab 05: Production-Inspired Multi-Tier Simulation..."
mkdir -p "${LAB05_DIR}/shared_params"

echo "  ├─► Deploying Tier 00: Bootstrap..."
terraform -chdir="${LAB05_DIR}/00_bootstrap" init -no-color
terraform -chdir="${LAB05_DIR}/00_bootstrap" apply -auto-approve -no-color

echo "  ├─► Deploying Tier 10: Networking..."
terraform -chdir="${LAB05_DIR}/10_networking" init -no-color
terraform -chdir="${LAB05_DIR}/10_networking" apply -auto-approve -no-color

echo "  ├─► Deploying Tier 20: Database..."
terraform -chdir="${LAB05_DIR}/20_database" init -no-color
set +e
terraform -chdir="${LAB05_DIR}/20_database" plan \
  -var='db_instance_class=db.t3.micro' \
  -no-color >/dev/null 2>&1
invalid_db_status=$?
set -e
if [[ "${invalid_db_status}" -eq 0 ]]; then
  echo "Database input validation unexpectedly accepted db.t3.micro." >&2
  exit 1
fi
terraform -chdir="${LAB05_DIR}/20_database" apply -auto-approve -no-color

echo "  ├─► Deploying Tier 30: Compute..."
terraform -chdir="${LAB05_DIR}/30_compute" init -no-color
terraform -chdir="${LAB05_DIR}/30_compute" apply -auto-approve -no-color

for contract in bootstrap.json network.json database.json; do
  if [[ ! -s "${LAB05_DIR}/shared_params/${contract}" ]]; then
    echo "Expected shared contract ${contract} is missing or empty." >&2
    exit 1
  fi
done
if [[ ! -s "${LAB05_DIR}/30_compute/app_deployment.json" ]]; then
  echo "Expected compute manifest is missing or empty." >&2
  exit 1
fi

echo "  └─► Cleaning up Lab 05 Multi-Tier Stacks in reverse order..."
cleanup_lab05
trap - EXIT INT TERM

echo "================================================================================"
echo "All five local labs passed with assertions and cleanup."
echo "================================================================================"
