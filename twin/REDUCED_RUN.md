# Reduced switched run — 27 Nov 2026

## Settings

| Item | Value |
|---|---|
| Model | `SyrosEV_HighFidelity.slx` |
| Initialisation | `high_fidelity_init.m` (Unit 3 PMSM and converter values) |
| MIDC segment | 0–30 s |
| PWM frequency | 1,000 Hz |
| Fixed step | 0.1 ms |
| Simulation mode | accelerator |
| Saved model | exact 10 kHz / 5 µs configuration retained |

Command: `run(fullfile('twin','run_reduced_midc.m'))`

Wall-clock time: **442.2 s**.

## Recorded result

Source: `twin_reduced_summary.csv` and `figures_reduced/`.

| Metric | Value |
|---|---:|
| Distance | 0.01639 km |
| Net battery energy | 4,144.1 Wh |
| Apparent Wh/km | 252,830 Wh/km |
| Final SOC | 0.6007 |
| Maximum speed | 0.6326 m/s |
| Maximum torque command | 255 N·m |
| Maximum motor speed | 180.8 rpm |
| Maximum pack current | 4,490 A |
| Minimum pack voltage | 100.7 V |
| Maximum pack voltage | 512.6 V |
| Maximum pack temperature | 442.2 K |

## Result status: not physically valid

The 1 kHz / 0.1 ms reduced switched configuration is too coarse for the detailed converter and FOC loop. The recorded trace shows:

- pack current around 4.5 kA;
- pack voltage collapsing to ~100 V and reaching ~513 V;
- torque command saturated at ±255 N·m;
- vehicle speed oscillating around 0.45–0.63 m/s while the MIDC reference is 0–4.17 m/s;
- pack temperature rising to 442 K in 30 s.

These are numerical/control artefacts, not a valid Unit 3 vehicle result. The `.mat` file `twin_reduced_results.mat` is retained locally but is ignored by git; the CSV and figures are committed as evidence of the reduced run and its failure mode.

The saved model remains the exact 10 kHz / 5 µs configuration. A valid reduced run needs a finer switching/step ratio, an average-value converter, or the exact solver configuration.
