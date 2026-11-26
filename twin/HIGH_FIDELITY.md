# High-fidelity Syros EV twin

`SyrosEV_HighFidelity.slx` is the road/vehicle model requested in place of the earlier control-oriented translational-mass model.

## Files

| File | Role |
|---|---|
| `SyrosEV_HighFidelity.slx` | High-fidelity model |
| `high_fidelity_init.m` | Workbook-driven initialisation and MIDC input |
| `plot_high_fidelity_results.m` | Colored, legended result plots |
| `figures_high_fidelity/` | Generated PNGs |

## Native blocks used

| Domain | Block | Library |
|---|---|---|
| Road / vehicle | **Longitudinal Vehicle** | `sdl_lib/Tires & Vehicles/Longitudinal Vehicle` |
| Reduction | **Simple Gear** | `sdl_lib/Gears/Simple Gear` |
| Torque actuator | **Ideal Torque Source** | `fl_lib/Mechanical/Mechanical Sources/Ideal Torque Source` |
| Battery | **Battery** (pack equivalent) | `batteryecm_lib/Battery` |
| DC link | **Capacitor** | `fl_lib/Electrical/Electrical Elements/Capacitor` |
| Load | **Controlled Current Source** | `fl_lib/Electrical/Electrical Sources/Controlled Current Source` |
| Sensing | **Voltage Sensor**, **Current Sensor** | `fl_lib/Electrical/Electrical Sensors` |
| References / solver | **Electrical Reference**, **Solver Configuration** | `fl_lib`, `nesl_utility` |
| Control | `PID Controller`, gains, sums, transfer functions | Simulink |

The road model includes the native longitudinal vehicle, its internal non-slipping tyres, road-load coefficients, brake input, grade input and wind input. The gear is set to same-direction output; the vehicle axle is driven directly by the ideal torque source.

## Data mapping

| Workbook | Used for |
|---|---|
| Unit 1 `3_Dynamics` | mass 1,600 kg, Cd 0.34, A 2.56 m², μ 0.01, ρ 1.2, wheel radius 0.33415 m, G=10, η chain 0.91238 |
| Unit 1 `3_MIDC` | 1,180 s speed and acceleration |
| Unit 1 `1_Specs` | 126 kW / 255 N·m / 14,290 rpm |
| Unit 2 `6_Pack` | 109S2P, 129.2 Ah, 398.613 V nominal, 195.546 kg cells |
| Unit 2 `9_Thermal` | 0.066352 Ω pack resistance, 1,040 J/(kg·K), 298.15 K ambient |
| Unit 3 `11_Inverter` / `12_PWM` | 10 kHz, 400 V, 650 V device class, 798.32 A device current (metadata for the staged detailed converter) |

## Simulation result

| Quantity | Result |
|---|---|
| MIDC duration | 1,180 s |
| Speed tracking RMSE | 0.258 m/s |
| Vehicle speed | 0–25.05 m/s |
| Pack voltage | 391.6–402.8 V |
| Discharge current | 0–105.6 A; regen to −63.6 A |
| SOC | 0.9000 → 0.8784 |
| Pack temperature | 298.15–298.29 K |
| Battery energy | 1,004.32 Wh |
| Consumption | 94.15 Wh/km |

The model has three visible scopes with legends: vehicle speed/torque, battery voltage/current/temperature, and motor speed/DC power. `plot_high_fidelity_results.m` writes the same signals as colored PNGs.

## Current limitation

The native **Motor & Drive (System Level)** and **PMSM + Converter** path could not be made numerically stable with the road load in this MATLAB release, and Unit 3 `13_Losses` and `14_dq_Model` are still WIP. The working high-fidelity model therefore uses a native ideal torque actuator and a controlled DC current load, while keeping the road, gear, battery, DC-link and thermal fidelity. The detailed converter/PMSM blocks remain the next replacement once Unit 3 is complete.

`model_check` reports the model structurally healthy.
