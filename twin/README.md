# Kia Syros EV digital twin

`SyrosEV_DigitalTwin.slx` is a reduced-order Simulink/Simscape model built directly from the three Unit workbooks. The model reads the workbooks at initialisation; it does not keep a second copy of the parameters.

## Files

| File | Role |
|---|---|
| `SyrosEV_DigitalTwin.slx` | Simulink/Simscape model |
| `ev_digital_twin_init.m` | Reads the workbooks, builds the MIDC input and derived parameters |
| `README.md` | This note |

Open the model and run it; `InitFcn` calls `ev_digital_twin_init.m` automatically.

## Architecture

```text
Unit 1 MIDC speed/acceleration
        |
        v
Inverse road-load and inertia calculation  ---> traction force command
        |                                              |
        |                                              v
        |                                     Simscape translational mass
        |                                     (vehicle + reflected inertia)
        |                                              ^
        |                                              |
        |                                     road-load force source
        |
        v
motor torque / shaft power ---> efficiency chain ---> pack current command
                                                           |
                                                           v
                                              Simscape battery (pack equivalent)
                                                           |
                                                           v
                                              voltage, current, SOC, heat
                                                           |
                                                           v
                                              lumped thermal model
```

Physical domains in Simscape: electrical (battery, current source, voltage/current sensors) and translational mechanical (mass, force sources, motion sensor). Thermal and control calculations are Simulink signals.

## Data taken from the workbooks

| Workbook / sheet | Parameters used |
|---|---|
| Unit 1 `3_Dynamics` | test mass 1,600 kg, Cd 0.34, A 2.56 m², μ 0.01, ρ 1.2, g 9.81, wheel radius 0.33415 m, gear ratio 10, η_T 0.98, η_M 0.95, η_PC 0.98, chain efficiency 0.91238, usable energy 48.83 kWh |
| Unit 1 `3_MIDC` | 1,180 s speed profile and distance 10.667 km |
| Unit 1 `1_Specs` | motor 126 kW / 255 N·m / 14,290 rpm, charger 11 kW AC / 100 kW DC |
| Unit 2 `5_Cell` | 3.657 V nominal, 64.6 Ah, 1.37 mΩ DCIR |
| Unit 2 `6_Pack` | 109S2P, 129.2 Ah, 457.8 V max, 272.5 V min, 195.546 kg cells, 321 kg pack |
| Unit 2 `9_Thermal` | pack resistance 0.066352 Ω, cell cp 1,040 J/(kg·K), 7.974 Wh MIDC heat |
| Unit 3 `11_Inverter` | 10 kHz, cosφ 0.88, 650 V device class, 798.32 A device current |
| Unit 3 `12_PWM` | 400 V DC link, m = 0.9, mf = 15 |

## Equations used

Road load on the flat MIDC cycle:

$$
F_{road} = \tfrac12 \rho C_d A v^2 + \mu m g
$$

Required traction force with reflected inertia:

$$
F_{trac} = m_{eq}a + F_{road}, \qquad m_{eq}=m+J\frac{G^2}{r^2}
$$

Motor torque and shaft speed:

$$
T_{motor} = F_{trac}\frac{r}{G}, \qquad \omega_{motor}=v\frac{G}{r}
$$

Battery power and current:

$$
P_{mech}=T_{motor}\omega_{motor}, \qquad
P_{elec}=
\begin{cases}
P_{mech}/\eta_{chain}, & P_{mech}\ge 0\\
P_{mech}\eta_{chain}, & P_{mech}<0
\end{cases}
$$

Pack current command uses nominal pack voltage, avoiding an algebraic loop. The battery block is a pack-equivalent 109S2P model: 398.613 V nominal, 129.2 Ah, 0.066352 Ω.

Coulomb counting and lumped thermal model:

$$
SOC(t)=SOC_0-\frac{1}{3600Ah}\int I_{dis}dt
$$

$$
C_{th}\frac{dT}{dt}=I_{dis}^2R_{pack}-hA(T-T_{amb})
$$

## Verification run

| Quantity | Result |
|---|---|
| Simulation time | 1,180 s |
| Speed tracking RMSE | 0.263 m/s (max error 0.694 m/s) |
| Pack voltage | 394.75–402.97 V |
| Pack current | −65.7 to +58.2 A (positive discharge) |
| State of charge | 0.9000 → 0.8767 |
| MIDC battery energy | 1,043.76 Wh |
| MIDC consumption | 97.85 Wh/km |
| Pack heat | 7.973 Wh |
| Peak motor torque | 71.1 N·m |
| Peak shaft power | 28.7 kW |

The model reproduces the Unit 2 heat total to the workbook value and ends near the Unit 2 MIDC SoC of 0.8781. Its Wh/km is lower than Unit 1's 105.9 Wh/km because the reduced model uses a single efficiency chain and an equivalent inertia rather than the full Unit 1 loss bookkeeping.

## Assumptions and limits

- **Motor/inverter are system-level.** Unit 3 `13_Losses` and `14_dq_Model` are still blank, so a switched PMSM and d-q inverter cannot be parameterised yet. The model uses the Unit 1 efficiency chain and the Unit 3 voltage/current/PWM data as metadata.
- **One equivalent battery.** The 109S2P pack is collapsed into one pack-level battery block, not 218 individual cells. Cell-to-cell imbalance and distributed thermal gradients are outside this model.
- **Rotor inertia is assumed** as 0.05 kg·m², giving 1,644.8 kg equivalent mass.
- **Cooling conductance is assumed** as 20 W/K; replace it with the Unit 2 cooling calculation when available.
- **Flat road only.** MIDC grade is zero; the 8% grade case is not active.
- **Auxiliary load is zero**, matching the Unit 1 certified-cycle assumption.
- The thermal model is Simulink signal-level. The electrical and mechanical plants are Simscape physical networks.
- Unit 3 completion can replace the torque actuator with a PMSM and the current command with a switched inverter without changing the vehicle or battery interfaces.
