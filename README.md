# Kia Syros EV — digital twin

[![Digital twin lab](https://img.shields.io/badge/live-lab-ed6a36?style=flat-square)](https://anmol-g-k.github.io/Systems-Engineering-for-Electric-Vehicles/)
[![MATLAB](https://img.shields.io/badge/MATLAB-Simulink-0f9388?style=flat-square)](https://www.mathworks.com/products/simulink.html)
[![Simscape](https://img.shields.io/badge/Simscape-native-10212b?style=flat-square)](https://www.mathworks.com/products/simscape.html)
[![Pages](https://img.shields.io/badge/GitHub-Pages-2d74b8?style=flat-square)](https://anmol-g-k.github.io/Systems-Engineering-for-Electric-Vehicles/)
[![Codespaces](https://img.shields.io/badge/GitHub-Codespaces-80528b?style=flat-square)](CODESPACES.md)

A Simscape-native traction-chain digital twin for the Kia Syros EV X-Line ER, built for **23EEE361 · Systems Engineering for EVs**.

**Live lab:** <https://anmol-g-k.github.io/Systems-Engineering-for-Electric-Vehicles/>

- **Source model:** [`twin/SyrosEV_HighFidelity.slx`](twin/SyrosEV_HighFidelity.slx)
- **Run notes:** [`twin/README.md`](twin/README.md)
- **Assumptions:** [`twin/ASSUMPTIONS.md`](twin/ASSUMPTIONS.md)
- **Codespaces runbook:** [`CODESPACES.md`](CODESPACES.md)

The GitHub Pages site is a static presentation of the recorded 0–24 s artifact: actual telemetry, white-background diagnostic figures, the Excel comparison and a model/assumption trail. It does not execute Simulink.

A real live test requires licensed MATLAB/Simulink/Simscape. The Codespaces devcontainer is intentionally minimal and free-tier oriented; it does not bundle proprietary MathWorks software. See [`CODESPACES.md`](CODESPACES.md) for the 2-core, no-prebuild, no-payment-method setup and the live-test steps.

## Repository map

| Path | Purpose |
|---|---|
| `twin/` | Simulink model, init script, run artifacts, figures and comparison data |
| `docs/` | Static GitHub Pages site deployed by `.github/workflows/pages.yml` |
| `scripts/` | Codespaces preflight, licensed-install guidance and live test |
| `.devcontainer/` | Minimal Codespaces environment |
| `23EEE361_*_Workbook*.xlsx` | Unit 1–3 source workbooks |
| `battery_model/` | Earlier cell-level battery analysis |
| `guide/` | Typst guide and diagrams |

## Live test, short version

```bash
bash scripts/check_live_matlab.sh
bash scripts/run_live_test.sh
```

The test runs a 2 s constant-speed step, leaves the saved model unchanged, and writes `live-results/` (ignored by Git).

For the full Codespaces check, including the actual model run when MATLAB is available:

```bash
bash scripts/codespaces_verify.sh
```
