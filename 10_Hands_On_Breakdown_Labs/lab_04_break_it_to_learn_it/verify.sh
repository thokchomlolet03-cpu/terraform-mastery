#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
move_dir=""
import_dir=""

remove_temp_dir() {
  local target_dir="$1"
  local temp_root="${TMPDIR:-/tmp}"
  if [[ -n "${target_dir}" && -d "${target_dir}" && "${target_dir}" == "${temp_root}"* ]]; then
    rm -rf -- "${target_dir}"
  fi
}

cleanup() {
  if terraform -chdir="${SCRIPT_DIR}" destroy -auto-approve -no-color >/dev/null 2>&1; then
    rm -f "${SCRIPT_DIR}/terraform.tfstate" "${SCRIPT_DIR}/terraform.tfstate.backup"
  fi
  rm -f "${SCRIPT_DIR}/app_config.json" \
    "${SCRIPT_DIR}/lab04-refresh.txt" \
    "${SCRIPT_DIR}/lab04-replace.tfplan"
  remove_temp_dir "${move_dir}"
  remove_temp_dir "${import_dir}"
}
trap cleanup EXIT INT TERM

echo "==> Scenario 1: drift and refresh-only"
terraform -chdir="${SCRIPT_DIR}" init -no-color
terraform -chdir="${SCRIPT_DIR}" validate -no-color
terraform -chdir="${SCRIPT_DIR}" apply -auto-approve -no-color

printf '%s\n' '{"port":9999,"environment":"MANUAL_OUT_OF_BAND_DRIFT"}' > "${SCRIPT_DIR}/app_config.json"

set +e
terraform -chdir="${SCRIPT_DIR}" plan -refresh-only -detailed-exitcode -no-color > "${SCRIPT_DIR}/lab04-refresh.txt"
refresh_status=$?
set -e
if [[ "${refresh_status}" -ne 2 ]]; then
  echo "Expected refresh-only to detect an external change; exit was ${refresh_status}." >&2
  exit 1
fi

terraform -chdir="${SCRIPT_DIR}" apply -auto-approve -no-color
if grep -q "MANUAL_OUT_OF_BAND_DRIFT" "${SCRIPT_DIR}/app_config.json"; then
  echo "Normal apply did not restore configured content." >&2
  exit 1
fi

echo "==> Scenario 2: reviewed replacement"
terraform -chdir="${SCRIPT_DIR}" plan \
  -replace=random_id.replacement_target \
  -out=lab04-replace.tfplan \
  -no-color
terraform -chdir="${SCRIPT_DIR}" show -json lab04-replace.tfplan |
  grep -Eq '"actions":\["(delete","create|create","delete)"\]' || {
    echo "Replacement action array was not found in plan JSON." >&2
    exit 1
  }

echo "==> Scenario 3: declarative moved block"
move_dir="$(mktemp -d "${TMPDIR:-/tmp}/terraform-mastery-move.XXXXXX")"
cp "${SCRIPT_DIR}/fixtures/moved_before.tf" "${move_dir}/main.tf"
terraform -chdir="${move_dir}" init -backend=false -no-color
terraform -chdir="${move_dir}" apply -auto-approve -no-color
cp "${SCRIPT_DIR}/fixtures/moved_after.tf" "${move_dir}/main.tf"
terraform -chdir="${move_dir}" plan -no-color > "${move_dir}/moved.plan"
grep -q "has moved to" "${move_dir}/moved.plan" || {
  echo "Moved-block evidence was not present in the plan." >&2
  exit 1
}
terraform -chdir="${move_dir}" apply -auto-approve -no-color
terraform -chdir="${move_dir}" plan -detailed-exitcode -no-color

echo "==> Scenario 4: configuration-driven import"
import_dir="$(mktemp -d "${TMPDIR:-/tmp}/terraform-mastery-import.XXXXXX")"
cp "${SCRIPT_DIR}/fixtures/import.tf" "${import_dir}/main.tf"
terraform -chdir="${import_dir}" init -backend=false -no-color
terraform -chdir="${import_dir}" apply -auto-approve -no-color
terraform -chdir="${import_dir}" state list | grep -Fxq "terraform_data.adopted" || {
  echo "Imported address is missing from state." >&2
  exit 1
}
terraform -chdir="${import_dir}" plan -detailed-exitcode -no-color

terraform -chdir="${SCRIPT_DIR}" destroy -auto-approve -no-color
trap - EXIT INT TERM
cleanup
echo "Lab 04 passed: drift, replacement, move, import, and cleanup verified."
