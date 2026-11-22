#import "@preview/cetz:0.5.0"

#set page(
  paper: "a4",
  margin: (x: 1.7cm, y: 1.6cm),
  header: [
    #set text(size: 8pt, fill: luma(100))
    EV Design Guide · Workbooks and Class Notes
    #h(1fr)
    T11 · Kia Syros EV
  ],
  footer: context [
    #set text(size: 8pt, fill: luma(100))
    Sourced study guide · Living document
    #h(1fr)
    Page #counter(page).display() of #counter(page).final().first()
  ],
)

#set text(font: "New Computer Modern", size: 9.3pt)
#set par(justify: true, leading: 0.52em)
#set heading(numbering: "1.1")
#show heading.where(level: 1): it => {
  v(0.6em)
  block(width: 100%, fill: rgb("#eef4fb"), inset: (x: 8pt, y: 5pt), radius: 3pt)[
    #text(size: 13pt, weight: "bold", it.body)
  ]
  v(0.3em)
}

#let note(body, title: "Note") = {
  block(
    width: 100%,
    fill: rgb("#f6f6f6"),
    stroke: (left: 3pt + rgb("#2f6f9f")),
    inset: (left: 10pt, rest: 7pt),
    radius: (right: 4pt),
  )[
    *#title.* #body
  ]
}

#let table2(cols, header, rows) = table(
  columns: cols,
  stroke: 0.4pt + luma(200),
  inset: (x: 5pt, y: 3.5pt),
  table.header(..header),
  ..rows,
)

// ---------------- PAGE 1 ----------------
#align(center)[
  #text(size: 19pt, weight: "bold")[EV Design Guide]
  #v(0.15em)
  #text(size: 11pt)[Workbooks 1 and 2 · Class notes · T11 · Kia Syros EV]
  #v(0.3em)
  #text(size: 8.5pt, fill: luma(100))[
    Version 2.0 · 22 Nov 2026 · Living guide · sourced from class PDFs and filled workbooks
  ]
]

#v(0.6em)

#note(title: "How to read this guide")[
  This guide uses short sentences. Each sentence gives one idea. Symbols are defined before use. Each number has a source tag. A tag in square brackets points to the source register in Section 8. Values marked assumed are teaching assumptions, not manufacturer data.
]

#v(0.7em)

== Formula sheet — page 1

#grid(
  columns: (1fr, 1fr),
  gutter: 0.8em,
  [
    #set text(size: 8.1pt)
    *Vehicle and drive cycle* \
    #table2(
      (auto, 1fr),
      ([*Name*], [*Formula*]),
      (
        [Wheel radius], [$ r = (R_"im" dot 25.4 \/ 2 + W dot "AR" \/ 100) \/ 1000 $],
        [Aero force], [$ F_"aero" = 1/2 rho C_d A v^2 $],
        [Roll force], [$ F_"roll" = mu m g cos(theta) $],
        [Grade force], [$ F_"grade" = m g sin(theta) $],
        [Traction force], [$ F_"trac" = m a + F_"aero" + F_"roll" + F_"grade" $],
        [Wheel power], [$ P_"wheel" = F_"trac" dot v $],
        [Wheel torque], [$ T_"wheel" = F_"trac" dot r $],
        [Chain efficiency], [$ eta = eta_T eta_M eta_"PC" $],
        [Battery power], [$ P_"batt" = P_"wheel" \/ eta + P_"aux" $],
        [Regen power], [$ P_"batt" = eta_"regen" P_"wheel" + P_"aux" $],
        [Speed from rpm], [$ v = ("rpm" dot r) \/(9.55 N) $ in m/s],
        [Energy], [$ E = integral P dif t, 1 " kWh" = 3.6 " MJ" $],
        [Consumption], [$ e = E \/ d $ in Wh/km],
        [0–100 bound], [$ t_"min" = 1/2 m v^2 \/(P_"peak" eta) $],
        [Gradeability], [$ sin(theta) = (T G eta_T \/ r - mu m g cos(theta)) \/(m g) $],
        [Six-step cycle], [$ v, a, F, P_"wheel", P_"batt", E $],
      ),
    )
  ],
  [
    #set text(size: 8.1pt)
    *Battery, BMS, heat, charging* \
    #table2(
      (auto, 1fr),
      ([*Name*], [*Formula*]),
      (
        [Usable energy], [$ E_"use" = E_"gross" dot "DoD" $],
        [Series cells], [$ N_s = V_"pack" \/ V_"cell" $],
        [Parallel cells], [$ N_p = Q_"pack" \/ Q_"cell" $],
        [Pack values], [$ V = N_s V_c, Q = N_p Q_c, E = N_s N_p V_c Q_c $],
        [Cell current], [$ I_"cell" = P_"batt" \/(V_"pack" N_p) $],
        [C-rate], [$ C = I \/ Q $],
        [Range], [$ R = E_"use" \/ e $],
        [Charge power], [$ P_"avg" = E (z_2 - z_1) \/ t $],
        [Coulomb SoC], [$ z = z_0 - integral eta I dif t \/(3600 Q_n) $],
        [Balancing], [$ t = Delta "SoC" dot Q \/ I_"bleed", I_"bleed" = V \/ R $],
        [Joule heat], [$ dot(Q) = I_"pack"^2 R_"pack", R_"pack" = R_0 N_s \/ N_p $],
        [Adiabatic rise], [$ Delta T = dot(Q) t \/(m c_p) $],
        [Coolant flow], [$ dot(m) = dot(Q) \/(c_"p,cool" Delta T_"cool") $],
        [Gibbs], [$ Delta G = -n F E, F = 96485 " C/mol" $],
        [Nernst slope], [$ "RT" \/(n F) = 25.69 " mV at 25 degC" $],
        [1RC model], [$ V_t = V_"OCV"(z) - I R_0 - V_1, tau = R_1 C_1 $],
        [HPPC fit], [$ R_0 = Delta V \/ Delta I, R_1 = V_1(t_"off")\/[I(1 - e^(-t_p \/ tau))] $],
      ),
    )
  ],
)

#v(0.4em)
#note(title: "Unit discipline")[
  Use SI units in every formula. The lecture notes give km/h ÷ 3.6 = m/s, mΩ / 1000 = Ω, minutes to hours for kWh/kW, and grade percent as $100 tan(theta)$ [M p. 2, p. 7]. The lecture slide that says km/h × 3.6 is a known slide error; the notes correct it [M p. 8].
]

#pagebreak(weak: true)

= Source key and scope

This guide uses only two kinds of evidence. First, the filled workbooks for this car [WB1, WB2]. Second, the class PDFs in `guide/ppt/` [M, U1, SE, U2-04, U2-06, U2-08]. Public web links already cited in the workbooks are kept with the workbook values. No value is presented as a manufacturer fact unless the workbook names its source.

#table2(
  (auto, 3fr),
  ([*Tag*], [*Source used in this guide*]),
  (
    [WB1], [23EEE361_Unit1_Team_Workbook_FILLED.xlsx — car specs, requirements, dynamics, sizing],
    [WB2], [23EEE361_Unit2_Team_Workbook.xlsx — Step 0, cell, pack, BMS, HPPC, heat, charging],
    [M], [23EEE361_MidTerm_Lecture_Notes_Units1-2.pdf — formula sheet p. 24, practice questions p. 27–28, worked examples],
    [U1], [1.Electric vehicle SYSTEM - unit 1.pdf — vehicle force slides 41–47, pack slides 64–65],
    [SE], [U1-02_Systems_Engineering_SRS_Simulation.pdf — SE engine p. 6, V-model p. 7, SRS p. 10–13, X-in-the-loop p. 17–19],
    [U2-04], [U2-04_Safety_Thermal_Storage_FuelCell.pdf — safety p. 5–8, heat p. 10–13, fuel cell p. 20–26],
    [U2-06], [U2-06_Pack_Design_Cell_Modelling_Figures.pdf — pack hierarchy p. 5, sizing p. 6, case study p. 7],
    [U2-08], [U2-08_Battery_Safety_Thermal_Runaway_Testing_Figures.pdf — runaway chain p. 5–9],
  ),
)

= Systems engineering foundation

The class defines an EV as a system of systems: battery, BMS, inverter, motor, thermal system, charger and vehicle controller interact to decide range, performance, safety and cost [M p. 6]. The SE engine has 17 technical processes grouped into system design, product realisation and technical management [SE p. 6].

The V-model has a top-down left side and a bottom-up right side. Vehicle requirements flow down to architecture, subsystem design and implementation. Tests flow up from unit tests to vehicle validation [M p. 6, SE p. 7]. Traceability is bidirectional. A child requirement such as motor torque or battery kWh traces up to gradeability or range. A change in the parent requirement shows which child requirements must change [SE p. 13].

A good "shall" requirement is unique, quantitative, measurable, verifiable and traceable. It states what is needed, not how to implement it [M p. 6, SE p. 12]. Requirement types are functional, performance, interface and cross-cutting. The class examples are: the BMS shall open the main contactors when any cell voltage exceeds the upper limit; the vehicle shall reach 100 km/h in at most 10 s at 80% SoC; the pack shall report cell voltages over CAN at 500 kbit/s; the REESS shall meet AIS-038 Rev 2 [M p. 6, SE p. 11].

#figure(
  cetz.canvas({
    import cetz.draw: *
    set-style(stroke: 0.6pt + luma(80), fill: rgb("#eef4fb"))
    rect((0, 2.4), (2.5, 3.1), radius: 2pt)
    content((1.25, 2.75), text(size: 8pt)[Vehicle requirements])
    rect((0, 1.3), (2.5, 2.0), radius: 2pt)
    content((1.25, 1.65), text(size: 8pt)[Architecture])
    rect((0, 0.2), (2.5, 0.9), radius: 2pt)
    content((1.25, 0.55), text(size: 8pt)[Component design])
    line((1.25, 2.4), (1.25, 2.0), mark: (end: ">"))
    line((1.25, 1.3), (1.25, 0.9), mark: (end: ">"))
    rect((4.0, 0.2), (6.5, 0.9), radius: 2pt, fill: rgb("#f3f8f3"))
    content((5.25, 0.55), text(size: 8pt)[Unit tests])
    rect((4.0, 1.3), (6.5, 2.0), radius: 2pt, fill: rgb("#f3f8f3"))
    content((5.25, 1.65), text(size: 8pt)[System integration])
    rect((4.0, 2.4), (6.5, 3.1), radius: 2pt, fill: rgb("#f3f8f3"))
    content((5.25, 2.75), text(size: 8pt)[Vehicle validation])
    line((5.25, 0.9), (5.25, 1.3), mark: (end: ">"))
    line((5.25, 2.0), (5.25, 2.4), mark: (end: ">"))
    line((2.5, 0.55), (4.0, 0.55), mark: (end: ">"))
  }),
  caption: [V-model. Design flows down. Verification flows up. Based on class V-model [SE p. 7].],
) <fig-vmodel>

Simulation maturity increases from MIL to HIL. MIL uses a controller model and a plant model. SIL runs generated code on a desktop. PIL runs code on the target processor. HIL uses a real controller with a real-time plant emulator. HIL is useful for faults and edge cases before road tests [M p. 6, SE p. 17–18].

= Vehicle dynamics foundation

The class tractive-force equation has four resistances [U1 slides 41–44, M p. 7]:

$ F_"trac" = m a + 1/2 rho C_d A v^2 + mu m g cos(theta) + m g sin(theta) $

Wheel power is $P_"wheel" = F_"trac" v$. Wheel torque is $T_"wheel"=F_"trac" r$. Motor torque after the gear is $T_"wheel" \/(N eta_g)$ [U1 slide 43, M p. 8]. Drive-cycle work uses six steps: speed and acceleration; forces; traction force; wheel power; battery power with regeneration; energy sum and Wh/km [M p. 9].

The lecture gives grade definitions and a corrected conversion rule. Grade 8% means $tan(theta)=0.08$, so $theta=tan^(-1)(0.08)=0.0798$ rad, about 4.57 degrees. For small angles, $sin(theta) approx tan(theta)$ [U1 slide 42, M p. 7]. The notes explicitly correct the slide that multiplies km/h by 3.6 [M p. 8].

== Class worked example — road load, checked

Class data: $m=1500$ kg, $mu=0.012$, $C_d A=0.65$ m², $rho=1.2$ kg/m³, $r_w=0.30$ m, $N=9$, $eta_g=0.95$ [M p. 8].

#table2(
  (auto, auto, auto),
  ([*Case*], [*Result*], [*Check*]),
  (
    [100 km/h level], [F = 477.5 N, P = 13.26 kW], [Frr 176.6 N + Fad 300.9 N],
    [140 km/h level], [F = 766.4 N, P = 29.80 kW], [40% more speed needs 2.25× power],
    [10% grade at 30 km/h], [F = 1667 N, P = 13.89 kW], [Tw 500.1 N·m, Tm 58.5 N·m],
  ),
)

These numbers were recomputed from the class data and match the printed example [M p. 8]. They are teaching assumptions, not T11 car data.

= Battery, BMS and safety foundation

Pack sizing follows the class hierarchy cell → module → pack → vehicle integration. Seven requirement groups guide the design: energy, power, voltage, thermal, packaging, life and charging [U2-06 p. 5]. Series cells set voltage. Parallel cells set capacity. Total energy is $N_s N_p V_"cell" Q_"cell"$ [M p. 10, U2-06 p. 6].

A useful class warning comes from U2-06 p. 6. Dividing total energy by cell energy gives the total cell count, not $N_p$. After $N_s$ is fixed from voltage, $N_p$ must be found from required capacity divided by cell capacity. The deck marks the original slide calculation as wrong. This is exactly why the guide separates $N_s$ and $N_p$ in the formula sheet.

BMS functions are cell voltage, current and temperature measurement; protection; SoC/SoH estimation; power limits; balancing; thermal control; isolation monitoring; diagnostics and communication [M p. 15]. A modular BMS uses cell-monitoring units and a master over isoSPI. The class example AFE is the LTC6813-1 with 18 cell channels and total error up to 2.2 mV [M p. 15]. CAN is used between BMS, vehicle controller, inverter and charger. isoSPI is used inside the pack. PLC over control pilot is used for CCS [M p. 16].

Thermal safety is a chain. Causes such as manufacturing faults, ageing and abuse lead to gassing, plating, separator penetration and internal shorts. The result can be fire or explosion. The BMS keeps cells inside voltage, current and temperature limits and opens contactors when a limit is violated [U2-04 p. 5, U2-08 p. 5–6]. Heat is computed as $dot(Q)=I_"pack"^2 R_"pack"$. Adiabatic rise is $Delta T = dot(Q)t \/(m c_p)$ [M p. 19–20]. The class operating window is +15 °C to +30 °C, and fast charging below 5 °C is flagged as a lithium-plating risk [M p. 10, U2-04 p. 10].

Indian standards in the class material are AIS-038 Rev 2 for M and N vehicles, AIS-156 for L-category vehicles and IS 16893 for Li-ion cell tests. Pack tests include vibration, thermal shock, shock and crush, fire, external short circuit, overcharge, over-discharge, over-temperature and thermal propagation [U2-04 p. 8, M p. 19, U2-08 pp. 14–18]. Check the current notification before quoting dates.

= Question map and method

#table2(
  (auto, 1fr, 1fr),
  ([*Question asks for*], [*Values needed*], [*Formula from page 1*]),
  (
    [Force or power at a speed], [mass, Cd, A, μ, η, speed], [drag, roll, traction, power],
    [Top-speed check], [Vmax, wheel radius, gear, rpm], [rpm to speed, top-speed power],
    [Acceleration check], [mass, peak power, η, claimed time], [0–100 bound],
    [Grade check], [torque, gear, η_T, radius, mass, μ], [gradeability],
    [Range or Wh/km], [usable kWh, Wh/km, distance], [range, consumption],
    [Cell count], [pack voltage, pack kWh, cell V and Ah], [Ns, Np],
    [Cell current and C-rate], [battery power, pack voltage, Np, Ah], [Icell, C-rate],
    [Charging time], [usable kWh, SoC window, power], [average charge power],
    [Heat and temperature], [current, resistance, mass, cp], [Joule heat, ΔT],
    [SoC after a profile], [start SoC, current, time, Ah], [Coulomb counting],
    [RC parameters], [pulse voltage steps, current, τ], [HPPC fit],
  ),
)

#note(title: "Exam method from the class notes")[
  Write the formula first. Substitute with units. Box the answer [M p. 2]. Convert km/h to m/s, mΩ to Ω, g to kg and minutes to hours before substituting. State assumptions such as efficiency, DoD and SoC window [M p. 2, p. 26].
]

= Solved examples to copy the method from

== Class example — pack sizing

Class data: range 100 km, traction 20 Wh/km, auxiliaries 5 Wh/km, DoD 80%, nominal 60 V, cell 3.65 V / 15 Ah [M p. 10].

$ E_"trip" = (20 + 5) dot 100 = 2500 " Wh" $

$ E_"installed" = 2500 \/ 0.8 = 3125 " Wh" ≈ 3.2 " kWh" $

$ Q_"pack" = 3200 \/ 60 = 53.3 " Ah" \/ 15 = 3.56 → 4 P $

$ N_s = 60 \/ 3.65 = 16.4 → 16 S $

Result: 4P16S, 64 cells, $64 dot 3.65 dot 15 = 3.50$ kWh [M p. 10]. This is a class example, not the T11 pack.

== Class example — HPPC parameter fit

Class HPPC data: 100 A pulse, instant drops 2.4143 V and 2.4269 V, relaxation tau 33.68 s, $V_1(t_"off")=434.7$ mV, pulse length 30 s [M p. 17].

$ R_0 = (2.4143 \/ 100 + 2.4269 \/ 100) \/ 2 = 24.21 " mOhm" $

$ R_1 = 0.4347 \/[100(1-e^(-30 \/ 33.68))] = 7.37 " mOhm" $

$ C_1 = 33.68 \/ 0.00737 = 4568 " F" $

The notes report all three within 0.3% of published values [M p. 17]. This is the correct class method. It includes the pulse-length correction in $R_1$.

== Class example — heat at 50 kW DC

Reference vehicle: Tata Nexon EV Max, 104s8p LFP, $V_"pack"=332.8$ V, cell resistance 1.5–8 mΩ, cells 224.6 kg, $c_p=1130$ J/kg·K [M p. 20].

$ I_"pack" = 50000 \/ 332.8 = 150.2 " A" $

$ I_"cell" = 150.2 \/ 8 = 18.78 " A" = 1.25 C $

Class result: pack heat 0.44–2.35 kW; adiabatic rise over 56 min 5.8–31.1 K; coolant flow for 2.35 kW and 5 K rise about 0.138 kg/s [M p. 20].

== High fidelity example — T11 car from the workbooks

Car data come from WB1 and Step 0 of WB2. At steady 80 km/h the workbook uses $m=1600$ kg, $C_d=0.34$, $A=2.56$ m², $mu=0.010$, $rho=1.2$ kg/m³ and $eta=0.98 dot 0.95 dot 0.98=0.91238$ [WB1 3_Dynamics, WB2 Step 0].

#table2(
  (auto, auto, auto),
  ([*Quantity*], [*Value*], [*Source*]),
  (
    [Aerodynamic drag], [257.896 N], [WB1 3_Dynamics],
    [Rolling resistance], [156.960 N], [WB1 3_Dynamics],
    [Traction force], [414.856 N], [WB1 3_Dynamics],
    [Battery power], [10.104 kW], [WB1 3_Dynamics],
    [Battery use], [126.305 Wh/km], [WB1 3_Dynamics],
    [MIDC distance], [10.667 km], [WB1 3_MIDC],
    [MIDC consumption], [105.909 Wh/km], [WB1 3_Dynamics],
    [Predicted range], [461.05 km], [WB1 3_Dynamics],
  ),
)

MIDC consumption is $1129.775 \/ 10.667361 = 105.909$ Wh/km. Range is $48.83 \/ 0.105909 = 461.05$ km. The ARAI MIDC claim is 526 km [WB1 1_Specs]. The 12.35% gap is explained in WB1 R-ENER-01 as a cycle-average model versus a certification result.

Sizing check margins from WB1 4_Sizing are: 1.57 for top-speed power, 1.51 for 0–100 power, 4.33 for grade torque, 0.88 for battery energy and 1.90 for DC average power. The large grade margin comes from the 8% lecture target, not an oversized motor [WB1 4_Sizing].

T11 pack rebuild uses the representative LG E66a cell, 3.657 V and 64.6 Ah [WB2 5_Cell]. Then $N_s=round(400 \/ 3.657)=109$, $N_p=round(51400 \/(109 dot 3.657 dot 64.6))=2$, giving 218 cells, 398.6 V, 129.2 Ah and 51.50 kWh [WB2 6_Pack]. This is 0.20% above the published 51.4 kWh.

From the WB2 formulas and the fitted pulse: SoC used per MIDC is 0.020218, Coulomb-counting range is 422.1 km, pack Wh/kg is 160.125, $R_0$ fit is 1.217 mΩ and average MIDC pack heat is 24.31 W [WB2 6_Pack, 8_Fit, 0_MIDC, 7_BMS]. The trip plan gives one charging stop and 5.40 h total time [WB2 10_Charging].

#note(title: "Verification flag on R1")[
  WB2 8_Fit uses the simplified $R_1=Delta V_"RC" \/ I$. The class method [M p. 17] uses $R_1=V_1(t_"off")\/[I(1-e^(-t_p \/ tau))]$. For the T11 pulse, $t_p=29.991$ s and $tau=24.971$ s, so the factor is 0.699. The sheet gives $R_1=0.812$ mΩ and $C_1=30{,}766$ F. The class-corrected values are 1.161 mΩ and 21,509 F. Use the class method in an exam. State clearly which one a spreadsheet used.
]

= Practice question bank

The class notes give 18 short-answer, 9 long-answer and 15 numerical practice questions [M pp. 27–28]. The short questions test EV/ICE parts, single-speed gearbox, hybrid types, systems engineering, requirements, MIL/SIL/HIL, force equation, drive cycles, Gibbs, materials, ACIR/DCIR, SoC estimation, balancing, runaway, fuel-cell losses, CC–CV, pilot duty and AC/DC charging [M p. 27].

The long questions test EV vs ICE comparison, V-model with X-in-the-loop, tractive force and six-step cycle model, Li-ion working principle and Nernst, BMS architecture, HPPC identification, SoC/SoH, fuel-cell thermodynamics and chargers [M p. 27].

#table2(
  (auto, 1fr, auto),
  ([*ID*], [*Numerical target*], [*Main formula area*]),
  (
    [C1], [Force and power at 90 km/h level and 40 km/h on 6% grade], [forces],
    [C2], [Road angle and climbing force for 12% grade], [grade],
    [C3], [Gear ratio from rpm and top speed; motor torque], [speed, torque],
    [C4], [Pack sizing for 250 km at 140 Wh/km], [energy, Ns/Np],
    [C5], [Well-to-wheel efficiency EV vs ICE], [efficiency chain],
    [C6], [Acceleration, distance, force, power, recoverable energy], [kinematics, regen],
    [C7], [Gibbs, Nernst slope, voltage shift by decade], [electrochemistry],
    [C8], [Theoretical capacity of LiMn2O4], [capacity],
    [C9], [SoC after discharge and regen], [Coulomb counting],
    [C10], [R0, R1, C1 from a 50 A HPPC pulse], [1RC],
    [C11], [Balancing time and loss], [passive balancing],
    [C12], [Cell heat, pack heat, adiabatic rise], [thermal],
    [C13], [Fuel-cell efficiency and stack power], [polarisation],
    [C14], [Charging power, C-rate, pilot duty], [charging],
    [C15], [Supercapacitor bank sizing], [E = 1/2 C V²],
  ),
)

= Checks before an answer

- Write the formula before numbers [M p. 2].
- Convert units before substitution [M p. 2, p. 26].
- State every assumption: efficiency, DoD, SoC window, resistance basis [M p. 2].
- Name the cycle when quoting range and Wh/km [M p. 9].
- Say whether a cell is actual or representative [WB2 5_Cell].
- Use $N_s$ for voltage and $N_p$ for capacity. Do not confuse total cell count with $N_p$ [U2-06 p. 6].
- Use average charging power from the published SoC window and time, not peak power [M p. 23].
- For HPPC, state whether the pulse-length correction was used [M p. 17].

= Living document — update log

#table2(
  (auto, auto, 1fr, 2fr),
  ([*Ver*], [*Date*], [*Source*], [*Change*]),
  (
    [1.0], [18 Nov 2026], [WB1, WB2], [First guide],
    [1.1], [18 Nov 2026], [User review], [Question-solving method],
    [1.2], [18 Nov 2026], [Web check], [Grade cos(theta), regen note, minute rule],
    [2.0], [22 Nov 2026], [Class PDFs], [Added sourced SE, dynamics, BMS, safety, HPPC and PYQ foundations; flagged R1 deviation],
  ),
)

#note(title: "How to update")[
  Add the new PDF or workbook to the repository. Add a tag to the source key. Add one section with the same pattern: concept, formula, source, simple example, real example. Recompute every numeric claim. Update the formula sheet on page 1 before updating the body. Add a new version row.
]
