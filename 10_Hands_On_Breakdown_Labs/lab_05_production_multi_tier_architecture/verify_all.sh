#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
LABS_DIR="${ROOT_DIR}/10_Hands_On_Breakdown_Labs"

echo "================================================================================"
echo "🏛️ RUNNING MASTER TEST SUITE: TRUE MASTERY OF TERRAFORM LABS"
echo "================================================================================"

# Lab 01
echo ""
echo "▶️ [1/5] Executing Lab 01: Core Primitives & Engine Tracing..."
cd "${LABS_DIR}/lab_01_core_primitive_and_trace"
chmod +x verify.sh
./verify.sh

# Lab 02
echo ""
echo "▶️ [2/5] Executing Lab 02: Modular DAG & Graph Visualization..."
cd "${LABS_DIR}/lab_02_modular_dag_and_graph_visualization"
chmod +x verify.sh
./verify.sh

# Lab 03
echo ""
echo "▶️ [3/5] Executing Lab 03: Remote State & Distributed Mutex Concurrency Locking..."
cd "${LABS_DIR}/lab_03_remote_state_and_concurrency_locking"
chmod +x verify.sh
./verify.sh

# Lab 04
echo ""
echo "▶️ [4/5] Executing Lab 04: Break It to Learn It Failure Engineering..."
cd "${LABS_DIR}/lab_04_break_it_to_learn_it"
chmod +x verify.sh
./verify.sh

# Lab 05 Multi-Tier Execution
echo ""
echo "▶️ [5/5] Executing Lab 05: Production Multi-Tier Enterprise Architecture..."
cd "${LABS_DIR}/lab_05_production_multi_tier_architecture"
mkdir -p shared_params

echo "  ├─► Deploying Tier 00: Bootstrap..."
cd 00_bootstrap
terraform init -no-color
terraform apply -auto-approve -no-color
cd ..

echo "  ├─► Deploying Tier 10: Networking..."
cd 10_networking
terraform init -no-color
terraform apply -auto-approve -no-color
cd ..

echo "  ├─► Deploying Tier 20: Database..."
cd 20_database
terraform init -no-color
terraform apply -auto-approve -no-color
cd ..

echo "  ├─► Deploying Tier 30: Compute..."
cd 30_compute
terraform init -no-color
terraform apply -auto-approve -no-color
cd ..

echo "  └─► Cleaning up Lab 05 Multi-Tier Stacks in reverse order..."
cd 30_compute && terraform destroy -auto-approve -no-color && cd ..
cd 20_database && terraform destroy -auto-approve -no-color && cd ..
cd 10_networking && terraform destroy -auto-approve -no-color && cd ..
cd 00_bootstrap && terraform destroy -auto-approve -no-color && cd ..
rm -rf shared_params

echo "================================================================================"
echo "🎉 ALL 5 HANDS-ON BREAKDOWN LABS PASSED 100% CLEANLY!"
echo "================================================================================"
