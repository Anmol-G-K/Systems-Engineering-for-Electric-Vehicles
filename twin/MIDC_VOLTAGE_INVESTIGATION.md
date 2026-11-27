# MIDC 0–24 s: Excel reference vs reduced Simulink

Source: `23EEE361_Unit2_Team_Workbook.xlsx`, sheet `0_MIDC`, rows 0–24.

Comparison script: `twin/compare_midc_segment.m`
Plot: `twin/figures_reduced/midc_reference_comparison.png`
Data: `twin/midc_reference_comparison.csv`

## Result

| Quantity | Excel 0_MIDC | Reduced Simulink |
|---|---:|---:|
| Speed at 15 s | 4.17 m/s | 0 m/s (lags reference) |
| Speed at 24 s | 3.47 m/s | 4.17 m/s |
| Peak pack current | 20.9 A | 167.9 A |
| Final SOC | 0.89943 | 0.89634 |
| Minimum pack voltage | not recorded | 129.2 V |

The Simulink current is about **8× the Excel reference** over the same interval. The vehicle speed reaches the correct plateau but starts about 3 s late, so the transient energy is also wrong.

## Voltage-drop finding

- Correct pack series resistance from Unit 2: **0.066352 Ω**.
- At the logged 167.9 A, the expected IR drop is **11.1 V**, giving about **387 V** terminal voltage.
- The observed terminal voltage reaches **129.2 V**, a drop of **269 V**. That corresponds to roughly **4.1 kA** through 0.066 Ω, not 167.9 A.

The battery block has `R1 = 0.066352 Ω`, but also has `R1_dis = 2 Ω`, `R1_ch = 2 Ω`, `R1_T2 = 2.2 Ω`, and `R1_fade = 2.02 Ω`. The ~1.6 Ω apparent drop is consistent with a ~2 Ω resistance, not the 0.066 Ω pack value. `prm_dyn` is off and `prm_fade` is disabled, so the exact parameter actually being used needs to be confirmed in the block’s current mask state.

The 1 s log also aliases the switching current; the voltage minima may reflect high-frequency current pulses rather than the 1 s average. The fact that the current trace is 8× Excel and the voltage drop is far beyond the IR estimate means **the remaining fault is in the current/voltage logging or the inverter current loop**, not the 0.066 Ω pack resistance alone.

No claim is made that the electrical energy result is final until the battery resistance parameter and high-frequency current are resolved.
