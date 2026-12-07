#!/usr/bin/env bash
# Verify a licensed MATLAB/Simulink installation before attempting a live run.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if ! command -v matlab >/dev/null 2>&1; then
  cat >&2 <<'EOF'
MATLAB is not on PATH in this Codespace.

This repository intentionally does not bundle or silently download MATLAB:
  - MATLAB and Simulink are proprietary MathWorks products.
  - A valid licence/activation is required.
  - A failed install can consume several GB of the 15 GB-month free storage quota.

Next:
  bash scripts/install_matlab.sh
or use MATLAB Online:
  https://matlab.mathworks.com/
EOF
  exit 1
fi

if [ -z "${MATLAB_LICENSE:-}" ] && [ -z "${MLM_LICENSE_FILE:-}" ]; then
  echo "[info] MATLAB_LICENSE / MLM_LICENSE_FILE is not set."
  echo "       A local activation may still work. The batch check below will confirm it."
fi

echo "Checking MATLAB licence, Simulink, Simscape and Stateflow..."
matlab -batch "fprintf('MATLAB %s\\n', version); v=ver; names=string({v.Name}); required={'Simulink','Simscape','Stateflow'}; for k=1:numel(required); if any(names==required{k}); fprintf('[ok] %s\\n', required{k}); else; error('Missing required product: %s', required{k}); end; end"
echo "[ok] MATLAB batch check completed."
