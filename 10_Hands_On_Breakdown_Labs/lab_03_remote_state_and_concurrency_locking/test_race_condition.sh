#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${SCRIPT_DIR}"

echo "============================================================"
echo "🏃‍♂️ Simulating Multi-Engineer State Lock Race Condition"
echo "============================================================"

# Launch Process 1 in background
echo "▶️ Launching Process 1 (Engineer Alice applying changes with 4s delay)..."
terraform apply -replace=time_sleep.slow_provisioning -auto-approve -lock-timeout=0s -no-color > proc1.log 2>&1 &
pid1=$!

# Wait 1 second so Process 1 acquires the state lock
sleep 1

# Launch Process 2 simultaneously against the same state
echo "▶️ Launching Process 2 (Engineer Bob applying changes concurrently)..."
terraform apply -replace=time_sleep.slow_provisioning -auto-approve -lock-timeout=0s -no-color > proc2.log 2>&1 &
pid2=$!

# Wait for both processes to terminate
set +e
wait "$pid1"
proc1_status=$?
wait "$pid2"
proc2_status=$?
set -e

echo "------------------------------------------------------------"
echo "📄 Process 1 Output Summary:"
if [[ "${proc1_status}" -ne 0 ]]; then
  echo "❌ Process 1 failed unexpectedly:"
  cat proc1.log
  exit 1
fi
grep -E "Apply complete|Creation complete" proc1.log || cat proc1.log

echo "------------------------------------------------------------"
echo "📄 Process 2 Output Summary (Expected: Lock Contention Collision):"
if [[ "${proc2_status}" -ne 0 ]] && grep -qi "Error acquiring the state lock" proc2.log; then
  echo "✅ Lock Contention Detected! Process 2 was safely halted by mutex locking:"
  grep -i -C 2 "lock" proc2.log || cat proc2.log
else
  echo "❌ Expected Process 2 to fail because of state-lock contention (exit ${proc2_status})."
  cat proc2.log
  exit 1
fi
echo "============================================================"
