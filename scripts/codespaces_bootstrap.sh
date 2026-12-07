#!/usr/bin/env bash
# Strict free-tier bootstrap. It checks the workspace only; it does not install
# proprietary MathWorks software or create billable resources.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

echo "============================================================"
echo " Syros EV digital twin — Codespaces bootstrap"
echo "============================================================"
echo "Workspace: $ROOT"
echo "Machine:   2-core target / no prebuild / no MATLAB download"
echo ""

if [ ! -f "twin/SyrosEV_HighFidelity.slx" ]; then
  echo "ERROR: twin/SyrosEV_HighFidelity.slx is missing." >&2
  exit 1
fi
if [ ! -f "docs/data/run-24s.json" ]; then
  echo "ERROR: the static evidence bundle docs/data/run-24s.json is missing." >&2
  exit 1
fi

echo "[ok] Simulink model present"
echo "[ok] static evidence bundle present"
echo ""

echo "Free-tier guardrails"
echo "  included compute : 120 core-hours/month (2-core = 60 active hours)"
echo "  included storage : 15 GB-month/month"
echo "  idle timeout     : set to 30 minutes"
echo "  retention         : GitHub maximum is 30 days; 0–1 day is safer for storage"
echo "  prebuilds         : off"
echo "  payment method    : do not add one; quota exhaustion blocks use instead of billing"
echo ""

if command -v matlab >/dev/null 2>&1; then
  echo "[ok] MATLAB is on PATH"
  matlab -batch "fprintf('MATLAB %s\\n', version);" || true
else
  echo "[info] MATLAB is not installed in this container."
  echo "       MATLAB and Simulink are proprietary and are not bundled by this repo."
  echo "       Run: bash scripts/check_live_matlab.sh"
  echo "       Then: bash scripts/install_matlab.sh   (licensed installation required)"
fi
echo ""
echo "Next steps"
echo "  1. bash scripts/check_live_matlab.sh"
echo "  2. bash scripts/install_matlab.sh        # only with a MathWorks licence"
echo "  3. bash scripts/run_live_test.sh"
echo ""
echo "After the live test: stop and delete the Codespace."
echo "See CODESPACES.md for the full runbook."
