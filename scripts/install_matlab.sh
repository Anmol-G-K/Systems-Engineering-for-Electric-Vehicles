#!/usr/bin/env bash
# Deliberate guardrail: no unattended MathWorks download or licence bypass.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if command -v matlab >/dev/null 2>&1; then
  echo "[ok] MATLAB is already on PATH. Nothing to install."
  exit 0
fi

cat <<'EOF'
MATLAB / Simulink is not installed.

This script does not download MATLAB automatically. That is intentional:
  - MathWorks products are licensed, proprietary software.
  - A default MATLAB + Simulink + Simscape install is several GB and would
    consume the 15 GB-month Codespaces storage quota quickly.
  - Installation must use your own MathWorks entitlement.

Options, in order of preference
--------------------------------
1. MATLAB Online (no local install, no Codespaces storage):
   https://matlab.mathworks.com/
   Open twin/SyrosEV_HighFidelity.slx and run scripts/live_simulink_test.m.

2. Institution-managed MATLAB installation:
   Follow your university's MathWorks installation instructions in the
   Codespace. Point MATLAB at the licence server with:
       export MLM_LICENSE_FILE=port@licence-server
   or use a local activation.
   The MATLAB executable must be on PATH:
       command -v matlab

3. Do not add a payment method or a prebuild to work around this step.

After a licensed MATLAB is available:
  bash scripts/check_live_matlab.sh
  bash scripts/run_live_test.sh
EOF
exit 2
