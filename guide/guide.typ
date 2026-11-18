#import "@preview/cetz:0.5.0"

#set page(
  paper: "a4",
  margin: (x: 1.8cm, y: 1.7cm),
  header: [
    #set text(size: 8pt, fill: luma(100))
    EV Design Guide · Workbooks 1 and 2
    #h(1fr)
    T11 · Kia Syros EV
  ],
  footer: context [
    #set text(size: 8pt, fill: luma(100))
    Plain-language guide · Living document
    #h(1fr)
    Page #counter(page).display() of #counter(page).final().first()
  ],
)

#set text(font: "New Computer Modern", size: 9.5pt)
#set par(justify: true, leading: 0.55em)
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

#let step(n, title, body) = {
  block(
    width: 100%,
    inset: (x: 8pt, y: 4pt),
    stroke: (bottom: 0.4pt + luma(210)),
  )[
    *Step #n — #title* \
    #body
  ]
}

#let smalltable(cols, header, rows) = table(
  columns: cols,
  stroke: 0.4pt + luma(200),
  inset: (x: 6pt, y: 4pt),
  table.header(..header),
  ..rows,
)

// ---------------- PAGE 1 ----------------
#align(center)[
  #text(size: 19pt, weight: "bold")[EV Design Guide]
  #v(0.15em)
  #text(size: 11pt)[Workbooks 1 and 2 · T11 · Kia Syros EV]
  #v(0.3em)
  #text(size: 8.5pt, fill: luma(100))[
    Version 1.2 · 18 Nov 2026 · Living guide · updated as new workbooks arrive
  ]
]

#v(0.6em)

#note(title: "How to read this guide")[
  This guide uses short sentences. Each sentence gives one idea. Words are common. Symbols are defined before use. Steps show the input, the action, and the output. No step hides a calculation.
]

#v(0.7em)

== Formula sheet — page 1

#grid(
  columns: (1fr, 1fr),
  gutter: 1em,
  [
    #set text(size: 8.8pt)
    *Vehicle forces and power* \
    #smalltable(
      (auto, 1fr),
      ([*Name*], [*Formula*]),
      (
        [Wheel radius], [$ r = (R_"im" dot 25.4 \/ 2 + W dot "AR" \/ 100) \/ 1000 $],
        [Aero force], [$ F_"aero" = 1/2 rho C_d A v^2 $],
        [Roll force], [$ F_"roll" = mu m g $],
        [Grade force], [$ F_"grade" = m g sin(theta) $],
        [Traction force], [$ F_"trac" = m a + F_"aero" + F_"roll" + F_"grade" $],
        [Wheel power], [$ P_"wheel" = F_"trac" dot v $],
        [Chain efficiency], [$ eta = eta_T eta_M eta_"PC" $],
        [Battery power], [$ P_"batt" = P_"wheel" \/ eta + P_"aux" $],
        [Speed from rpm], [$ v = ("rpm" \/ G) dot 2 pi r \/ 60 dot 3.6 $],
        [Top-speed power], [$ P_"req" = (1/2 rho C_d A v^2 + mu m g) v \/ eta $],
      ),
    )
  ],
  [
    #set text(size: 8.8pt)
    *Battery, energy, checks* \
    #smalltable(
      (auto, 1fr),
      ([*Name*], [*Formula*]),
      (
        [Usable energy], [$ E_"use" = E_"gross" dot "DoD" $],
        [Series cells], [$ N_s = "round"(V_"pack" \/ V_"cell") $],
        [Parallel cells], [$ N_p = "round"(E_"gross" \/(N_s V_"cell" Q_"cell")) $],
        [Pack voltage], [$ V_"pack" = N_s V_"cell" $],
        [Pack capacity], [$ Q_"pack" = N_p Q_"cell" $],
        [Pack energy], [$ E_"pack" = N_s N_p V_"cell" Q_"cell" $],
        [C-rate], [$ C = I \/ Q $],
        [Range], [$ R = E_"use" \/("Wh"\/"km") $],
        [0–100 bound], [$ t_"min" = 1/2 m v^2 \/(P_"peak" eta) $],
        [Gradeability], [$ sin(theta) = (T G eta_T \/ r - mu m g cos(theta)) \/(m g) $],
        [Charge power], [$ P_"avg" = E_"use" dot Delta "SoC" \/ t $],
        [Heat], [$ Q = I^2 R $],
        [Coulomb SoC], [$ "SoC"_k = "SoC"_(k-1) - I_"cell" Delta t \/(3600 Q_"cell") $],
        [Gibbs energy], [$ Delta G = -n F E $],
        [R0 ohmic], [$ R_0 = Delta V \/(2 I) $],
        [R1 polarisation], [$ R_1 = Delta V_"RC" \/ I $],
        [C1 capacitance], [$ C_1 = tau \/ R_1 $],
      ),
    )
  ],
)

#v(0.5em)
#note(title: "Units and symbols")[
  Use SI units: metre, second, kg, watt, ampere, volt, joule. The workbooks report km/h and Wh/km. Convert before you calculate. $1 " kW for 1 s" = 1 \/ 3.6 " Wh"$. The battery-power line is for driving. In regen, battery power is $P_"wheel" eta + P_"aux"$. Symbols: $m$ test mass, $v$ speed, $rho$ air density, $C_d$ drag coefficient, $A$ frontal area, $mu$ rolling coefficient, $g$ gravity, $eta$ efficiency chain, $r$ wheel radius, $G$ gear ratio.
]

#pagebreak(weak: true)

= Design questions and the two workbooks

An exam question gives some values. It asks for one missing value. The workbooks show where those values come from. Use them as a map. Do not copy a whole sheet into an answer. Use the right equation with the right numbers.

#figure(
  cetz.canvas({
    import cetz.draw: *
    set-style(stroke: 0.6pt + luma(80), fill: rgb("#eef4fb"))
    rect((0, 3.0), (3.2, 3.8), radius: 2pt)
    content((1.6, 3.4), text(size: 9pt)[1 · Specs])
    rect((0, 1.8), (3.2, 2.6), radius: 2pt)
    content((1.6, 2.2), text(size: 9pt)[2 · Requirements])
    rect((0, 0.6), (3.2, 1.4), radius: 2pt)
    content((1.6, 1.0), text(size: 9pt)[3 · Dynamics + MIDC])
    rect((0, -0.6), (3.2, 0.2), radius: 2pt)
    content((1.6, -0.2), text(size: 9pt)[4 · Sizing])
    line((1.6, 3.0), (1.6, 2.6), mark: (end: ">"))
    line((1.6, 1.8), (1.6, 1.4), mark: (end: ">"))
    line((1.6, 0.6), (1.6, 0.2), mark: (end: ">"))
    line((3.2, -0.2), (4.0, -0.2), (4.0, 2.2), (3.2, 2.2), mark: (end: ">"))
    content((4.15, 1.0), text(size: 7.5pt)[results back])
  }),
  caption: [Car-level design chain. Car data lead to requirements. Dynamics and sizing test those requirements.],
) <fig-u1>

@fig-u1 gives the car-level map. Specs give data. Requirements give targets. Dynamics tests the targets on a drive cycle. Sizing checks the motor and battery. The results return to the requirements as PASS or CHECK.

#figure(
  cetz.canvas({
    import cetz.draw: *
    set-style(stroke: 0.5pt + luma(80), fill: rgb("#f3f8f3"))
    let bw = 1.7
    let bh = 0.72
    let labels = ("Step 0", "Cell", "Pack", "BMS", "HPPC fit", "Heat", "Charging")
    for i in range(7) {
      let x = i * 2.0
      rect((x, 1.4), (x + bw, 1.4 + bh), radius: 2pt)
      content((x + bw / 2, 1.76), text(size: 7pt, labels.at(i)))
      if i < 6 {
        line((x + bw, 1.76), (x + 2.0, 1.76), mark: (end: ">"))
      }
    }
    content((6.7, 0.6), text(size: 7.5pt, fill: rgb("#9a3b2f"))[10b: N/A for a BEV])
  }),
  caption: [Battery-level design chain. The car values enter once. Cell, pack, BMS, fit, heat and charging follow.],
) <fig-u2>

@fig-u2 gives the battery-level map. Step 0 holds the car values. The cell sets the pack. The pack sets the BMS and the heat. The HPPC pulse gives the cell model. Charging uses the same pack values. Activity 10b is for hybrid and fuel-cell teams.

#figure(
  smalltable(
    (auto, 1fr, 1fr),
    ([*Question asks for*], [*Values needed*], [*Formula from page 1*]),
    (
      [Force or power at a speed], [mass, Cd, A, μ, η, speed], [drag, roll, traction, power],
      [Top-speed check], [Vmax, wheel radius, gear, rpm], [speed from rpm, top-speed power],
      [Acceleration check], [mass, peak power, η, claimed time], [0–100 bound],
      [Grade check], [torque, gear, η_T, radius, mass, μ], [gradeability],
      [Range or Wh/km], [usable kWh, Wh/km, distance], [range, consumption],
      [Cell count], [pack voltage, pack kWh, cell V and Ah], [Ns, Np],
      [Pack capacity or energy], [Ns, Np, cell V and Ah], [pack voltage, capacity, energy],
      [C-rate], [current, capacity], [C = I / Q],
      [Charging time], [usable kWh, SoC window, power], [average charge power],
      [Heat and temperature rise], [current, resistance, mass, cp], [Q = I²R, ΔT],
      [SoC after a cycle], [start SoC, current, time, Ah], [Coulomb counting],
      [RC parameters], [pulse voltage steps, current, τ], [R0, R1, C1],
    ),
  ),
  caption: [Question map. Read the question. Pick the row. Use the formula.],
  kind: table,
) <tab-map>

= Method for any question

#step(1, "List the given values")[
  Write each given value with its unit. Convert km/h to m/s for dynamics. Keep kWh with kW for charging power, so divide minutes by 60 for time in hours. Use seconds for 1 s drive-cycle steps.
]

#step(2, "Name the missing value")[
  Write the symbol for the answer. Example: the question asks for $F_"trac"$ or $N_p$. One symbol keeps the work clear.
]

#step(3, "Choose one formula")[
  Use @tab-map. Start with the simplest formula that uses the given values. Do not mix two methods in one line.
]

#step(4, "Substitute with units")[
  Put the numbers into the formula. Keep units beside each number. Cancel units where you can.
]

#step(5, "Calculate and round")[
  Use a calculator. Keep three significant figures while working. Round the final answer to a sensible number of figures.
]

#step(6, "Check the size")[
  Ask if the answer makes sense. A force of 20,000 N for a small car at 50 km/h is wrong. A pack voltage near 400 V is right for this car.
]

#step(7, "Compare with a limit")[
  If the question gives a claim or target, find the margin. Margin is fitted value divided by required value. A value above 1 passes the arithmetic test.
]

#step(8, "Write one conclusion")[
  State the answer in one sentence. Name the unit. If the result differs from a claim, give one reason.
]

= Simple example — one idea at a time

Take a small car on a flat road at 50 km/h. Use round values. Let $m = 1500$ kg, $C_d = 0.30$, $A = 2.0$ m², $mu = 0.010$, $rho = 1.2$ kg/m³ and $eta = 0.90$. First change speed: $v = 50 \/ 3.6 = 13.89$ m/s.

$ F_"aero" = 1/2 dot 1.2 dot 0.30 dot 2.0 dot 13.89^2 = 69.4 " N" $

$ F_"roll" = 0.010 dot 1500 dot 9.81 = 147.2 " N" $

On a flat road, acceleration and grade are zero. So:

$ F_"trac" = 69.4 + 147.2 = 216.6 " N" $

$ P_"wheel" = 216.6 dot 13.89 = 3008 " W" = 3.01 " kW" $

$ P_"batt" = 3.01 \/ 0.90 = 3.34 " kW" $

This is the whole method. Find each force. Add them. Multiply by speed. Divide by efficiency. The high fidelity example uses the same steps with the real car data.

= High fidelity example — our workbook values

The car is the Kia Syros EV X-Line ER. The car data come from Unit 1. The cell data come from Unit 2. All numbers below match the filled workbooks.

== Vehicle state at steady 80 km/h

Use $m = 1600$ kg, $C_d = 0.34$, $A = 2.56$ m², $mu = 0.010$, $rho = 1.2$ kg/m³, $g = 9.81$ m/s² and $eta = 0.98 dot 0.95 dot 0.98 = 0.91238$. At 80 km/h, $v = 22.22$ m/s.

#figure(
  smalltable(
    (auto, auto, auto),
    ([*Quantity*], [*Value*], [*Unit*]),
    (
      [Aerodynamic drag], [257.896], [N],
      [Rolling resistance], [156.960], [N],
      [Traction force], [414.856], [N],
      [Wheel power], [9.219], [kW],
      [Battery power], [10.104], [kW],
      [Battery use at 80 km/h], [126.305], [Wh/km],
    ),
  ),
  caption: [Steady 80 km/h result from 3_Dynamics.],
  kind: table,
) <tab-hf80>

== MIDC cycle result

The MIDC sheet has 1,181 rows at 1 s steps. The distance is 10.667 km. The battery uses 1,129.775 Wh over one cycle.

$ "Wh/km" = 1129.775 \/ 10.667361 = 105.909 " Wh/km" $

$ R = 48.83 \/ 0.105909 = 461.05 " km" $

The claim is 526 km on ARAI MIDC. The model is $12.35%$ lower. The workbook marks R-ENER-01 as CHECK. The reason is stated in the sheet: a cycle-average loss model uses fixed efficiency and fixed rolling resistance. It does not use the full type-approval method.

== Sizing checks result

#figure(
  smalltable(
    (auto, auto, auto, auto),
    ([*Check*], [*Required*], [*Fitted*], [*Margin*]),
    (
      [1 · power at 180 km/h], [80.21 kW], [126 kW], [1.57],
      [2 · motor speed], [14,289 rpm], [14,290 rpm], [1.00],
      [3 · 0–100 power], [83.53 kW], [126 kW], [1.51],
      [4 · grade torque], [577 N·m], [2,499 N·m], [4.33],
      [5 · gradeability], [—], [52.7%], [—],
      [6 · base speed], [60.65 km/h], [—], [—],
      [7 · speed ratio], [2.97], [—], [—],
      [8 · battery energy], [55.73 kWh], [48.83 kWh], [0.88],
      [9 · C-rate], [2.77 C], [—], [—],
      [10 · DC average power], [52.59 kW], [100 kW], [1.90],
    ),
  ),
  caption: [Activity 4 results. A margin below 1 is explained, not hidden.],
  kind: table,
) <tab-checks>

@tab-checks shows two useful facts. The motor size follows acceleration. Checks 1 and 3 both give about 1.5. The battery size follows range. Check 8 is 0.88. Check 4 is large because the 8% grade is a mild lecture target, not because the motor is oversized.

== Cell and pack rebuild

The representative cell is the LG E66a. It is a 64.6 Ah, 3.657 V NMC pouch cell. It is not the cell inside the Kia pack. Kia does not publish that cell.

$ N_s = 400 \/ 3.657 = 109.4 -> 109 $

$ N_p = 51{,}400 \/(109 dot 3.657 dot 64.6) = 2.00 -> 2 $

$ V_"pack" = 109 dot 3.657 = 398.6 " V" $

$ Q_"pack" = 2 dot 64.6 = 129.2 " Ah" $

$ E_"pack" = 398.6 dot 129.2 = 51.50 " kWh" $

This is $0.20%$ above the published 51.4 kWh. The cell mass is 218 × 0.897 kg = 195.5 kg. The pack mass is 321 kg, derived in Unit 1. The cell-to-pack mass ratio is 61%.

The HPPC fit used a public 58 Ah NMC pulse at 25 °C. It gave $R_0 = 1.217$ mΩ, $R_1 = 0.812$ mΩ, $tau = 24.97$ s and $C_1 = 30{,}766$ F. The pack resistance estimate is $R_0 dot N_s \/ N_p = 0.0664$ Ω. The sheet notes that the HPPC cell is not the E66a.

= Checks on your answer

- Every given value has the right unit.
- Every formula has one method. No method is mixed with another.
- The answer has a unit and a sensible size.
- A margin is written as fitted value divided by required value.
- A claim that differs from the model has one clear reason.
- The cell is called representative when the maker does not name it.
- The cycle is named when a range is quoted. MIDC is not WLTP.
- The RC values name the dataset and the cell used for the pulse.

= Living document — update log

This guide changes when a new workbook or model arrives. Add a new row below. Keep the old rows. Use a new version number each time.

#figure(
  smalltable(
    (auto, auto, auto, 1fr),
    ([*Version*], [*Date*], [*Source*], [*Change*]),
    (
      [1.0], [18 Nov 2026], [Unit 1 and Unit 2 workbooks], [First guide: formula sheet, question method, simple and high fidelity examples],
      [1.1], [18 Nov 2026], [User review], [Removed workbook filling steps. Added question-solving method and question map. Fixed the second diagram],
      [1.2], [18 Nov 2026], [Web check of equations], [Added cos(theta) in grade formula, regen note and minute-to-hour rule],
      [], [], [], [],
    ),
  ),
  caption: [Update log. Add one row for each update.],
  kind: table,
) <tab-log>

#note(title: "How to update")[
  Add the new workbook to the repository. Read its START sheet first. Add one short section that follows the same pattern: purpose, inputs, method, one simple example, one real example. Update the version and date in @tab-log and in the header. Keep the formula sheet on page 1. If a formula changes, fix it on page 1 first.
]
