#!/usr/bin/env bash
# Detect a local MATLAB installation and suggest the exact model command.
# Use --run to execute the 2 s model smoke test.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

RUN=0
if [ "${1:-}" = "--run" ]; then
  RUN=1
fi

if [ ! -f "twin/SyrosEV_HighFidelity.slx" ]; then
  echo "ERROR: twin/SyrosEV_HighFidelity.slx not found in $ROOT" >&2
  exit 2
fi

MATLAB_BIN=""
if command -v matlab >/dev/null 2>&1; then
  MATLAB_BIN="$(command -v matlab)"
fi

if [ -z "$MATLAB_BIN" ]; then
  for candidate in \
    /Applications/MATLAB_R*.app/bin/matlab \
    /Applications/MATLAB_R*.app/Contents/MacOS/MATLAB \
    /usr/local/MATLAB/R*/bin/matlab \
    /opt/MATLAB/R*/bin/matlab \
    "$HOME/MATLAB"/R*/bin/matlab; do
    if [ -x "$candidate" ]; then
      MATLAB_BIN="$candidate"
      break
    fi
  done
fi

if [ -z "$MATLAB_BIN" ]; then
  cat <<'EOF'
MATLAB was not found on PATH or in the usual macOS/Linux locations.

Install or activate MATLAB with a MathWorks licence, then run this script again.
Download: https://www.mathworks.com/downloads/

No browser page can inspect your local MATLAB installation directly.
EOF
  exit 1
fi

echo ""
echo "MATLAB found: $MATLAB_BIN"
echo "Checking required products (Simulink, Simscape)..."
PRODUCT_CHECK="v=ver; n=string({v.Name}); req={'Simulink','Simscape'}; missing=req(~ismember(req,n)); if isempty(missing); disp('PRODUCTS_OK'); else; fprintf('MISSING:%s\n',strjoin(missing,',')); end"
if PRODUCT_OUTPUT="$("$MATLAB_BIN" -batch "$PRODUCT_CHECK" 2>&1)"; then
  printf '%s\n' "$PRODUCT_OUTPUT"
else
  printf '%s\n' "$PRODUCT_OUTPUT" >&2
  echo "MATLAB was found, but the product check failed. Check the licence." >&2
fi

cat <<EOF

Suggested command from the repository root:
  "$MATLAB_BIN" -batch "run('scripts/live_simulink_test.m')"

This runs the 2 s constant-speed model smoke test and writes live-results/.
EOF

if [ "$RUN" -eq 1 ]; then
  echo ""
  echo "Running the actual model..."
  "$MATLAB_BIN" -batch "run('scripts/live_simulink_test.m')"
else
  echo ""
  echo "Re-run with --run to execute the model:"
  echo "  bash scripts/check_local_matlab.sh --run"
fi
