# Kia Syros EV digital twin

## Current model

`SyrosEV_HighFidelity.slx` is the working high-fidelity model:

- native `Longitudinal Vehicle` road model;
- native `Simple Gear` reduction;
- native `PMSM (DQ0)` machine;
- current-controlled d-q inverter stage (two controlled current sources);
- pack-equivalent battery, DC-link capacitor, voltage/current sensors;
- MIDC reference with a Manual Switch (`MIDC_Test`) to disable the cycle;
- integrated distance display, scopes and logged signals;
- `model_check` healthy after the last simulation.

`SyrosEV_DigitalTwin.slx` is the earlier reduced-order model retained for reference.

## Pull status

Attempted `git pull --ff-only origin main`; the remote was already up to date.

## Assumed values

Unit 3 `13_Losses` and `14_dq_Model` are still WIP. The following values are assumed and must be replaced when those sheets are complete:

| Assumption | Value |
|---|---:|
| PMSM pole pairs | 4 |
| PM flux linkage | 0.065 Wb |
| PMSM Ld | 0.15 mH |
| PMSM Lq | 0.25 mH |
| PMSM stator resistance Rs | 10 mΩ |
| PMSM rotor inertia | 5 × 10⁻⁶ kg·m² |
| Inverter switching frequency | 10 kHz |
| DC-link capacitance | 1,000 µF |
| Battery cooling area | 2.0 m² |
| Battery heat-transfer coefficient | 10 W/(m²·K) |
| Pack initial SOC | 0.90 |

Workbook-derived values remain: 1,600 kg test mass, Cd 0.34, A 2.56 m², μ 0.01, wheel radius 0.33415 m, gear ratio 10, 126 kW / 255 N·m / 14,290 rpm, 109S2P, 129.2 Ah, 398.613 V nominal, 0.066352 Ω pack resistance, 1,040 J/(kg·K) cell heat capacity.

## Working switched drive

`SwitchedDrive.slx` is the validated IGBT/FOC drive. It is based on the native MathWorks two-level PWM controller and gate-driver path, not a hand-built comparator bank.

- native `Field-Oriented Current Controller`
- native two-level PWM generator and gate-driver subsystem
- `Converter (Three-Phase)` with IGBT settings `Vgt = 1`, `Vgt_off = -1`, device type 3
- native `PMSM`
- pack-equivalent battery and DC-link capacitor
- native `Simple Gear` and `Longitudinal Vehicle`

The torque sign was corrected by setting the gear to opposite-direction output and using the positive iq reference. A 0.05 s validation produced forward vehicle motion: **+0.597 m/s** maximum, with motor speed changing over the cycle.

The main `SyrosEV_HighFidelity.slx` remains the validated MIDC vehicle model using the PMSM d-q current-controlled inverter stage. The switched model is the higher-fidelity drive validation; MIDC speed control and the full 1,180 s cycle still need to be added to it.

## Verified result of the committed model

| Quantity | Result |
|---|---|
| MIDC duration | 1,180 s |
| Speed tracking RMSE | 0.281 m/s |
| Distance covered | 10.668 km (reference 10.667 km) |
| Pack voltage | 391.6–402.8 V |
| Discharge current | 0–105.6 A; regen to −63.6 A |
| SOC | 0.9000 → 0.8784 |
| Pack temperature | 298.15–298.29 K |

## Plots

`plot_high_fidelity_results.m` writes white-background, separate-subplot figures:

- `vehicle_tracking.png`
- `battery_state.png`
- `power_loss.png`
- `distance.png`
- `motor_drive.png`

Scope legends use signal names such as `MIDC reference speed`, `Vehicle speed`, `Motor torque command`, `Pack voltage`, `Discharge current`, `SOC`, `Pack temperature`, `Motor speed`, `DC power`, `Pack heat` and `Distance`.
