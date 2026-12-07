# Kia Syros EV — digital twin

[![Digital twin lab](https://img.shields.io/badge/live-lab-ed6a36?style=flat-square)](https://anmol-g-k.github.io/Systems-Engineering-for-Electric-Vehicles/)
[![MATLAB](https://img.shields.io/badge/MATLAB-Simulink-0f9388?style=flat-square)](https://www.mathworks.com/products/simulink.html)
[![Simscape](https://img.shields.io/badge/Simscape-native-10212b?style=flat-square)](https://www.mathworks.com/products/simscape.html)
[![Pages](https://img.shields.io/badge/GitHub-Pages-2d74b8?style=flat-square)](https://anmol-g-k.github.io/Systems-Engineering-for-Electric-Vehicles/)

A Simscape-native traction-chain digital twin for the Kia Syros EV X-Line ER, built for **23EEE361 · Systems Engineering for EVs**.

**Live lab:** <https://anmol-g-k.github.io/Systems-Engineering-for-Electric-Vehicles/>

## Pages

| Page | Purpose |
|---|---|
| [`docs/index.html`](docs/index.html) | Landing page: choose a layer |
| [`docs/web-twin.html`](docs/web-twin.html) | Low-fidelity browser simulation: launch, cruise, grade, range |
| [`docs/evidence.html`](docs/evidence.html) | Recorded 0–24 s Simulink signals and Excel comparison |
| [`docs/local.html`](docs/local.html) | Detect local MATLAB and run the exact model |

## Local detector

The browser cannot inspect local applications. The repository includes small detectors that find MATLAB, check Simulink/Simscape and print the exact run command.

Windows:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/check_local_matlab.ps1
```

macOS / Linux:

```bash
bash scripts/check_local_matlab.sh
```

Add `-Run` or `--run` to execute the 2 s constant-speed model smoke test. Outputs go to the ignored `live-results/` directory.

## Model

- Saved model: [`twin/SyrosEV_HighFidelity.slx`](twin/SyrosEV_HighFidelity.slx)
- Run notes: [`twin/README.md`](twin/README.md)
- Assumptions: [`twin/ASSUMPTIONS.md`](twin/ASSUMPTIONS.md)
- Web data: [`docs/data/run-24s.json`](docs/data/run-24s.json)

The web twin is deliberately reduced-order. The exact Simulink model requires a licensed MATLAB/Simulink/Simscape installation; it is not a browser runtime.
