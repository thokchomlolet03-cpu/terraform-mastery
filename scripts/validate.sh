#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

command -v terraform >/dev/null || {
  echo "Terraform must be installed and available on PATH." >&2
  exit 1
}
command -v go >/dev/null || {
  echo "Go must be installed and available on PATH." >&2
  exit 1
}

terraform fmt -check -recursive "${ROOT_DIR}"

configs=(
  "10_Hands_On_Breakdown_Labs/lab_01_core_primitive_and_trace"
  "10_Hands_On_Breakdown_Labs/lab_02_modular_dag_and_graph_visualization"
  "10_Hands_On_Breakdown_Labs/lab_03_remote_state_and_concurrency_locking"
  "10_Hands_On_Breakdown_Labs/lab_04_break_it_to_learn_it"
  "10_Hands_On_Breakdown_Labs/lab_05_production_multi_tier_architecture/00_bootstrap"
  "10_Hands_On_Breakdown_Labs/lab_05_production_multi_tier_architecture/10_networking"
  "10_Hands_On_Breakdown_Labs/lab_05_production_multi_tier_architecture/20_database"
  "10_Hands_On_Breakdown_Labs/lab_05_production_multi_tier_architecture/30_compute"
  "12_Zero_Cost_Cloud_Architecture_and_Global_Access/terraform_gcp_free_tier"
)

for config in "${configs[@]}"; do
  echo "==> Validating ${config}"
  terraform -chdir="${ROOT_DIR}/${config}" init -backend=false -no-color
  terraform -chdir="${ROOT_DIR}/${config}" validate -no-color
done

test_configs=(
  "10_Hands_On_Breakdown_Labs/lab_02_modular_dag_and_graph_visualization"
  "12_Zero_Cost_Cloud_Architecture_and_Global_Access/terraform_gcp_free_tier"
)

for config in "${test_configs[@]}"; do
  echo "==> Testing ${config}"
  terraform -chdir="${ROOT_DIR}/${config}" test -no-color
done

(
  cd "${ROOT_DIR}/11_Peak_Mastery_Custom_Provider_Development/lab_custom_go_provider"
  go test ./...
  go vet ./...
)

while IFS= read -r script; do
  bash -n "${script}"
done < <(find "${ROOT_DIR}" -type f -name '*.sh' -print)

echo "Validation passed."
