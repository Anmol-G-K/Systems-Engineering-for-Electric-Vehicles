# Physics basis — real-data battery fault diagnosis

Companion document for `Class-stuff/AI_faultdetection_battery.m`.

This script does **not** generate raw cell signals. Every baseline window comes from data already in this repository. Fault labels are created by applying stated physical perturbations to those real windows. The result is a **bridge benchmark**, not experimental fault validation.

---

## 1. Real data sources

### 1.1 Measured HPPC pulse

- File: `23EEE361_Unit2_Team_Workbook.xlsx`, sheet `8_Pulse_Data`.
- Cell: CALB 58 Ah NMC pouch, public HPPC test, Zenodo DOI `10.5281/zenodo.22301764`.
- Conditions: 25 °C chamber, about 80 % SoC, 58 A discharge step for about 30 s followed by a long rest.
- Usable rows: 694 samples of time, current and voltage. Current step on at 119.56 s, off at 149.551 s.
- Temperature is not recorded in the pasted pulse. The script uses the stated chamber value, 25 °C.

This is a **representative** NMC cell, not the cell inside the Kia Syros EV pack. Kia does not publish its cell part number.

### 1.2 MIDC pack-model cell response

- File: `battery_model/results/EV_Battery_Pack_Simulation_Results.csv`.
- Source model: `battery_model/Batterymodel.m`, a 109S2P pack of representative LG E66a 64.6 Ah NMC pouch cells on the 1,181 s MIDC cycle.
- Columns used: `Time_s`, `CellCurrent_A`, `CellVoltage_V`, `CellTemperature_C`.
- This is a model-derived trace driven by the repository's measured/sourced cell parameters and the MIDC speed profile. It is **not** a vehicle measurement.

### 1.3 Parameters taken from the repository

| Quantity | Value | Source in repo |
|---|---:|---|
| Fitted HPPC ohmic resistance, $R_0$ | 1.21747 mΩ | `8_Fit!B15` |
| E66a datasheet DCIR | 1.37 mΩ at 50 % SoC, 25 °C | `5_Cell!B20` |
| Polarisation resistance, $R_1$ | 0.81165 mΩ | `8_Fit!B16` |
| RC time constant, $\tau$ | 24.971 s | `8_Fit!B14/B17` |
| RC capacitance, $C_1 = \tau/R_1$ | 30,765.8 F | `8_Fit!B18` |
| OCV–SoC proxy slope | 0.42 V per unit SoC | `Batterymodel.m` OCV breakpoints |
| Voltage temperature coefficient | −0.00035 V/K | `Batterymodel.m` |
| Rest-segment measurement noise | 0.025 mV rms | computed from `8_Pulse_Data` |

The rest noise is estimated as

$$
\sigma_V = \frac{\mathrm{std}\!\left(\Delta V_{\text{rest}}\right)}{\sqrt{2}},
$$

using samples where $|I|<0.1$ A and $t<110$ s. It is a measured noise floor, not a Gaussian assumption. The same noise is added to the model-derived MIDC voltage channel so both sources have a measurement channel.

---

## 2. Electrical basis

### 2.1 Ohmic resistance from the HPPC step

For a constant-current step, the instantaneous voltage change is ohmic:

$$
R_0 = \frac{|U_0 - U_{\text{thr}}|}{|I_{\text{thr}}|}.
$$

The workbook fit uses the on-step and off-step jumps and obtains $R_0 = 1.21747$ mΩ. The independent E66a datasheet DCIR is 1.37 mΩ. The two agree to about 11 %, which is reasonable for different cells of the same capacity class and different SoC/temperature points.

The polarisation branch follows $\tau = R_1 C_1$, with $R_1 = \Delta V_{\text{RC}}/I$ from the relaxation after the pulse.

### 2.2 Terminal voltage model used for fault injection

For a cell with open-circuit voltage $U_{\text{oc}}$, polarisation $v_p$ and current $I$ (discharge positive):

$$
V_{\text{cell}} = U_{\text{oc}} - v_p - I R_0 .
$$

Faults modify one of three things:

1. the physical cell state ($U_{\text{oc}}$, $R_0$, temperature),
2. the measured channel only (sensor bias),
3. the applied load transient (short-circuit-like event).

The script keeps measured voltage and underlying physical voltage as separate arrays. For a voltage sensor bias they diverge; for the other faults they change together.

---

## 3. Fault injection models

Let $r(t) = \mathrm{clip}\!\left((t-t_{\text{on}})/T_{\text{ramp}},0,1\right)$ be a linear onset ramp, with onset drawn inside the first 15–55 % of each 180 s window and $T_{\text{ramp}}=10$–35 s.

### 3.1 Normal

Unmodified real window: $V_{\text{meas}} = V_{\text{real}}$, $I = I_{\text{real}}$, $T = T_{\text{real}}$.

### 3.2 CellImbalance — effective capacity/SoC loss

A weak cell loses usable capacity. Over a fixed time window this appears as an SoC deficit and therefore an OCV deficit:

$$
\Delta SoC(t) = (0.02 + 0.06\,u)\,r(t), \qquad
\Delta V = -\left(\frac{dU_{\text{oc}}}{dSoC}\right)\Delta SoC(t),
$$

with $dU_{\text{oc}}/dSoC = 0.42$ V from the repository OCV proxy and $u\sim U(0,1)$. The voltage drop is applied to both physical and measured voltage.

### 3.3 IncreasedResistance — higher internal resistance

Extra series resistance scales with the real measured current:

$$
\Delta R = R_{0,\text{datasheet}}\,(0.5 + 2.0\,u), \qquad
\Delta V = -I_{\text{real}}(t)\,\Delta R\,r(t).
$$

This reproduces the main high-resistance signature: a larger voltage drop under load and a larger step change at current transitions. Severity is 0.5–2.5× the datasheet DCIR.

### 3.4 ThermalAnomaly — local heating

A first-order thermal rise with target $\Delta T_{\infty}=2+6u$ °C and time constant $\tau_{\text{th}}=20+30u$ s:

$$
\frac{d\,\Delta T}{dt} = \frac{\Delta T_{\infty} - \Delta T}{\tau_{\text{th}}},
\qquad
\Delta V = \alpha\,\Delta T,
$$

with $\alpha=-0.00035$ V/K. Temperature is a real measured channel on the MIDC trace and a constant 25 °C on the HPPC trace, so this fault is visible mainly on MIDC windows.

### 3.5 VoltageSensorBias — measurement fault

A step bias is added to the measured channel only:

$$
V_{\text{meas}}(t) = V_{\text{phys}}(t) + b\,\mathbf{1}_{\{t\ge t_{\text{on}}\}},
\qquad b = \pm(0.03 + 0.09\,u)\ \text{V}.
$$

No change is made to current, temperature or physical cell voltage. This is the only class where measured and physical voltage intentionally differ; the `05_fault_signatures` figure shows that split explicitly.

### 3.6 ShortCircuitLike — bounded transient

This is an illustrative transient, **not** a physical short-circuit simulation:

- extra current $I_{\text{extra}} = 8+15u$ A for 2–6 samples,
- voltage sag $\Delta V = I_{\text{extra}} R_{0,\text{measured}} (2+3u)$,
- thermal tail $\Delta T(t) = (1+2u)\exp\!\left(-(t-t_{\text{off}})/12\right)$ for 30 s after the pulse.

It is bounded well below the 297 A pulse rating of the E66a cell. The label describes the injected transient, not a validated fault mechanism.

---

## 4. Features and their physical meaning

Features are computed from measured channels only: voltage $V$, current $I$, temperature $T$ and time $t$.

| Feature | Physical basis |
|---|---|
| `VoltageSag_V` | maximum deviation from a robust moving-median voltage baseline |
| `PersistentOffset_V` | median residual; detects a step bias that persists |
| `ResidualRMS_V` | overall deviation from the local voltage trend |
| `ApparentResistance_mOhm` | robust $\Delta V/\Delta I$ at current transitions; HPPC-style ohmic proxy |
| `StepSag_V` | largest voltage jump at a current step |
| `RecoveryRatio` | voltage rise after current removal divided by the drop at current onset |
| `RestNoiseStd_V` | high-frequency noise during low-current samples |
| `VoltageSlope_mV_s` | linear voltage drift over the window |
| `VoltageRange_V` | total excursion of measured voltage |
| `CurrentRMS_A` | load severity |
| `CurrentPeakFactor` | peak-to-RMS ratio; pulse activity |
| `TemperatureMax_C` | hottest observed point |
| `TemperatureRise_C` | temperature excursion inside the window |
| `HeatProxy_W` | $I_{\mathrm{rms}}^2 R_0$ using the fitted HPPC resistance |
| `CurrentStepCount` | number of current transitions |

The original five classifiers — nearest centroid, bagged trees, RBF-SVM ECOC, KNN and a small feed-forward network — are unchanged. Only the data and features changed.

---

## 5. Split and evaluation protocol

- 100 windows per class, 600 windows total, 180 samples each.
- Each window is drawn entirely inside a 200 s block. Blocks with no current transition are excluded.
- Whole blocks are assigned to train or test, so **no raw sample appears in both splits**. This follows the source-grouping rule used for vehicle-level battery fault benchmarks and the overlap-leakage guidance for windowed time series.
- Verification on the committed run: 3 train blocks, 1 test block, 498 train / 102 test windows, 17 test windows per class, zero shared blocks.
- Standardization uses training statistics only. Confusion matrices use an explicit fixed class order.

Best held-out result on this bridge benchmark: **Bagged Trees, 82.35 % accuracy, 82.66 % macro-F1**. This number is not evidence of real-world diagnostic performance.

---

## 6. Limitations

1. No measured fault data exists in this repository. All fault labels are physics-based injections on healthy traces.
2. One HPPC pulse at one temperature and one SoC cannot cover the operating envelope.
3. The MIDC trace is model-derived, not measured; adding the HPPC noise floor makes it more realistic but does not make it experimental data.
4. Both sources are single-cell traces. There is no inter-cell voltage or temperature spread, so true cell-level imbalance cannot be observed. The `CellImbalance` class is an OCV-deficit proxy.
5. The HPPC cell (CALB 58 Ah) differs from the pack-model cell (LG E66a 64.6 Ah). Parameters are representative, not the exact Kia pack.
6. Windows within one block overlap. Within-block predictions are correlated; the split prevents cross-block leakage but does not create independent test samples.
7. Sensor bias magnitude is illustrative. No field failure distribution was available.
8. `ShortCircuitLike` is a bounded transient, not an electrochemical short-circuit model.

---

## 7. Reproducing

Run the script from MATLAB:

```matlab
run('Class-stuff/AI_faultdetection_battery.m')
```

Outputs:

- `BatteryFaultAI_RealData_Results.mat` — workspace snapshot including provenance
- `BatteryFaultAI_RealData_Metrics.csv` — classifier scores and data status
- `BatteryFaultAI_RealData_Provenance.csv` — source, window start, injection onset, severity, group
- `Class-stuff/figures/*.png` and `*.fig` — ten saved figures; no windows are displayed

All figures use `'Visible','off'` and are written with `exportgraphics` and `saveas`.

---

## 8. References

1. CALB HPPC data: Zenodo DOI [10.5281/zenodo.22301764](https://doi.org/10.5281/zenodo.22301764).
2. LG E66a cell data: [Battery Design](https://www.batterydesign.net/lg-e66a/) and [Batemo Cell Explorer](https://www.batemo.com/products/batemo-cell-explorer/lg-chem-e66a).
3. MathWorks, [Hybrid Pulse Power Characterization (HPPC) Parameter Estimation](https://www.mathworks.com/help/simscape-battery/ug/hppc-parameter-estimation-workflow.html).
4. Liu et al., [BATTERY FAULT: A Comprehensive Dataset and Benchmark for Battery Fault Diagnosis](https://proceedings.iclr.cc/paper_files/paper/2026/file/0d781fa5f639bf2caf728a68e9678362-Paper-Conference.pdf), ICLR 2026 — source grouping to prevent leakage.
5. Shi et al., [When 10,000 Windows Are Not 10,000 Tests](https://arxiv.org/html/2609.30721) — overlap and dependence in windowed time-series evaluation.
6. [Limited-Data Augmentation for Fault Diagnosis in Lithium-Ion Battery Energy Storage Systems](https://www.mdpi.com/2313-0105/11/7/248), *Batteries* 2025, 11(7), 248.
