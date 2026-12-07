#!/usr/bin/env bash
# One-command Codespaces verification. Static checks always run; the actual
# Simulink test runs only when a licensed MATLAB is available.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

echo "============================================================"
echo " Syros EV — Codespaces verification"
echo "============================================================"
echo ""

test -f "twin/SyrosEV_HighFidelity.slx"
test -f "docs/data/run-24s.json"
echo "[ok] model and evidence bundle present"

if command -v node >/dev/null 2>&1; then
  node --check docs/app.js
  echo "[ok] site JavaScript syntax"
fi

if command -v python3 >/dev/null 2>&1; then
  python3 -m json.tool docs/data/run-24s.json >/dev/null
  echo "[ok] evidence JSON syntax"
fi

bash -n scripts/*.sh
echo "[ok] shell syntax"

if ! command -v matlab >/dev/null 2>&1; then
  cat >&2 <<'EOF'
[blocked] MATLAB is not installed in this Codespace.

The devcontainer is working for the repo and static site, but the actual
Simulink model cannot run without a licensed MATLAB/Simulink/Simscape install.
Use scripts/install_matlab.sh with your MathWorks entitlement, or run the
model in MATLAB Online:
  https://matlab.mathworks.com/
EOF
  exit 2
fi

echo "[ok] MATLAB found; checking licensed products"
bash scripts/check_live_matlab.sh
echo "[run] actual 2 s constant-speed Simulink test"
bash scripts/run_live_test.sh
echo "[ok] actual model run completed; see live-results/"
