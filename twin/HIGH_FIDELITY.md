# High-fidelity Syros EV twin

`SyrosEV_HighFidelity.slx` is the road/vehicle model with a physical PMSM d-q plant and a current-controlled inverter stage.

## Files

| File | Role |
|---|---|
| `SyrosEV_HighFidelity.slx` | High-fidelity model |
| `high_fidelity_init.m` | Workbook-driven initialisation |
| `plot_high_fidelity_results.m` | Colored, legended result plots |
| `figures_high_fidelity/` | Generated PNGs |

## Native blocks used

| Domain | Block | Library |
|---|---|---|
| Road / vehicle | **Longitudinal Vehicle** | `sdl_lib/Tires & Vehicles/Longitudinal Vehicle` |
| Reduction | **Simple Gear** | `sdl_lib/Gears/Simple Gear` |
| Motor | **PMSM (DQ0)** | `ee_lib/Electromechanical/Permanent Magnet/PMSM (DQ0)` |
| Inverter stage | Two **Controlled Current Source** blocks (d/q current-fed inverter) | `fl_lib/Electrical/Electrical Sources/Controlled Current Source` |
| Battery | **Battery** (pack equivalent) | `batteryecm_lib/Battery` |
| DC link | **Capacitor** | `fl_lib/Electrical/Electrical Elements/Capacitor` |
| Battery load | **Controlled Current Source** | `fl_lib/Electrical/Electrical Sources/Controlled Current Source` |
| Sensing | **Voltage Sensor**, **Current Sensor** | `fl_lib/Electrical/Electrical Sensors` |
| MIDC toggle | **Manual Switch** | `simulink/Signal Routing/Manual Switch` |
| Distance | **Integrator**, gain and **Display** | Simulink |
| Control | `PID Controller`, gains, sums, transfer functions | Simulink |

The PMSM is a physical d-q machine model. The inverter is represented by controlled d/q current sources, not a switched IGBT bridge. Unit 3 `13_Losses` and `14_dq_Model` are still WIP.

## Data mapping

| Workbook | Used for |
|---|---|
| Unit 1 `3_Dynamics` | mass 1,600 kg, Cd 0.34, A 2.56 m², μ 0.01, ρ 1.2, wheel radius 0.33415 m, G=10, η chain 0.91238 |
| Unit 1 `3_MIDC` | 1,180 s speed and acceleration |
| Unit 1 `1_Specs` | 126 kW / 255 N·m / 14,290 rpm |
| Unit 2 `6_Pack` | 109S2P, 129.2 Ah, 398.613 V nominal, 195.546 kg cells |
| Unit 2 `9_Thermal` | 0.066352 Ω pack resistance, 1,040 J/(kg·K), 298.15 K ambient |
| Unit 3 `11_Inverter` / `12_PWM` | 10 kHz, 400 V, 650 V device class, 798.32 A device current |

### Assumed PMSM values (replace when Unit 3 is filled)

| Parameter | Value |
|---|---:|
| Pole pairs | 4 |
| PM flux linkage | 0.065 Wb |
| Ld | 0.15 mH |
| Lq | 0.25 mH |
| Rs | 10 mΩ |
| Rotor inertia | 5 × 10⁻⁶ kg·m² |

## MIDC test switch and distance

- `MIDC_Test` is a Manual Switch. Its default position uses the MIDC reference; switch it to the zero-speed input to disable the cycle.
- `Distance` integrates vehicle speed; `DistanceKm` converts to km and feeds `DistanceDisplay`, the log and the vehicle scope.
- Signal names now drive the scope legends: `MIDC reference speed (m/s)`, `Vehicle speed (m/s)`, `Motor torque command (N m)`, `Pack voltage (V)`, `Discharge current (A)`, `SOC`, `Pack temperature (K)`, `Motor speed (rad/s)`, `DC power (W)`, `Pack heat (W)` and `Distance (km)`.

## Simulation result

| Quantity | Result |
|---|---|
| MIDC duration | 1,180 s |
| Speed tracking RMSE | 0.281 m/s |
| Vehicle speed | 0–25.05 m/s |
| Pack voltage | 391.6–402.8 V |
| Discharge current | 0–105.6 A; regen to −63.6 A |
| SOC | 0.9000 → 0.8784 |
| Pack temperature | 298.15–298.29 K |
| Distance covered | 10.668 km (MIDC reference 10.667 km) |

`model_check` reports the model structurally healthy. Three visible scopes have legends enabled. The plot script writes:

- `vehicle_tracking.png`
- `battery_state.png`
- `power_loss.png`
- `distance.png`
- `motor_drive.png`
