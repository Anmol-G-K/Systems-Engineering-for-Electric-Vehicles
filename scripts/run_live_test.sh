#!/usr/bin/env bash
# Run a short, non-destructive live Simulink test in an existing licensed MATLAB.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if ! command -v matlab >/dev/null 2>&1; then
  echo "MATLAB is not on PATH. Run scripts/check_live_matlab.sh first." >&2
  exit 1
fi

mkdir -p live-results
echo "Starting 2 s constant-speed live Simulink test..."
echo "Expected output: live-results/live_test_*.mat and live-results/figures/"
matlab -batch "run('scripts/live_simulink_test.m')"
