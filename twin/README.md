# Kia Syros EV digital twin

## Current model

`SyrosEV_HighFidelity.slx` is the only retained model.

It contains:

- native `Longitudinal Vehicle` road model;
- native `Simple Gear` reduction;
- native `PMSM`;
- native `Field-Oriented Current Controller`;
- native two-level PWM generator and gate-driver subsystem;
- `Converter (Three-Phase)` with IGBT switching;
- three-phase current sensor, Clarke transform and rotor-angle feedback;
- pack-equivalent battery, DC-link capacitor and current/voltage sensors;
- MIDC reference, `MIDC_Test` Manual Switch, speed PI and torque limit;
- distance integrator and display;
- lumped battery thermal model and Coulomb-counting SOC;
- three white-background scopes: vehicle (4×1), battery (4×1), drive (4×1);
- combined `twin_log` with speed, torque, voltage, current, SOC, temperature,
  motor speed, DC power, distance and heat;
- individual logs: `sw_vehicle`, `sw_battery`, `sw_speed`, `foc_log`.

`high_fidelity_init.m` restores the workbook-derived parameters and the PWM workspace variables `fsw` and `Ts`.

## Configuration

| Item | Value |
|---|---|
| Init callback | `run('.../high_fidelity_init.m')` |
| Stop time | `twin.cycle.stopTime_s` (1,180 s) |
| Solver | `FixedStepAuto`, `FixedStep = Ts` |
| PWM frequency | 10 kHz |
| PWM sample time `Ts` | 5 µs |
| Reduced validation | `run_reduced_midc.m`: 1 kHz, 0.1 ms, 0–30 s |
| Converter | IGBT, `Vgt = 1`, `Vgt_off = -1`, device type 3, detailed |
| Gear | ratio 10, opposite direction |

## MIDC and scope behavior

- `MIDC_Test` is a Manual Switch. Its default position selects the MIDC cycle.
- `driveCycleSpeed` is zero from 0 to 12 s, so the MIDC reference will read exactly 0 when the 0.2 s validation run is used. Run past 12 s to see the first acceleration; the full cycle is 1,180 s.
- The 0.2 s stop time is a validation limitation of the 5 µs fixed-step switched converter, not a MIDC value.
- Scopes are 4x1 subplots, auto-open is disabled, legends are enabled, and block backgrounds are white.
- `plot_high_fidelity_results.m` writes white-background PNGs with one color per subplot.
- A ±0.5 m/s speed-error deadband prevents the PI from applying negative torque while the vehicle is stationary at the start of the MIDC cycle.

## Unit 3 parameters

Unit 3 `13_Losses` and `14_dq_Model` are now integrated. The PMSM values are a calibrated representative set, not OEM data; `14_dq_Model` records the calibration:

| Parameter | Value | Source |
|---|---:|---|
| PMSM pole pairs | 4 | Unit 3 `14_dq_Model` |
| PM flux linkage | 0.07206 Wb | Unit 3 `14_dq_Model` |
| PMSM Ld | 81 µH | Unit 3 `14_dq_Model` |
| PMSM Lq | 181 µH | Unit 3 `14_dq_Model` |
| PMSM stator resistance Rs | 20 mΩ | Unit 3 `14_dq_Model` |
| Motor peak phase current | 502.39 A | Unit 3 `14_dq_Model` / `13_Losses` |
| PMSM rotor inertia | 5 × 10⁻⁶ kg·m² | Assumption retained |
| Inverter switching frequency | 10 kHz | Unit 3 `11_Inverter` |
| DC-link capacitance | 1,000 µF | Assumption retained |
| Battery cooling area | 2.0 m² | Assumption retained |
| Battery heat-transfer coefficient | 10 W/(m²·K) | Assumption retained |
| Pack initial SOC | 0.90 | Assumption retained |
| Inverter device | IGBT; Vce0 0.724 V, Rc 0.95 mΩ, Vd0 0.935 V, Rd 0.81 mΩ; Eon 17.5 mJ, Eoff 29 mJ, Erec 13 mJ at 450 A / 400 V | Unit 3 `13_Losses` |

Workbook-derived values remain: 1,600 kg test mass, Cd 0.34, A 2.56 m², μ 0.01, wheel radius 0.33415 m, gear ratio 10, 126 kW / 255 N·m / 14,290 rpm, 109S2P, 129.2 Ah, 398.613 V nominal, 0.066352 Ω pack resistance, 1,040 J/(kg·K) cell heat capacity.

## Validation

| Check | Result |
|---|---|
| Structural check | healthy |
| Reference speed test | 5 m/s constant |
| Vehicle speed | **+0.597 m/s forward** in 0.1 s |
| Motor speed | −17.9 to 0 rad/s through the opposite-direction gear |
| FOC command | non-zero, converter conducting |

The three scopes are split into one magnitude per subplot with white block backgrounds, legends enabled and descriptive signal names. `plot_high_fidelity_results.m` writes the same signals as white-background PNGs with a distinct color per subplot.

## Removed files

The earlier reduced-order `SyrosEV_DigitalTwin.slx`, its init script, the duplicate `SwitchedDrive.slx`, recovery artifacts, stale figures and the old current-controlled-model plot script were removed. They remain available in git history.
