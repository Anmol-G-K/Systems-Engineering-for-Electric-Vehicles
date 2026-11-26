# Kia Syros EV twin — assumptions and run definition

## Model

`SyrosEV_HighFidelity.slx` is the retained switched model:

- native `Longitudinal Vehicle` + `Simple Gear`;
- native `PMSM`;
- native `Field-Oriented Current Controller`;
- native two-level PWM generator and gate driver;
- `Converter (Three-Phase)` with IGBT switching;
- pack-equivalent battery, DC-link capacitor and sensors;
- `MIDC_Test`, speed PI, distance and thermal/SOC logging.

## Exact full-cycle run

| Setting | Value |
|---|---|
| MIDC duration | 1,180 s |
| PWM switching frequency | 10,000 Hz |
| PWM sample time `Ts` | 5 µs |
| Solver | `FixedStepAuto` |
| Fixed step | `Ts` = 5 µs |
| Total fixed steps | about 236,000,000 |
| StopTime | `twin.cycle.stopTime_s` |

This is an exact fixed-step switched run, not an average-value approximation. It is computationally large; the full run may take a long wall-clock time.

## Reduced run

`run_reduced_midc.m` performs the first reduced validation segment:

| Setting | Value |
|---|---|
| MIDC segment | 0-30 s |
| PWM switching frequency | 1,000 Hz |
| Fixed step | 0.1 ms |
| Simulation mode | accelerator |
| Saved model | still exact 10 kHz / 5 µs |

It writes `twin_reduced_results.mat`, `twin_reduced_summary.csv` and `figures_reduced/` (vehicle, battery and drive summaries). The completed 30 s run is archived in `REDUCED_RUN.md`; its trace is numerically unstable and is not a valid vehicle result. Use a finer switching/step ratio or an average-value converter for the next reduced validation.

## Unit 3 parameters

Unit 3 `13_Losses` and `14_dq_Model` are now integrated. The PMSM values are a calibrated representative set, not OEM data; `14_dq_Model` records the calibration and sources:

| Parameter | Value |
|---|---:|
| PMSM pole pairs | 4 |
| PM flux linkage | 0.07206 Wb |
| PMSM Ld | 81 µH |
| PMSM Lq | 181 µH |
| PMSM Rs | 20 mΩ |
| Motor peak phase current | 502.39 A |
| PMSM rotor inertia | 5 × 10⁻⁶ kg·m² (retained assumption) |
| Inverter switching frequency | 10 kHz |
| DC-link capacitance | 1,000 µF (retained assumption) |
| Battery cooling area | 2.0 m² (retained assumption) |
| Battery heat-transfer coefficient | 10 W/(m²·K) (retained assumption) |
| Pack initial SOC | 0.90 (retained assumption) |
| Inverter device | IGBT, `Vgt=1`, `Vgt_off=-1`, device type 3, detailed; Vce0 0.724 V, Rc 0.95 mΩ, Vd0 0.935 V, Rd 0.81 mΩ; Eon 17.5 mJ, Eoff 29 mJ, Erec 13 mJ at 450 A / 400 V |

Workbook-derived values: test mass 1,600 kg, Cd 0.34, A 2.56 m², μ 0.01, wheel radius 0.33415 m, gear ratio 10, 126 kW / 255 N·m / 14,290 rpm, 109S2P, 129.2 Ah, 398.613 V nominal, 0.066352 Ω pack resistance, 1,040 J/(kg·K).

## Controls and units

- Negative torque is allowed for regenerative braking. The idle deadband has been removed.
- MIDC reference is zero from 0 to 12 s by cycle definition; that is not an error.
- Distance is logged in km for the full 1,180 s cycle. A short validation segment should be read in metres, not km.
- `MIDC_Test` selects the MIDC reference; switching it to the other input disables the cycle.

## Scopes and figures

- Live Simulink Scope blocks are configured with `LayoutDimensions = [4 1]`, legends on, and `OpenAtSimulationStart = false`.
- A Simulink Scope viewer’s background and line colours follow the MATLAB theme; the block cannot guarantee a white viewer with four independent colours.
- `plot_high_fidelity_results.m` is the authoritative visual output: white background, one subplot per magnitude, a distinct explicit colour per subplot, and legends.
- Titles use the car name, **Kia Syros EV**, not a generic “high-fidelity” label.

## Logging

`twin_log` is logged at 1 s intervals to avoid a 236-million-sample data dump. It contains:

1. MIDC reference speed
2. vehicle speed
3. torque command
4. pack voltage
5. pack current
6. SOC
7. pack temperature
8. motor speed
9. DC power
10. distance (km)
11. pack heat
