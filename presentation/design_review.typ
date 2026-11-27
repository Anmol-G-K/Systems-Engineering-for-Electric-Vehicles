// ============================================================
// 23EEE361 · Team T11 · Kia Syros EV X-Line ER (51.4 kWh)
// Automotive Brochure Edition — Units 1, 2, and 3
// Compile: typst compile design_review.typ
// ============================================================

#import "@preview/touying:0.7.3": *
#import themes.metropolis: *
#import "@preview/cetz:0.5.0"
#import "@preview/lilaq:0.6.0" as lq

// ---------- brochure palette (light cream + automotive slate/teal/amber) ----------
#let ink    = rgb("#17212B")
#let navy   = rgb("#1B365D")
#let teal   = rgb("#0D7377")
#let amber  = rgb("#D99A3D")
#let paper  = rgb("#FAF8F3")
#let cardbg = rgb("#FFFFFF")
#let muted  = rgb("#5F6B7A")
#let rule   = rgb("#E2DDD2")
#let bad    = rgb("#B84A39")
#let goodc  = rgb("#2A7B57")

#show: metropolis-theme.with(
  aspect-ratio: "16-9",
  config-info(
    title: [Kia Syros EV — X-Line ER],
    subtitle: [2026 Technical Brochure · 51.4 kWh · 126 kW],
    author: [Team T11 · CB.EN.U4EEE23103 · CB.EN.U4EEE23139],
    institution: [23EEE361 Systems Engineering for EV],
    date: datetime(year: 2026, month: 11, day: 27),
  ),
  config-colors(
    primary: teal,
    primary-light: rgb("#B7D8D2"),
    secondary: navy,
    neutral-lightest: paper,
    neutral-light: muted,
    neutral-dark: navy,
    neutral-darkest: ink,
  ),
  header-right: none,
  footer: [KIA SYROS EV X-LINE ER (51.4 kWh) · TEAM T11 · ENGINEERING BROCHURE],
)

// ---------- clean sans-serif brochure typography ----------
#set text(font: ("Segoe UI", "Arial"), size: 12.5pt, fill: ink)
#set math.equation(numbering: none)
#show math.equation: set text(font: "New Computer Modern Math", size: 12.5pt)
#show math.equation.where(block: true): set block(above: 0.7em, below: 0.7em)
#show figure.caption: set text(size: 8.5pt, fill: muted)
#show figure.caption: set align(center)
#show table.cell: set align(center)
#show grid: set align(center)
#show figure.where(kind: table): set figure.caption(position: bottom)
#show figure: set block(breakable: false, above: 0.35em, below: 0.15em)
#show link: set text(fill: teal)
#show list: it => align(center)[#block(width: auto, align(left, it))]

// ---------- brochure components ----------
#let sl(title, body) = slide(
  title: block(width: 100%)[
    #text(font: ("Segoe UI", "Arial"), size: 18pt, weight: "bold", fill: navy)[#title]
  ],
  align: center + horizon,
)[
  #set text(font: ("Segoe UI", "Arial"), size: 12.5pt, fill: ink)
  #set par(leading: 0.62em, justify: false)
  #set align(center)
  #set list(indent: 0pt, body-indent: 0.4em)
  #show list: set list(spacing: 0.62em)
  #body
]

#let sltop(title, body) = slide(
  title: block(width: 100%)[
    #text(font: ("Segoe UI", "Arial"), size: 17pt, weight: "bold", fill: navy)[#title]
  ],
  align: center + horizon,
)[
  #set text(font: ("Segoe UI", "Arial"), size: 11pt, fill: ink)
  #set par(leading: 0.48em, justify: false)
  #set align(center)
  #body
]

#let pill(txt, bg: teal) = box(
  fill: bg,
  inset: (x: 8pt, y: 3pt),
  radius: 10pt,
)[#text(size: 8pt, weight: "bold", fill: white, tracking: 0.06em)[#txt]]

#let sheettag(body) = block(
  width: 100%,
  below: 0.55em,
  align(left)[#pill(body, bg: navy)]
)

#let card(title, body, accent: teal, pad: 8pt) = block(
  width: 100%,
  fill: cardbg,
  stroke: (top: 2.5pt + accent, rest: 0.6pt + rule),
  inset: pad,
  radius: 4pt,
)[
  #if title != none [
    #text(size: 8.5pt, weight: "bold", fill: accent, tracking: 0.05em)[#title]
    #v(0.2em)
  ]
  #set align(left)
  #body
]

#let kpi(val, label, sub, accent: teal) = block(
  width: 100%,
  fill: cardbg,
  stroke: (top: 3pt + accent, rest: 0.6pt + rule),
  inset: (x: 8pt, y: 7pt),
  radius: 4pt,
)[
  #text(size: 14.5pt, weight: "bold", fill: navy)[#val] \
  #text(size: 8pt, weight: "bold", fill: accent, tracking: 0.04em)[#label] \
  #text(size: 7.5pt, fill: muted)[#sub]
]

#let key(body) = text(fill: teal, weight: "bold")[#body]
#let warn(body) = text(fill: bad, weight: "bold")[#body]
#let good(body) = text(fill: goodc, weight: "bold")[#body]
#let cite(n) = super(text(size: 7.5pt, fill: teal, weight: "bold")[#n])

#let trail(rows) = block(
  fill: cardbg,
  stroke: 0.6pt + rule,
  radius: 4pt,
  inset: 8pt,
)[
  #table(
    columns: (1.1fr, 1.95fr, auto),
    align: center,
    stroke: none,
    fill: (x, y) => if y == 0 { navy.lighten(92%) } else if calc.odd(y) { paper.lighten(40%) } else { cardbg },
    inset: (x: 6pt, y: 5.5pt),
    table.header([*Parameter*], [*Formula & Substitution*], [*Result*]),
    ..rows.flatten(),
  )
]

#let chapter-spread(num, title, subtitle, img: none) = slide(
  config: config-page(fill: navy, header: none, footer: none, margin: 1.8em),
)[
  #set text(font: ("Segoe UI", "Arial"), fill: paper)
  #if img != none [
    #grid(
      columns: (1.05fr, 0.95fr),
      gutter: 1.4em,
      align: left + horizon,
      [
        #pill([CHAPTER #num], bg: amber)
        #v(0.6em)
        #text(size: 28pt, weight: "bold", fill: white)[#title]
        #v(0.4em)
        #line(length: 35%, stroke: 2.5pt + amber)
        #v(0.5em)
        #text(size: 13pt, fill: paper.transparentize(15%))[#subtitle]
      ],
      [
        #block(
          fill: paper,
          stroke: 1.5pt + amber,
          inset: 5pt,
          radius: 6pt,
        )[#image(img, width: 100%)]
      ],
    )
  ] else [
    #align(center + horizon)[
      #pill([CHAPTER #num], bg: amber)
      #v(0.5em)
      #text(size: 29pt, weight: "bold", fill: white)[#title]
      #v(0.45em)
      #line(length: 28%, stroke: 2.5pt + amber)
      #v(0.55em)
      #block(width: 72%)[#text(size: 13.5pt, fill: paper.transparentize(15%))[#subtitle]]
    ]
  ]
]

// ============================================================
// 1 · BROCHURE COVER
// ============================================================
#slide(config: config-page(header: none, footer: none, fill: paper))[
  #set text(font: ("Segoe UI", "Arial"), fill: ink)
  #grid(
    columns: (0.95fr, 1.05fr),
    gutter: 1.2em,
    align: left + horizon,
    [
      #pill([2026 KIA SYROS EV · TECHNICAL BROCHURE], bg: navy)
      #v(0.55em)
      #text(size: 32pt, weight: "bold", fill: navy)[Kia Syros EV]
      #linebreak()
      #text(size: 20pt, weight: "bold", fill: teal)[X-Line ER · 51.4 kWh]
      #v(0.3em)
      #line(length: 42%, stroke: 2.5pt + amber)
      #v(0.45em)
      #text(size: 11.5pt, fill: muted)[400 V Front-Wheel-Drive Electric SUV · Complete Vehicle Specs, Engineering Derivations & Drive-Cycle Results]
      #v(0.65em)
      #grid(
        columns: (1fr, 1fr),
        gutter: 0.5em,
        kpi([51.4 kWh], [BATTERY PACK], [48.83 kWh usable (95% DoD)], accent: teal),
        kpi([126 kW / 255 N·m], [FRONT PMSM], [0–100 in 8.1 s · 180 km/h], accent: amber),
        kpi([526 km], [ARAI MIDC], [Model: 105.9–107.7 Wh/km], accent: navy),
        kpi([100 kW DC], [FAST CHARGE], [10–80% in 39 min · CCS2], accent: teal),
      )
      #v(0.55em)
      #text(size: 9pt, fill: muted)[Team T11 · CB.EN.U4EEE23103 · CB.EN.U4EEE23139 · 27 Nov 2026]
    ],
    [
      #block(
        fill: cardbg,
        stroke: 0.8pt + rule,
        inset: 6pt,
        radius: 6pt,
      )[
        #image("images/syros_hero.jpg", width: 100%)
        #v(0.3em)
        #align(center)[#text(size: 8.5pt, fill: muted)[*X-Line ER (2026)* · 3,995 × 1,805 × 1,670 mm · ₹19,99,900 ex-showroom · Anantapur, India]]
      ]
    ],
  )
]

// ============================================================
// 2 · ARCHITECTURE SPREAD
// ============================================================
#sl([Inside the Kia Syros EV X-Line ER])[
  #sheettag[VEHICLE ARCHITECTURE · CHASSIS & POWERTRAIN]
  #grid(
    columns: (1.05fr, 0.95fr),
    gutter: 1.1em,
    align: center,
    [
      #block(
        fill: cardbg,
        stroke: 0.7pt + rule,
        inset: 5pt,
        radius: 6pt,
      )[
        #image("images/ev_chassis_cutaway.jpg", width: 100%)
        #v(0.25em)
        #grid(
          columns: (1fr, 1fr, 1fr),
          gutter: 0.4em,
          kpi([3,995 mm], [LENGTH], [2,550 mm wheelbase], accent: navy),
          kpi([197 mm], [CLEARANCE], [215/55 R17 · FWD], accent: teal),
          kpi([1,500 kg], [KERB MASS], [GVW 1,980 kg], accent: amber),
        )
      ]
    ],
    [
      #card([01 · VEHICLE & DYNAMICS (UNIT 1)], [
        46 specs (Kia official + 3rd-party media), ICE-vs-EV comparison (`₹0.79` vs `₹6.09/km`), 1,180 s MIDC (`105.91 Wh/km`), 10 sizing checks.
      ], accent: teal)
      #v(0.45em)
      #card([02 · 109S2P BATTERY & BMS (UNIT 2)], [
        LG E66a (`64.6 Ah`), `109S2P` rebuild (`51.50 kWh`), `7 × LTC6813-1` BMS, CALB HPPC 1-RC fit (`66.35 mΩ`), `4.15 kW` DC heat, CBE→BLR trip.
      ], accent: navy)
      #v(0.45em)
      #card([03 · INVERTER & IPMSM DRIVE (UNIT 3)], [
        BorgWarner iDM146 / Infineon `750V/820A` IGBT, SPWM vs SVPWM, `98.26%` eff., calibrated IPMSM d-q, MTPA envelope, `16_MIDC` (`107.68 Wh/km`).
      ], accent: amber)
    ],
  )
]

// ============================================================
// 3 · CHAPTER 01
// ============================================================
#chapter-spread("01", [Built on Facts.\nSized by Physics.], [Kia official specifications, verified 3rd-party data, vehicle dynamics, 1,180 s MIDC simulation, and 10 sizing checks.], img: "images/syros_hero.jpg")

// ============================================================
// 4 · UNIT 1 SPECS & DERIVATIONS
// ============================================================
#sl([Specifications & Key Vehicle Derivations])[
  #sheettag[UNIT 1 · SPECIFICATION SHEET (46 VALUES, 40 SOURCES)]
  #grid(
    columns: (1.15fr, 0.85fr),
    gutter: 1.0em,
    align: center,
    [
      #card(none, [
        #set text(size: 9pt)
        #table(
          columns: (1.05fr, auto, 1.35fr),
          align: center,
          stroke: none,
          fill: (x, y) => if y == 0 { navy.lighten(92%) } else if calc.odd(y) { paper.lighten(45%) } else { cardbg },
          inset: (x: 4pt, y: 2.5pt),
          table.header([*Parameter*], [*Value*], [*Source / Website*]),
          [Gross capacity], [51.4 kWh], [Kia brochure (official)#cite(1)],
          [Motor / torque], [126 kW / 255 N·m], [Kia brochure (official)#cite(1)],
          [AC / DC / Time], [11 kW / 100 kW / 39 min], [Kia brochure & manual#cite(1)],
          [GVW / Tyres], [1,980 kg / 215/55 R17], [Kia manual & brochure#cite(1)],
          [MIDC range], [526 km], [Kia brochure (ARAI MIDC)#cite(1)],
          [Chemistry / Layout], [NMC / 1 front PMSM / FWD], [Autocar India / CarWale#cite(5)],
          [Ground clearance], [197 mm], [Autocar India#cite(5)],
          [Drag coeff. $C_d$], [0.34], [Team-BHP review#cite(4)],
          [0–100 km/h], [8.1 s], [The Hindu (Kia claim)#cite(5)],
          [Pack V / Top speed], [400 V / 180 km/h], [Hyundai Creta EV (HT Auto)#cite(3)],
          [Usable / Kerb / $A$], [48.83 kWh / 1,500 kg / 2.56 m²], [Derived (formulas right)],
        )
      ], accent: teal, pad: 5pt)
    ],
    [
      #card([DERIVED PARAMETERS], [
        #set text(size: 10.5pt)
        - *Usable energy:* $51.4 times 0.95 = #key[48.83 kWh]$
        - *Kerb mass (3-method mean):* \
          $1980 - 390 = 1590$ kg (GVW−payload) \
          $1260 + 250 = 1510$ kg (ICE + EV delta) \
          $1260 + 321 - 180 = 1401$ kg (ICE + pack − PT) \
          $m_"kerb" = (1590+1510+1401)/3 = #key[1,500 kg]$
        - *Test mass:* $1500 + 100 = #key[1,600 kg]$
        - *Frontal area:* $0.85 times 1.805 times 1.670 = #key[2.562 m²]$
        - *Wheel radius:* $(17 times 25.4/2 + 215 times 0.55)/1000 = #key[0.33415 m]$
        - *Max motor rpm ($G=10$):* $#key[14,290 rpm]$
      ], accent: amber)
    ],
  )
]

// ============================================================
// 5 · EV VS ICE COMPARISON
// ============================================================
#sl([Electric vs Petrol: Syros EV vs Syros 1.0 T-GDi])[
  #sheettag[UNIT 1 · EV vs ICE (HTX (O) 1.0 T-GDi 7DCT)]
  #grid(
    columns: (1.05fr, 0.95fr),
    gutter: 1.0em,
    align: center,
    [
      #card(none, [
        #set text(size: 9.8pt)
        #table(
          columns: (1.1fr, auto, auto, auto),
          align: center,
          stroke: none,
          fill: (x, y) => if y == 0 { navy.lighten(92%) } else if calc.odd(y) { paper.lighten(45%) } else { cardbg },
          inset: (x: 4pt, y: 3pt),
          table.header([*Metric*], [*Syros EV*], [*Syros ICE*], [*Source*]),
          [Kerb weight], [1,500 kg], [1,260 kg], [Derived / Autocar#cite(5)],
          [Peak power], [126 kW], [88.3 kW], [Kia brochures#cite(1)],
          [Peak torque], [255 N·m], [172 N·m], [Kia brochures#cite(1)],
          [0–100 km/h], [8.1 s], [12.06 s], [The Hindu / Autocar#cite(5)],
          [Ex-showroom], [₹19.999 L], [₹14.999 L], [Kia price list#cite(2)],
          [Running cost], [#key[₹0.79/km]], [₹6.09/km], [Derived right],
        )
      ], accent: navy, pad: 6pt)
    ],
    [
      #card([RUNNING COST WORKING], [
        - *EV:* $(51.4" kWh" / 526" km") times ₹8.10/"kWh" = #key[₹0.79/km]$ (TNERC EV tariff).
        - *ICE:* ₹101.50/L ÷ 16.67 km/L $= #warn[₹6.09/km]$ (7.7× higher).
      ], accent: teal)
      #v(0.4em)
      #card([27 SUBSYSTEM CHANGES], [
        #key[6 Common] (doors, wheels, suspension, EPS, wipers, mirrors) · #key[7 Modified] (body +16 L frunk, regen brakes, 10.2 L cooling, HVAC) · #warn[5 Removed] (998 cc engine, 45 L tank, 7DCT, ECU, fuel pump) · #key[9 Added] (PMSM, inverter, 51.4 kWh pack, OBC, CCS2, LDC, VCU, HV interlock, ADAS L2).
      ], accent: amber)
    ],
  )
]

// ============================================================
// 6 · DYNAMICS & MIDC
// ============================================================
#sl([Real-World Drive Cycle: 1,180 s MIDC Performance])[
  #sheettag[UNIT 1 · VEHICLE DYNAMICS & MIDC (MoRTH / CMVR / TAP-115/116)]
  #grid(
    columns: (0.92fr, 1.08fr),
    gutter: 1.0em,
    align: center,
    [
      #card([TRACTION & RANGE EQUATIONS], [
        #set text(size: 10.5pt)
        $ F_"trac" = m a + 1/2 rho C_d A v^2 + mu m g cos theta + m g sin theta $
        $ eta = eta_T eta_M eta_"PC" = 0.98 times 0.95 times 0.98 = #key[0.9124] $
        $ P_"batt" = (F_"trac" v)/eta quad ("traction"), quad quad P_"batt" = F_"trac" v dot eta quad ("regen") $
        $ e_"MIDC" = (1129.77" Wh")/(10.6674" km") = #key[105.91 Wh/km] $
        $ R_"pred" = (48.83 times 1000)/105.9095 = #key[461.05 km] quad ("vs 526 km: " #warn[-12.35%]) $
      ], accent: teal)
      #v(0.35em)
      #grid(
        columns: (1fr, 1fr),
        gutter: 0.45em,
        kpi([1,302.3 Wh], [TRACTION], [Braking: 326.2 Wh], accent: navy),
        kpi([5 PASS · 1 CHECK], [REQUIREMENTS], [R-ENER-01: 461 vs 526 km], accent: amber),
      )
    ],
    [
      #let midc = csv("data/midc.csv").slice(1)
      #let mt = midc.map(r => float(r.at(0)))
      #let mv = midc.map(r => float(r.at(1)))
      #let mp = midc.map(r => float(r.at(2)))
      #card([MIDC SPEED & BATTERY POWER (EXCEL `3_MIDC`)], [
        #set text(size: 8pt)
        #lq.diagram(
          width: 100%, height: 3.45cm, cycle: (teal,),
          xaxis: (ticks: (0, 300, 600, 900, 1200), subticks: none),
          yaxis: (ticks: (0, 30, 60, 90)),
          xlabel: [time (s)], ylabel: [speed (km/h)],
          lq.plot(mt, mv, color: teal, stroke: teal + 1pt),
        )
        #v(0.2em)
        #lq.diagram(
          width: 100%, height: 3.45cm, cycle: (amber,),
          xaxis: (ticks: (0, 300, 600, 900, 1200), subticks: none),
          yaxis: (ticks: (-30, -15, 0, 15, 30)),
          xlabel: [time (s)], ylabel: [P_batt (kW)],
          lq.plot(mt, mp, color: amber, stroke: amber + 1pt),
          lq.plot((0, 1200), (0, 0), mark: none, stroke: (paint: muted, thickness: 0.6pt, dash: "dashed")),
        )
      ], accent: navy, pad: 6pt)
    ],
  )
]

// ============================================================
// 7 · SIZING CHECKS
// ============================================================
#sl([10-Point Powertrain & Battery Sizing Audit])[
  #sheettag[UNIT 1 · COMPONENT SIZING (4_Sizing)]
  #grid(
    columns: (0.95fr, 1.05fr),
    gutter: 1.0em,
    align: center,
    [
      #card([SIZING MARGIN (FITTED ÷ REQUIRED)], [
        #set text(size: 8.5pt)
        #lq.diagram(
          width: 100%, height: 4.8cm, cycle: (teal,),
          xaxis: (ticks: ((0, [Chk 1\ Top spd]), (1, [Chk 3\ 0–100]), (2, [Chk 4\ 8% grade]), (3, [Chk 8\ 526 km]), (4, [Chk 10\ DC chg])), subticks: none),
          yaxis: (ticks: (0, 1, 2, 3, 4, 5)),
          ylabel: [fitted ÷ required],
          lq.bar(range(5), (1.572, 1.508, 4.328, 0.877, 1.902), fill: (teal, teal, teal, bad, teal), width: 0.52),
          lq.plot((-0.5, 4.5), (1, 1), mark: none, stroke: (paint: muted, thickness: 0.8pt, dash: "dashed")),
        )
      ], accent: navy, pad: 6pt)
    ],
    [
      #card([ALL 10 SIZING CALCULATIONS], [
        #set text(size: 9.2pt)
        #table(
          columns: (0.85fr, 1.65fr, auto),
          align: (left, left, right),
          stroke: none,
          fill: (x, y) => if y == 0 { navy.lighten(92%) } else if calc.odd(y) { paper.lighten(45%) } else { cardbg },
          inset: (x: 4pt, y: 3.6pt),
          table.header([*Check*], [*Formula / Result*], [*Margin*]),
          [1 · Top speed], [$(1/2 rho C_d A v^2 + mu m g)v/eta = #key[80.15 kW]$], [#good[1.57×]],
          [2 · Max rpm], [$14,288.9$ vs $14,290" rpm"$], [#good[1.00×]],
          [3 · 0–100 (8.1 s)], [$1/2 m v^2 / (t eta) = #key[83.53 kW]$], [#good[1.51×]],
          [4 · 8% grade], [$(m a + mu m g cos theta + m g sin theta) r = #key[577.5 N·m]$], [#good[4.33×]],
          [5 · Max grade], [$sin theta = (T G eta_T/r - mu m g)/(m g)$], [#key[52.7%]],
          [6–7 · Base spd], [$v_"base" = #key[60.65 km/h]$ · $x = v_"max"/v_"base"$], [#key[2.97]],
          [8 · 526 km], [$105.91 times 526 / 1000 = #warn[55.71 kWh]$], [#warn[0.88×]],
          [9 · Peak C-rate], [$(126 / (0.95 times 0.98)) / 48.83$], [#key[2.77 C]],
          [10 · DC chg], [$48.83 times 0.70 / (39/60) = #key[52.59 kW]$], [#good[1.90×]],
        )
      ], accent: teal, pad: 6pt)
    ],
  )
]

// ============================================================
// 8 · CHAPTER 02
// ============================================================
#chapter-spread("02", [51.4 kWh.\nRebuilt Cell by Cell.], [Representative LG E66a cell, 109S2P pack architecture, LTC6813 BMS, CALB HPPC 1-RC fit, thermal load, and fast-charging trip.], img: "images/ev_chassis_cutaway.jpg")

// ============================================================
// 9 · CELL & PACK
// ============================================================
#sl([Cell Passport (LG E66a) & 109S2P Pack Architecture])[
  #sheettag[UNIT 2 · 5_Cell (BatteryDesign / Batemo) + 6_Pack]
  #grid(
    columns: (0.98fr, 1.02fr),
    gutter: 1.0em,
    align: center,
    [
      #card([REPRESENTATIVE CELL: LG E66a (NMC712 POUCH)], [
        #set text(size: 9.2pt)
        #table(
          columns: (1.15fr, auto),
          align: center,
          stroke: none,
          fill: (x, y) => if y == 0 { navy.lighten(92%) } else if calc.odd(y) { paper.lighten(45%) } else { cardbg },
          inset: (x: 4pt, y: 2.5pt),
          table.header([*Parameter*], [*Value*]),
          [Source (Kia unpublished)], [BatteryDesign.net / Batemo#cite(8)],
          [Voltage (nom / max / min)], [3.657 V / 4.2 V / 2.5 V],
          [Capacity / Mass], [64.6 Ah / 897 g],
          [Size ($H times W times T$)], [350 × 104 × 11.7 mm (0.426 L)],
          [Current (cont / pulse / chg)], [121 A / 297 A / 167 A],
          [DCIR (50% SoC, 25 °C)], [1.37 mΩ],
          [Energy / Density], [#key[236.2 Wh] · 263 Wh/kg · 555 Wh/L],
        )
      ], accent: teal, pad: 6pt)
    ],
    [
      #card([109S2P PACK REBUILD DERIVATIONS], [
        #set text(size: 10.5pt)
        $ N_s = "round"(400 / 3.657) = #key[109], quad N_p = "round"(51400 / (109 times 3.657 times 64.6)) = #key[2] $
        - *Total cells:* $109 times 2 = #key[218 cells]$ (`2P109S`)
        - *Rebuilt energy:* $218 times 3.657 times 64.6 = #key[51.501 kWh]$ (#good[+0.196%] vs 51.4)
        - *Pack voltage:* $V_"nom" = #key[398.61 V]$, $V_"max" = 457.8" V"$, $V_"min" = 272.5" V"$
        - *Capacity / Mass:* #key[129.2 Ah] · Cells: `195.55 kg` (`60.9%` of 321 kg pack)
        - *Peak motor:* `339.5 A` pack → #key[169.8 A/cell] (`2.63C`, `< 297 A` pulse)
        - *100 kW DC charge:* `100000/400/2` $= #key[125.0 A/cell]$ (`1.94C < 167 A`)
      ], accent: navy)
    ],
  )
]

// ============================================================
// 10 · PACK MIDC & BMS
// ============================================================
#sl([Pack MIDC Response & BMS Sensing / Balancing])[
  #sheettag[UNIT 2 · 0_MIDC + 7_BMS (Analog Devices LTC6813-1)]
  #grid(
    columns: (0.95fr, 1.05fr),
    gutter: 1.0em,
    align: center,
    [
      #card([COULOMB COUNTING & BMS HARDWARE], [
        #set text(size: 10pt)
        $ "SoC"_k = "SoC"_(k-1) - (I_"cell" Delta t)/(3600 Q_"cell") $
        - *MIDC check:* reproduces #key[105.91 Wh/km]; peak $I_"cell" = #key[29.2 A]$ (`0.45C`); regen `-30.8 A`.
        - *End SoC:* `0.900` → #key[0.8781] (`Δ = 0.0219`) → `36.59` cycles (#key[390.4 km] to 10%).
        - *AFE ICs:* `ceil(109 / 18) =` #key[7] × `LTC6813-1`#cite(10) + 2 coolant sensors.
        #v(0.15em)
        - *Passive bleed (100 Ω, 2% ΔSoC):* \
          $I_"bleed" = 3.657 / 100 = #key[36.6 mA]$ \
          $Q_"bleed" = 0.02 times 64.6 times 2 = #key[2.584 Ah]$ \
          $t_"bleed" = 2.584 / 0.03657 = #warn[70.7 h]$ → active balancing needed.
      ], accent: teal)
    ],
    [
      #let u2m = csv("data/midc_u2.csv").slice(1)
      #let u2t = u2m.map(r => float(r.at(0)))
      #let u2i = u2m.map(r => float(r.at(1)))
      #let u2s = u2m.map(r => float(r.at(3)) * 100)
      #card([PACK CURRENT & SOC ON MIDC (EXCEL `0_MIDC`)], [
        #set text(size: 8pt)
        #lq.diagram(
          width: 100%, height: 3.45cm, cycle: (teal,),
          xaxis: (ticks: (0, 300, 600, 900, 1200), subticks: none),
          yaxis: (ticks: (-60, -30, 0, 30, 60)),
          xlabel: [time (s)], ylabel: [I_pack (A)],
          lq.plot(u2t, u2i, color: teal, stroke: teal + 1pt),
          lq.plot((0, 1200), (0, 0), mark: none, stroke: (paint: muted, thickness: 0.6pt, dash: "dashed")),
        )
        #v(0.2em)
        #lq.diagram(
          width: 100%, height: 3.45cm, cycle: (navy,),
          xaxis: (ticks: (0, 300, 600, 900, 1200), subticks: none),
          yaxis: (ticks: (87.5, 88.5, 89.5, 90.5)),
          xlabel: [time (s)], ylabel: [SoC (%)],
          lq.plot(u2t, u2s, color: navy, stroke: navy + 1.2pt),
        )
      ], accent: navy, pad: 6pt)
    ],
  )
]

// ============================================================
// 11 · 1-RC HPPC FIT
// ============================================================
#sl([1-RC Equivalent Circuit Identification (HPPC Pulse)])[
  #sheettag[UNIT 2 · 8_Pulse_Data + 8_Fit (CALB 58 Ah NMC, Zenodo)]
  #grid(
    columns: (0.95fr, 1.05fr),
    gutter: 1.0em,
    align: center,
    [
      #card([PARAMETER EXTRACTION], [
        #set text(size: 10.2pt)
        $ V = U_"oc" - I R_0 - v_"RC", quad (dif v_"RC")/(dif t) = -v_"RC"/(R_1 C_1) + I/C_1 $
        - *Pulse:* CALB 58 Ah NMC (`25 °C`, `~80%` SoC, `I = 58.03 A`, 30 s, Zenodo#cite(7)).
        - *Voltages:* $V_0 = 4.0214$, $V_1 = 3.9516$, $V_2 = 3.8908$, $V_3 = 3.9623$, $V_infinity = 4.0094" V"$.
        - *Ohmic $R_0$:* $((V_0-V_1)+(V_3-V_2))/(2 I) = #key[1.217 mΩ]$
        - *Polarisation $R_1$:* $(V_infinity - V_3)/I = #key[0.812 mΩ]$
        - *Time constant:* $tau = #key[24.971 s]$ → $C_1 = tau/R_1 = #key[30,766 F]$ (RMS `13.09 mV`)
        - *Pack $R$:* $R_0 dot 109 / 2 = #key[66.35 mΩ]$
      ], accent: teal)
    ],
    [
      #let pulse = csv("data/hppc.csv").slice(1)
      #let pt = pulse.map(r => float(r.at(0)))
      #let pi = pulse.map(r => float(r.at(1)))
      #let pv = pulse.map(r => float(r.at(2)))
      #card([MEASURED HPPC STEP & RECOVERY (EXCEL `8_Pulse_Data`)], [
        #set text(size: 8pt)
        #lq.diagram(
          width: 100%, height: 3.4cm, cycle: (teal,),
          xaxis: (ticks: (0, 150, 300, 450, 600), subticks: none),
          yaxis: (ticks: (0, 20, 40, 60)),
          xlabel: [time (s)], ylabel: [current (A)],
          lq.plot(pt, pi, color: teal, stroke: teal + 1pt),
          lq.plot((119.56, 119.56), (0, 60), mark: none, stroke: (paint: muted, thickness: 0.6pt, dash: "dashed")),
          lq.plot((149.551, 149.551), (0, 60), mark: none, stroke: (paint: muted, thickness: 0.6pt, dash: "dashed")),
        )
        #v(0.2em)
        #lq.diagram(
          width: 100%, height: 3.4cm, cycle: (amber,),
          xaxis: (ticks: (0, 150, 300, 450, 600), subticks: none),
          yaxis: (ticks: (3.88, 3.92, 3.96, 4.00, 4.04)),
          xlabel: [time (s)], ylabel: [voltage (V)],
          lq.plot(pt, pv, color: amber, stroke: amber + 1pt),
          lq.plot((119.56, 119.56), (3.88, 4.04), mark: none, stroke: (paint: muted, thickness: 0.6pt, dash: "dashed")),
          lq.plot((149.551, 149.551), (3.88, 4.04), mark: none, stroke: (paint: muted, thickness: 0.6pt, dash: "dashed")),
        )
      ], accent: amber, pad: 6pt)
    ],
  )
]

// ============================================================
// 12 · THERMAL & CHARGING TRIP
// ============================================================
#sl([Thermal Management & Coimbatore–Bengaluru Trip])[
  #sheettag[UNIT 2 · 9_Thermal + 10_Charging]
  #grid(
    columns: (0.95fr, 1.05fr),
    gutter: 1.0em,
    align: center,
    [
      #card([PACK HEAT & UNCOOLED RISE ($c_p = 1040$ J/kg·K#cite(8))], [
        #set text(size: 10pt)
        - *MIDC heat:* $sum I^2 R Delta t = #key[7.97 Wh]$ (`24.3 W` avg).
        - *100 kW DC (`250 A`):* $Q = 250^2 times 0.06635 = #key[4,147 W]$ (`9,704 kJ` in 39 min).
        - *Uncooled $Delta T$:* $9704010 / (195.55 times 1040) = #warn[47.7 K]$ (`53.7 K` DCIR) → liquid cooling mandatory.
        #v(0.2em)
        #lq.diagram(
          width: 85%, height: 2.9cm, cycle: (teal,),
          xaxis: (ticks: ((0, [HPPC fit]), (1, [Datasheet])), subticks: none),
          yaxis: (ticks: (0, 20, 40, 60)),
          ylabel: [ΔT (K)],
          lq.bar((0, 1), (47.7, 53.7), fill: (teal, amber), width: 0.45),
          lq.plot((-0.5, 1.5), (15, 15), mark: none, stroke: (paint: bad, thickness: 0.8pt, dash: "dashed")),
        )
      ], accent: bad)
    ],
    [
      #card([COIMBATORE → BENGALURU (`360 km` @ `80 km/h`#cite(12))], [
        #set text(size: 10.2pt)
        - *Highway consumption:* `126.30 Wh/km` → $E_"trip" = #key[45.47 kWh]$.
        - *Available (90%→10%):* `39.06 kWh` · *Added/stop (10%→80%):* `34.18 kWh`.
        - *Stops needed:* `ceil((45.47 - 39.06)/34.18) =` #key[1 stop] (`39 min` @ `52.59 kW` + `15 min` overhead).
        - *Total trip time:* `360/80 + 54/60 =` #key[5.40 h] · *Home AC (11 kW):* #key[4.67 h].
        - *Standards:* CCS2, Type 2, IEC 61851 Mode 3/4, DIN 70121 / ISO 15118, V2L (Kia#cite(1)).
      ], accent: teal)
    ],
  )
]

// ============================================================
// 13 · CHAPTER 03
// ============================================================
#chapter-spread("03", [400 V Si IGBT.\n126 kW IPMSM Drive.], [BorgWarner iDM146 inverter sizing, SPWM vs SVPWM harmonics, Infineon IGBT losses, calibrated IPMSM d-q envelope, and 16_MIDC.], img: "images/edrive_inverter.jpg")

// ============================================================
// 14 · INVERTER SIZING
// ============================================================
#sl([Integrated e-Drive & 2-Level VSI Sizing])[
  #sheettag[UNIT 3 · 11_Inverter (BorgWarner iDM146 Viper Proxy)]
  #grid(
    columns: (0.95fr, 1.05fr),
    gutter: 1.0em,
    align: center,
    [
      #card(none, [
        #image("images/edrive_inverter.jpg", width: 65%)
        #v(0.2em)
        #set text(size: 8.8pt)
        #table(
          columns: (1.1fr, auto, 1.15fr),
          align: center,
          stroke: none,
          fill: (x, y) => if y == 0 { navy.lighten(92%) } else if calc.odd(y) { paper.lighten(45%) } else { cardbg },
          inset: (x: 3.5pt, y: 2.2pt),
          table.header([*Parameter*], [*Value*], [*Source / Basis*]),
          [Inverter proxy], [BorgWarner iDM146], [K1 sister Inster#cite(13)],
          [Topology / $f_"sw"$], [2-level Si IGBT · 10 kHz], [400 V class#cite(13) / assumed],
          [Inverter $P_"out"$], [132.63 kW], [$126 / 0.95$ ($cos phi = 0.88$)],
          [Device class], [#key[650 V] · #key[798.3 A]], [40% V · 25% I margin],
        )
      ], accent: navy, pad: 5pt)
    ],
    [
      #card([WORST-CASE SIZING DERIVATIONS (MIN $V_"dc" = 272.5$ V)], [
        #set text(size: 10.5pt)
        $ V_"LL,rms,nom" = 400/sqrt(2) = #key[282.84 V], quad V_"LL,rms,min" = 272.5/sqrt(2) = #key[192.69 V] $
        $ I_"rms,worst" = P_"out"/(sqrt(3) V_"LL,rms,min" cos phi) = 132632/(sqrt(3) times 192.69 times 0.88) = #key[451.60 A] $
        $ hat(I)_"worst" = sqrt(2) times 451.60 = #key[638.66 A] $
        $ V_"dev" = 457.8 times 1.40 = #key[640.92 V] arrow 650" V class" $
        $ I_"dev" = 638.66 times 1.25 = #key[798.32 A] $
        - *Hardware:* Viper 6-switch module, isolated gate drivers, DC-link cap, phase current sensors, resolver, ASIL-D MCU, liquid cooling (Kia#cite(1)).
      ], accent: teal)
    ],
  )
]

// ============================================================
// 15 · PWM & HARMONICS
// ============================================================
#sl([Modulation Strategy: SPWM vs SVPWM])[
  #sheettag[UNIT 3 · 12_PWM + 12_PWM_Wave ($V_"dc" = 400$ V, $m_f = 15$)]
  #grid(
    columns: (0.92fr, 1.08fr),
    gutter: 1.0em,
    align: center,
    [
      #card([MODULATION & DFT SUMMARY], [
        #set text(size: 10.2pt)
        $ V_"ab1,SPWM" = (sqrt(3))/2 m V_"dc" = #key[311.77 V peak] quad (m = 0.9) $
        - *SVPWM:* min–max zero-sequence injection extends linear range to $m = 2/sqrt(3) = #key[1.155]$ (`0.707 V_dc` vs `0.612 V_dc` → `+15.5%`).
        #v(0.25em)
        #set text(size: 8.8pt)
        #table(
          columns: (auto, auto, auto, auto, auto),
          align: center,
          stroke: none,
          fill: (x, y) => if y == 0 { navy.lighten(92%) } else if calc.odd(y) { paper.lighten(45%) } else { cardbg },
          inset: (x: 4pt, y: 2.3pt),
          table.header([*$m$*], [*SPWM $V_"ab1"$*], [*SVPWM $V_"ab1"$*], [*SPWM THD*], [*SVPWM THD*]),
          [0.90], [221.1 V], [220.5 V], [70.0%], [71.2%],
          [1.10], [259.6 V], [269.8 V], [56.7%], [49.2%],
          [1.155], [267.0 V], [#key[282.1 V]], [54.8%], [#key[46.1%]],
          [1.30], [277.7 V], [297.2 V], [50.7%], [43.2%],
        )
      ], accent: teal)
    ],
    [
      #let pw = csv("data/pwm_wave.csv").slice(1)
      #let pt = pw.map(r => float(r.at(0)))
      #let pcar = pw.map(r => float(r.at(1)))
      #let pref = pw.map(r => float(r.at(2)))
      #let ph = csv("data/pwm_harmonics.csv").slice(1)
      #let hh = ph.map(r => float(r.at(0)))
      #let hsp = ph.map(r => float(r.at(1)))
      #let hsv = ph.map(r => float(r.at(2)))
      #card([CARRIER, REFERENCE & HARMONIC SPECTRUM (EXCEL `12_PWM`)], [
        #set text(size: 8pt)
        #lq.diagram(
          width: 100%, height: 3.4cm,
          xaxis: (ticks: (0, 0.25, 0.5, 0.75, 1.0), subticks: none),
          yaxis: (ticks: (-1, 0, 1)),
          xlabel: [t / T], ylabel: [carrier & ref],
          lq.plot(pt, pcar, mark: none, stroke: muted + 0.6pt),
          lq.plot(pt, pref, mark: none, stroke: teal + 1.2pt),
        )
        #v(0.2em)
        #lq.diagram(
          width: 100%, height: 3.4cm,
          xaxis: (ticks: (1, 5, 10, 15, 20, 25), subticks: none),
          yaxis: (ticks: (0, 100, 200, 320)),
          xlabel: [harmonic h], ylabel: [|V_ab,h| (V)],
          lq.bar(hh, hsp, fill: teal, width: 0.4, offset: -0.2, label: [SPWM]),
          lq.bar(hh, hsv, fill: amber, width: 0.4, offset: 0.2, label: [SVPWM]),
        )
      ], accent: navy, pad: 6pt)
    ],
  )
]

// ============================================================
// 16 · INVERTER LOSSES
// ============================================================
#sl([98.26% Inverter Efficiency: Infineon IGBT Loss Model])[
  #sheettag[UNIT 3 · 13_Losses (Infineon FS820R08A6P2B Datasheet Proxy)]
  #grid(
    columns: (0.98fr, 1.02fr),
    gutter: 1.0em,
    align: center,
    [
      #card([DATASHEET LINEARIZATION ($T_"vj" = 150$ °C)], [
        #set text(size: 10pt)
        - *Device:* Infineon `FS820R08A6P2B` (`750 V, 820 A` Si IGBT, V3.1)#cite(14) (Graovac & Pürschel method#cite(15)).
        - *IGBT & Diode:* $u_"CE0" = 0.724" V"$, $r_C = 0.946" m"Omega$, $u_"D0" = 0.935" V"$, $r_D = 0.811" m"Omega$.
        - *Switching (@ 450 A, 400 V):* $E_"on"+E_"off" = 46.5" mJ"$, $E_"rec" = 13.0" mJ"$.
        - *Current:* $V_"LL" = 0.612 m V_"dc"$, $hat(I) = sqrt(2) P / (sqrt(3) V_"LL" cos phi)$.
        - *MIDC loss fit:* $P_"loss" = a hat(I) + b hat(I)^2 + c hat(I)$ (`a=1.445, b=0.0014, c=2.525`).
      ], accent: teal)
    ],
    [
      #card([PEAK POWER VS 80 KM/H CRUISE LOSSES], [
        #set text(size: 9.2pt)
        #table(
          columns: (1.25fr, auto, auto),
          align: center,
          stroke: none,
          fill: (x, y) => if y == 0 { navy.lighten(92%) } else if calc.odd(y) { paper.lighten(45%) } else { cardbg },
          inset: (x: 4pt, y: 2.7pt),
          table.header([*Loss (3 legs, 10 kHz)*], [*Peak (132.6 kW)*], [*80 km/h (9.90 kW)*]),
          [Modulation $m$ / $cos phi$], [1.00 / 0.88], [0.95 / 0.80],
          [Line RMS voltage $V_"LL"$], [244.95 V], [232.70 V],
          [Phase current peak $hat(I)$], [502.39 A], [43.43 A],
          [Threshold cond. ($u|i|$)], [725.95 W], [63.58 W],
          [Resistive cond. ($r i^2$)], [352.96 W], [2.62 W],
          [Switching ($E_"on/off/rec"$)], [1,268.68 W (54%)], [109.67 W (62%)],
          [Total inverter loss], [#warn[2,347.59 W]], [#key[175.87 W]],
          [Inverter efficiency $eta_"inv"$], [#good[98.26%]], [#good[98.25%]],
        )
      ], accent: navy, pad: 6pt)
    ],
  )
]

// ============================================================
// 17 · IPMSM d-q MODEL
// ============================================================
#sl([Calibrated 400 V IPMSM d-q Model & Transform Check])[
  #sheettag[UNIT 3 · 14_dq_Model (Calibrated to Kia 126 kW / 255 N·m)]
  #grid(
    columns: (0.98fr, 1.02fr),
    gutter: 1.0em,
    align: center,
    [
      #card([IPMSM PARAMETERS], [
        #set text(size: 9.2pt)
        #table(
          columns: (1.15fr, auto, 1.05fr),
          align: center,
          stroke: none,
          fill: (x, y) => if y == 0 { navy.lighten(92%) } else if calc.odd(y) { paper.lighten(45%) } else { cardbg },
          inset: (x: 4pt, y: 2.6pt),
          table.header([*Parameter*], [*Value*], [*Basis*]),
          [Pole pairs $p$], [4 (8-pole)], [400 V traction assumption],
          [Flux linkage $psi_f$], [0.07206 Wb], [Calibrated to 255 N·m / 126 kW],
          [$L_d$ / $L_q$], [81 µH / 181 µH], [IPM saliency $L_q/L_d = 2.23$],
          [Stator $R_s$], [20 mΩ], [400 V IPMSM assumption],
          [Peak current $hat(I)_"max"$], [502.39 A], [From `13_Losses` (126 kW)],
        )
        #v(0.25em)
        #align(center)[$ T_e = 3/2 p [ psi_f i_q + (L_d - L_q) i_d i_q ] $]
      ], accent: navy, pad: 6pt)
    ],
    [
      #card([CLARKE/PARK & 3,000 RPM CHECK], [
        #set text(size: 10pt)
        *1. Transform Check ($hat(I)=250" A", delta=120 degree, theta=30 degree$):*
        - $i_a = -216.51" A", i_b = 216.51" A", i_c = 0" A"$
        - Clarke: $i_alpha = #key[-216.51 A] quad i_beta = #key[125.00 A]$
        - Park: $i_d = #key[-125.00 A] quad i_q = #key[216.51 A]$ (`0.00 A` error)
        #v(0.3em)
        *2. Steady-State at 3,000 rpm ($omega_e = 1256.6" rad/s"$):*
        - $v_d = R_s i_d - omega_e L_q i_q = #key[-51.74 V]$
        - $v_q = R_s i_q + omega_e (L_d i_d + psi_f) = #key[82.16 V]$
        - $|v| = #key[97.09 V] < 230.94" V"$ ($V_"dc"/sqrt(3)$) → feasible
        - $T = #key[93.61] + #key[16.24] = #key[109.85 N·m]$ (`34.51 kW`)
      ], accent: teal)
    ],
  )
]

// ============================================================
// 18 · TORQUE-SPEED ENVELOPE
// ============================================================
#sl([MTPA & Flux-Weakening Torque–Speed Envelope])[
  #sheettag[UNIT 3 · 15_Envelope ($V_"dc" = 400$ V, $V_"max" = 230.94$ V)]
  #grid(
    columns: (0.9fr, 1.1fr),
    gutter: 1.0em,
    align: center,
    [
      #card([MTPA & FLUX-WEAKENING RESULTS], [
        #set text(size: 10.2pt)
        - *Sweep:* $beta in [0 degree, 90 degree]$, $i_d = -I sin beta$, $i_q = I cos beta$, $|v| lt.eq 230.94" V"$, $I lt.eq 502.39" A"$.
        - *MTPA corner:* $beta = #key[26 degree]$ → $T_"peak" = #key[254.90 N·m]$ (`0.9996` of Kia `255 N·m`; vs `217.2 N·m` at $beta = 0 degree$).
        - *Model base speed:* $126000 / (254.90 times 2 pi / 60) = #key[4,720.4 rpm]$ (`59.46 km/h` vs Unit 1 `60.65 km/h`).
        - *Top speed (`14,290 rpm`):* $P = #key[126.0 kW]$, $T = #key[84.2 N·m]$.
      ], accent: teal)
    ],
    [
      #let env = csv("data/envelope.csv").slice(1)
      #let erpm = env.map(r => float(r.at(0)) / 1000)
      #let etm = env.map(r => float(r.at(2)))
      #let epm = env.map(r => float(r.at(3)))
      #let ets = env.map(r => float(r.at(4)))
      #let eps = env.map(r => float(r.at(5)))
      #card([TORQUE–SPEED & POWER–SPEED (EXCEL `15_Envelope`)], [
        #set text(size: 8pt)
        #lq.diagram(
          width: 100%, height: 3.45cm,
          xaxis: (ticks: (0, 3, 6, 9, 12, 15), subticks: none),
          yaxis: (ticks: (0, 100, 200, 280)),
          xlabel: [motor speed (krpm)], ylabel: [torque (N·m)],
          lq.plot(erpm, ets, mark: none, stroke: (paint: muted, thickness: 1pt, dash: "dashed"), label: [T spec]),
          lq.plot(erpm, etm, mark: none, stroke: teal + 1.4pt, label: [T model]),
        )
        #v(0.2em)
        #lq.diagram(
          width: 100%, height: 3.45cm,
          xaxis: (ticks: (0, 3, 6, 9, 12, 15), subticks: none),
          yaxis: (ticks: (0, 40, 80, 126)),
          xlabel: [motor speed (krpm)], ylabel: [power (kW)],
          lq.plot(erpm, eps, mark: none, stroke: (paint: muted, thickness: 1pt, dash: "dashed"), label: [P spec]),
          lq.plot(erpm, epm, mark: none, stroke: amber + 1.4pt, label: [P model]),
        )
      ], accent: navy, pad: 6pt)
    ],
  )
]

// ============================================================
// 19 · WHOLE-VEHICLE 16_MIDC
// ============================================================
#sl([Full-Vehicle Integration: 100% Inside Motor Envelope])[
  #sheettag[UNIT 3 · WHOLE-VEHICLE MIDC CHECK (16_MIDC)]
  #grid(
    columns: (0.92fr, 1.08fr),
    gutter: 1.0em,
    align: center,
    [
      #card([MIDC OPERATING & ENERGY SUMMARY], [
        #set text(size: 10.2pt)
        - *Envelope margin:* #good[100%] of `1,181 s` inside $T_"env"$; peak $T_"motor" = #key[62.49 N·m]$ (`28.55%` of $T_"env"$).
        - *Speed:* max #key[7,144.5 rpm]; `19.8%` of cycle in flux weakening.
        - *Extra checks:* `100 km/h` → `7,938 rpm / 19.09 N·m`; `8%` grade → `58.92 N·m` (inside).
        - *Inverter loss:* #key[53.50 Wh] over MIDC (replaces constant $eta_"PC" = 0.98$).
        - *Unit 3 consumption:* #key[107.68 Wh/km] (`+1.67%` vs Unit 1 `105.91 Wh/km`).
        - *Predicted range:* $48.83 / 107.68 times 1000 = #key[453.47 km]$.
      ], accent: teal)
    ],
    [
      #let mu3 = csv("data/midc_u3.csv").slice(1)
      #let m3t = mu3.map(r => float(r.at(0)))
      #let m3n = mu3.map(r => float(r.at(1)) / 1000)
      #let m3tq = mu3.map(r => float(r.at(2)))
      #let m3il = mu3.map(r => float(r.at(4)))
      #let env2 = csv("data/envelope.csv").slice(1)
      #let erpm2 = env2.map(r => float(r.at(0)) / 1000)
      #let etm2 = env2.map(r => float(r.at(2)))
      #card([MIDC POINTS ON ENVELOPE & INVERTER LOSS (EXCEL `16_MIDC`)], [
        #set text(size: 8pt)
        #lq.diagram(
          width: 100%, height: 3.45cm,
          xaxis: (ticks: (0, 3, 6, 9, 12, 15), subticks: none),
          yaxis: (ticks: (-60, 0, 100, 200, 260)),
          xlabel: [motor speed (krpm)], ylabel: [torque (N·m)],
          lq.plot(erpm2, etm2, mark: none, stroke: navy + 1.2pt, label: [T_env]),
          lq.plot(m3n, m3tq, stroke: none, mark: ".", mark-size: 2.5pt, color: teal, label: [MIDC]),
        )
        #v(0.2em)
        #lq.diagram(
          width: 100%, height: 3.45cm,
          xaxis: (ticks: (0, 300, 600, 900, 1200), subticks: none),
          yaxis: (ticks: (0, 100, 200, 300)),
          xlabel: [time (s)], ylabel: [P_inv loss (W)],
          lq.plot(m3t, m3il, mark: none, stroke: amber + 1pt),
        )
      ], accent: amber, pad: 6pt)
    ],
  )
]

// ============================================================
// 19B · DIGITAL TWIN VALIDATION (EXCEL VS SIMULINK 0–24 s)
// ============================================================
#sl([Digital Twin Validation: Simulink vs Excel (0–24 s MIDC)])[
  #sheettag[SIMULINK DIGITAL TWIN · `SyrosEV_HighFidelity.slx` vs `0_MIDC`]
  #grid(
    columns: (1.05fr, 0.95fr),
    gutter: 1.0em,
    align: center,
    [
      #card([1 s AVERAGED RESPONSE: EXCEL `0_MIDC` VS SIMULATION], [
        #align(center)[#image("images/twin_midc_0_24s.png", height: 9.2cm)]
      ], accent: navy, pad: 5pt)
    ],
    [
      #card([WHAT THE 4 SUBPLOTS SHOW], [
        #set text(size: 9.8pt)
        - *Speed (`0–24 s`):* `0–11 s` idle; `11–15 s` ramp to `4.17 m/s` (`15 km/h`); twin tracks with slight PI overshoot (`~4.7 m/s` at `17 s`) and settles on cruise.
        - *Pack Current:* Peaks at `~20.7 A` during accel; cruise draws `~15–16 A` in switched FOC/PMSM twin vs `~2 A` in Excel `0_MIDC`.
        - *SOC:* `0.9000` → `0.8986` (Sim) vs `0.8999` (Excel) over `24 s`.
        - *Pack Voltage:* Terminal voltage (`398.6` → `397.25 V`) exactly tracks $V_"oc" - I R_"pack"$ ($R_"pack" = #key[0.0664 Omega]$).
      ], accent: teal)
    ],
  )
]

// ============================================================
// 20 · SUMMARY
// ============================================================
#sl([Kia Syros EV X-Line ER — Complete Spec & Result Sheet])[
  #sheettag[UNITS 1–3 · END-TO-END SUMMARY]
  #card(none, [
    #set text(size: 9.8pt)
    #table(
      columns: (0.7fr, 1.3fr, 1.15fr, 1.15fr),
      align: center,
      stroke: none,
      fill: (x, y) => if y == 0 { navy.lighten(92%) } else if calc.odd(y) { paper.lighten(45%) } else { cardbg },
      inset: (x: 5pt, y: 3.5pt),
      table.header([*Unit*], [*Subsystem / Check*], [*Key Result*], [*Basis / Source*]),
      [Unit 1], [Vehicle & MIDC], [1,600 kg · 105.91 Wh/km · 461.1 km], [Kia + 3rd-party + CMVR MIDC],
      [Unit 1], [Sizing (10 checks)], [126 kW (1.51×) · 52.7% grade · Chk 8: 0.88×], [Dynamics & kinematics],
      [Unit 2], [109S2P Pack & BMS], [51.50 kWh · 398.6 V · 7× LTC6813-1], [LG E66a (BatteryDesign/Batemo)],
      [Unit 2], [1-RC Fit & Thermal], [66.35 mΩ · 4.15 kW DC heat (47.7 K)], [CALB HPPC (Zenodo) + $I^2 R$],
      [Unit 2], [CBE → BLR Trip], [1 stop (39 min) · 5.4 h total · CCS2], [Unit 1 80 km/h (126.3 Wh/km)],
      [Unit 3], [Inverter & Losses], [650 V / 798 A · 98.26% eff. (2.35 kW peak)], [BorgWarner iDM146 + Infineon],
      [Unit 3], [IPMSM & `16_MIDC`], [254.9 N·m @ 26° · 107.68 Wh/km (453.5 km)], [Calibrated d-q + `13_Losses`],
    )
  ], accent: teal, pad: 6pt)
]

// ============================================================
// 21 · REFERENCES
// ============================================================
#sltop([Source Register & References])[
  #set text(size: 9.2pt)
  #grid(
    columns: (1fr, 1fr),
    gutter: 1.2em,
    [
      #card([VEHICLE & STANDARDS], [
        *[1]* Kia India, *Syros EV Brochure 2026* & *Owner's Manual 2026* (official). \
        *[2]* Kia India, *Syros Price List & EV Warranty Policy* (official). \
        *[3]* Hyundai India / HT Auto, *Creta Electric Specs* (400 V, 180 km/h sibling). \
        *[4]* Team-BHP, *2026 Kia Syros EV Review* ($C_d = 0.34$). \
        *[5]* Autocar India, CarWale, The Hindu (*Syros EV & ICE specs/reviews*). \
        *[6]* MoRTH / CMVR / TAP-115/116 Issue 4, Tables II–III (MIDC cycle). \
        *[7]* CALB Cell 4-5 HPPC Dataset, Zenodo `10.5281/zenodo.22301764`.
      ], accent: teal)
    ],
    [
      #card([BATTERY, INVERTER & MOTOR PROXIES], [
        *[8]* Battery Design & Batemo Cell Explorer (*LG E66a* NMC712, $c_p$). \
        *[9]* Sandia NMC Cycle-Life Study, DOI `10.1149/1945-7111/abae37`. \
        *[10]* Analog Devices, *LTC6813-1* 18-channel battery monitor. \
        *[11]* NHTSA Recall `21V-127` (Hyundai Kona / Ioniq LG Nanjing cells). \
        *[12]* Savaari (CBE→BLR 360 km); AIS-156, IS 17017, IEC 61851, ISO 15118. \
        *[13]* BorgWarner, *iDM146 Viper* 400 V Si IGBT eDrive (K1 Inster sister). \
        *[14]* Infineon, *FS820R08A6P2B* 750 V / 820 A EDT2 IGBT Datasheet V3.1. \
        *[15]* D. Graovac & M. Pürschel, *IGBT Power Losses Calculation*, Infineon AN.
      ], accent: navy)
    ],
  )
]

// ============================================================
// TECHNICAL APPENDIX · CALCULATION TRAILS 1–4
// ============================================================
#sltop([Technical Appendix — Calculation Trail (1/4)])[
  #sheettag[UNIT 1 · 1_Specs + 3_Dynamics + 3_MIDC]
  #set text(size: 10pt)
  #trail((
    ([Kerb mass], [mean of 1,590 · 1,510 · 1,401], [1,500 kg]),
    ([Usable energy], [51.4 × 0.95], [48.83 kWh]),
    ([Frontal area], [0.85 × 1.805 × 1.670], [2.562 m²]),
    ([Wheel radius], [(17 × 25.4/2 + 215 × 0.55) / 1000], [0.33415 m]),
    ([Max motor speed], [(180 / 3.6) / (2π × 0.33415) × 60 × 10], [14,290 rpm]),
    ([Chain efficiency], [0.98 × 0.95 × 0.98], [0.91238]),
    ([MIDC consumption], [1,129.77 Wh / 10.6674 km], [105.909 Wh/km]),
    ([Predicted range], [48.83 / 105.909 × 1000], [461.05 km]),
    ([Range gap vs claim], [(461.05 − 526) / 526], [−12.35%]),
  ))
]

#sltop([Technical Appendix — Calculation Trail (2/4)])[
  #sheettag[UNIT 1 · 4_Sizing + UNIT 2 · 5_Cell + 6_Pack]
  #set text(size: 9.8pt)
  #trail((
    ([Top-speed power], [(0.5×1.2×0.34×2.56×50² + 0.01×1600×9.81×50)/0.91238/1000], [80.15 kW]),
    ([0–100 km/h power], [0.5 × 1600 × (100/3.6)² / 8.1 / 0.91238 / 1000], [83.53 kW]),
    ([8% grade torque], [(1600×0.2 + 0.01×1600×9.81×cos θ + 1600×9.81×sin θ) × 0.33415], [577.46 N·m]),
    ([Energy for 526 km], [105.909 × 526 / 1000], [55.708 kWh]),
    ([Cell energy], [3.657 × 64.6], [236.24 Wh]),
    ([Series / Parallel], [round(400 / 3.657) ; round(51400 / (109 × 3.657 × 64.6))], [109S / 2P (218 cells)]),
    ([Pack energy], [109 × 2 × 3.657 × 64.6 / 1000], [51.5008 kWh]),
    ([Pack resistance], [0.00121747 × 109 / 2], [0.06635 Ω]),
  ))
]

#sltop([Technical Appendix — Calculation Trail (3/4)])[
  #sheettag[UNIT 2 · 7_BMS + 9_Thermal + 10_Charging]
  #set text(size: 9.5pt)
  #trail((
    ([Bleed current], [3.657 / 100], [36.6 mA]),
    ([Bleed charge / time], [0.02 × 64.6 × 2 ; 2.584 / 0.03657], [2.584 Ah / 70.7 h]),
    ([DC pack current], [100,000 / 400], [250 A]),
    ([DC heat power], [250² × 0.06635], [4.15 kW]),
    ([Uncooled ΔT (39 min)], [4,147 × 39 × 60 / (195.55 × 1040)], [47.7 K]),
    ([Trip energy (360 km)], [360 × 126.30 / 1000], [45.47 kWh]),
    ([Avail. / Added per stop], [(0.9 − 0.1) × 48.83 ; (0.8 − 0.1) × 48.83], [39.06 kWh / 34.18 kWh]),
    ([Charging stops / time], [ceil((45.47 − 39.06) / 34.18) ; 34.18 / 52.586 × 60], [1 stop / 39.0 min]),
    ([Total trip / AC 0–100%], [360 / 80 + (39 + 15) / 60 ; 51.4 / 11], [5.40 h / 4.67 h]),
  ))
]

#sltop([Technical Appendix — Calculation Trail (4/4)])[
  #sheettag[UNIT 3 · 11_Inverter + 12_PWM + 13_Losses + 14_dq_Model + 15_Envelope + 16_MIDC]
  #set text(size: 9.3pt)
  #trail((
    ([Nom / min $V_"LL,rms"$], [400 / √2 ; 272.5 / √2], [282.8 V / 192.7 V]),
    ([Inverter $P_"out"$], [126 / 0.95], [132.63 kW]),
    ([Worst $I_"rms"$ / $hat(I)$], [132,632 / (√3 × 192.69 × 0.88) ; √2 × 451.6], [451.6 A / 638.7 A]),
    ([Device V / I rating], [457.8 × 1.4 ; 638.7 × 1.25], [640.9 V / 798.3 A]),
    ([SPWM $V_"ab1"$ ($m=0.9$)], [(√3 / 2) × 0.9 × 400], [311.8 V peak]),
    ([Peak-power $hat(I)$ ($m=1$)], [√2 × 132,632 / (√3 × 244.95 × 0.88)], [502.39 A]),
    ([Peak / 80 km/h inv. loss], [725.95 + 352.96 + 1,268.68 ; 63.58 + 2.62 + 109.67], [2,347.6 W (98.26%) / 175.9 W (98.25%)]),
    ([3,000 rpm $T_"mag" + T_"rel"$], [1.5×4×0.07206×216.5 + 1.5×4×(−100µH)×(−125)×216.5], [93.61 + 16.24 = 109.85 N·m]),
    ([Model base speed], [126,000 / (254.90 × 2π / 60)], [4,720.4 rpm (59.5 km/h)]),
    ([U3 MIDC Wh/km & range], [107.68 Wh/km (+1.67%) ; 48.83 / 107.68 × 1000], [107.68 Wh/km / 453.47 km]),
  ))
]
