// ============================================================
// 23EEE361 · Team T11 · Design review
// A Touying deck reviewing the Unit 1 and Unit 2 workbooks.
// Compile from this directory: typst compile design_review.typ
// ============================================================

#import "@preview/touying:0.7.3": *
#import themes.metropolis: *
#import "@preview/cetz:0.5.0"
#import "@preview/fletcher:0.5.8" as fletcher: diagram, node, edge
#import "@preview/lilaq:0.6.0" as lq
#import "@preview/physica:0.9.5": dv

// ---------- design tokens ----------
#let ink    = rgb("#17212B")
#let navy   = rgb("#1F3A5F")
#let teal   = rgb("#0F6B6B")
#let amber  = rgb("#D99A3D")
#let paper  = rgb("#FAF8F3")
#let muted  = rgb("#6B7280")
#let rule   = rgb("#D9D2C3")
#let bad    = rgb("#B24A3A")
#let goodc  = rgb("#2E7D5B")

#show: metropolis-theme.with(
  aspect-ratio: "16-9",
  config-info(
    title: [From specification to cell],
    subtitle: [A design review of the Unit 1 and Unit 2 workbooks],
    author: [Team T11 · CB.EN.U4EEE23103 · CB.EN.U4EEE23139],
    institution: [23EEE361 Systems Engineering for EV],
    date: datetime(year: 2026, month: 11, day: 25),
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
  footer: [23EEE361 · T11 · Kia Syros EV · design review],
)

// ---------- global typography ----------
#set math.equation(numbering: "(1)")
#show math.equation: set text(font: "New Computer Modern Math", size: 15pt)
#show figure.caption: set text(size: 9pt, fill: muted)
#show figure.caption: set align(center)
#show table.cell: set align(center)
#show grid: set align(center)
#show figure.where(kind: table): set figure.caption(position: top)
#show figure: set block(breakable: false, above: 0.6em, below: 0.2em)
#show link: set text(fill: teal)
#show list: it => align(center)[#block(width: auto, align(left, it))]

// ---------- helpers ----------
#let sl(title, body) = slide(title: block(width: 100%, align(center)[#title]), align: center + horizon)[
  #set text(font: "New Computer Modern", size: 16.5pt, fill: ink)
  #set par(leading: 0.58em, justify: false)
  #set align(center)
  #set list(indent: 0pt, body-indent: 0.35em)
  #show list: set list(spacing: 0.62em)
  #body
]

#let sltop(title, body) = slide(title: block(width: 100%, align(center)[#title]), align: center + horizon)[
  #set text(font: "New Computer Modern", size: 12pt, fill: ink)
  #set par(leading: 0.55em, justify: false)
  #set align(center)
  #body
]

#let src(body) = block(above: 0.7em, text(size: 9pt, fill: muted)[#body])
#let sheettag(body) = block(
  width: 100%,
  below: 0.85em,
  text(size: 8pt, weight: "bold", fill: muted, font: "Arial", tracking: 0.06em)[#body]
)
#let trail(rows) = table(
  columns: (1.15fr, 1.85fr, auto),
  align: center,
  stroke: none,
  inset: (x: 4pt, y: 4.5pt),
  table.hline(stroke: 0.8pt + ink),
  table.header([*Quantity*], [*Substitution*], [*Result*]),
  table.hline(stroke: 0.4pt + rule),
  ..rows.flatten(),
  table.hline(stroke: 0.8pt + ink),
)
#let key(body) = text(fill: teal, weight: "bold")[#body]
#let warn(body) = text(fill: bad, weight: "bold")[#body]
#let good(body) = text(fill: goodc, weight: "bold")[#body]
#let cite(n) = super(text(size: 7.5pt, fill: teal)[[#n]])

#let callout(title, body, accent: teal) = block(
  width: 100%,
  fill: accent.lighten(94%),
  stroke: (left: 3pt + accent),
  inset: (left: 10pt, right: 8pt, top: 6pt, bottom: 6pt),
  radius: (right: 3pt),
  above: 0.5em,
  below: 0.3em,
)[
  #text(size: 8pt, weight: "bold", fill: accent)[#title]
  #v(0.12em)
  #text(size: 11.5pt)[#body]
]

#let section-slide(num, title, blurb) = slide(
  config: config-page(fill: navy, header: none, footer: none, margin: 2em),
)[
  #align(center + horizon)[
    #set text(font: "Arial", fill: paper)
    #text(size: 11pt, weight: "bold", fill: amber)[UNIT #num]
    #v(0.4em)
    #text(size: 29pt, weight: "bold")[#title]
    #v(0.5em)
    #line(length: 28%, stroke: 2.5pt + amber)
    #v(0.6em)
    #block(width: 70%)[#text(size: 14pt, fill: paper.transparentize(18%))[#blurb]]
  ]
]

// ============================================================
// 1 · TITLE
// ============================================================
#slide(config: config-page(header: none, footer: none, fill: paper))[
  #set text(font: "New Computer Modern", size: 17pt, fill: ink)
  #align(center + horizon)[
    #text(size: 10pt, fill: teal, weight: "bold", font: "Arial")[23EEE361 · DESIGN REVIEW]
    #v(0.5em)
    #text(size: 31pt, weight: "bold", fill: navy)[From specification to cell]
    #v(0.45em)
    #text(size: 17pt, fill: muted)[A traceable review of two workbooks, one car, and every number in between.]
    #v(0.8em)
    #line(length: 35%, stroke: 2.5pt + amber)
    #v(0.6em)
    #text(size: 11pt)[*Team T11* · Kia Syros EV X-Line ER · 51.4 kWh]
    #linebreak()
    #text(size: 11pt, fill: muted)[25 November 2026 · 23EEE361 Systems Engineering for EV]
    #v(0.9em)
    #cetz.canvas(length: 1.05cm, {
      import cetz.draw: *
      circle((0,0), radius: 1.15, fill: teal.lighten(92%), stroke: teal + 1.3pt)
      content((0,0), text(size: 10pt, fill: navy)[*51.4*\ kWh])
      content((0,1.55), text(size: 7.5pt, fill: muted)[published])

      line((1.25,0), (2.0,0), mark: (end: ">"), stroke: teal + 1.1pt)
      circle((3.1,0), radius: 1.15, fill: amber.lighten(86%), stroke: amber + 1.3pt)
      content((3.1,0), text(size: 10pt, fill: navy)[*105.9*\ Wh/km])
      content((3.1,1.55), text(size: 7.5pt, fill: muted)[modelled])

      line((4.35,0), (5.1,0), mark: (end: ">"), stroke: teal + 1.1pt)
      circle((6.2,0), radius: 1.15, fill: navy.lighten(92%), stroke: navy + 1.3pt)
      content((6.2,0), text(size: 10pt, fill: navy)[*461*\ km])
      content((6.2,1.55), text(size: 7.5pt, fill: muted)[predicted])
    })
    #v(0.3em)
    #text(size: 8.5pt, fill: muted)[The chain the deck traces]
  ]
]

// ============================================================
// 2 · OPENING STATEMENT
// ============================================================
#sl([One car, two workbooks, one chain of evidence])[
  #grid(
    columns: (auto, auto),
    gutter: 1.5em,
    align: center,
    [
      - *Unit 1 asks:* can the car meet its published claims? \
        #text(size: 14pt, fill: muted)[Specs → requirements → dynamics → sizing]
      - *Unit 2 asks:* can its battery be rebuilt and verified? \
        #text(size: 14pt, fill: muted)[Cell → pack → BMS → thermal → charging]
      - *Why this car?* T11 allocation; the X-Line ER is the 51.4 kWh / 126 kW variant.
      - *Why this method?* The brief asks for traceability, not a brochure summary.
    ],
    [
      #callout([TRACEABILITY RULE], [
        Every number is either *published*, *derived with a stated method*, or *flagged as an assumption*. No silent assumptions.
      ])
      #v(0.4em)
      #block(fill: paper, stroke: 0.6pt + rule, inset: 10pt, radius: 2pt)[
        #text(size: 9pt, fill: muted)[AT A GLANCE] \
        #text(size: 12pt)[#key[46] spec values · #key[40] source cells] \
        #text(size: 12pt)[#key[9] shall statements · #key[26] values copied to Unit 2]
      ]
    ],
  )
  #v(0.35em)
  #align(center)[
    #text(size: 13pt, fill: muted)[Specs] #text(fill: amber)[→] #text(size: 13pt, fill: muted)[Requirements] #text(fill: amber)[→] #text(size: 13pt, fill: muted)[Model] #text(fill: amber)[→] #text(size: 13pt, fill: muted)[Verdict]
  ]
  #v(0.2em)
  #src([Primary data: the Unit 1 and Unit 2 team workbooks.])
]

// ============================================================
// 3 · FIGURE 1 · WORKBOOK MAP
// ============================================================
#sl([The workbook map is a single data chain])[
  #figure(
    {
      set text(size: 7.5pt)
      fletcher.diagram(
        cell-size: (3.4cm, 1.75cm),
        node-stroke: 0.7pt,
        node-corner-radius: 3pt,
        node-inset: 3pt,
        // Unit 1: left to right
        node((0,0), [START], width: 3.0cm, height: 0.78cm, fill: teal.lighten(93%)),
        node((1,0), [Specs], width: 3.0cm, height: 0.78cm, fill: teal.lighten(93%)),
        node((2,0), [Requirements], width: 3.0cm, height: 0.78cm, fill: teal.lighten(93%)),
        node((3,0), [Dynamics · MIDC], width: 3.0cm, height: 0.78cm, fill: amber.lighten(90%)),
        node((4,0), [Sizing], width: 3.0cm, height: 0.78cm, fill: teal.lighten(93%)),
        edge((0,0), (1,0), "->", stroke: teal + 0.8pt),
        edge((1,0), (2,0), "->", stroke: teal + 0.8pt),
        edge((2,0), (3,0), "->", stroke: teal + 0.8pt),
        edge((3,0), (4,0), "->", stroke: teal + 0.8pt),
        // Unit 2: right to left
        node((5,1), [Step 0], width: 3.0cm, height: 0.78cm, fill: amber.lighten(90%)),
        node((4,1), [Cell], width: 3.0cm, height: 0.78cm, fill: teal.lighten(93%)),
        node((3,1), [Pack], width: 3.0cm, height: 0.78cm, fill: teal.lighten(93%)),
        node((2,1), [Cycle · BMS], width: 3.0cm, height: 0.78cm, fill: amber.lighten(90%)),
        node((1,1), [Pulse · Fit], width: 3.0cm, height: 0.78cm, fill: teal.lighten(93%)),
        node((0,1), [Thermal · Charging], width: 3.0cm, height: 0.78cm, fill: teal.lighten(93%)),
        edge((5,1), (4,1), "->", stroke: teal + 0.8pt),
        edge((4,1), (3,1), "->", stroke: teal + 0.8pt),
        edge((3,1), (2,1), "->", stroke: teal + 0.8pt),
        edge((2,1), (1,1), "->", stroke: teal + 0.8pt),
        edge((1,1), (0,1), "->", stroke: teal + 0.8pt),
        // bridge
        edge((4,0), (5,1), "->", [26 values], label-pos: 0.55, stroke: amber + 1pt),
      )
    },
    caption: [Workbook map. Read Unit 1 left→right, then Unit 2 right→left. The Step-0 sheet copies 26 values; the pack-cycle sheet must reproduce Unit 1's 105.909 Wh/km within 1%. The hybrid and fuel-cell sheets are blank because the car is a BEV.],
  ) <fig:map>
  #v(0.4em)
  #grid(
    columns: (1fr, 1fr, 1fr),
    gutter: 0.8em,
    [
      #block(fill: teal.lighten(94%), stroke: (left: 3pt + teal), inset: 8pt, radius: 2pt)[
        #text(size: 8pt, weight: "bold", fill: teal)[UNIT 1] \
        #text(size: 11pt)[Can the car meet its claims?]
      ]
    ],
    [
      #block(fill: amber.lighten(93%), stroke: (left: 3pt + amber), inset: 8pt, radius: 2pt)[
        #text(size: 8pt, weight: "bold", fill: amber.darken(20%))[BRIDGE] \
        #text(size: 11pt)[26 values + 1% consistency check]
      ]
    ],
    [
      #block(fill: navy.lighten(94%), stroke: (left: 3pt + navy), inset: 8pt, radius: 2pt)[
        #text(size: 8pt, weight: "bold", fill: navy)[UNIT 2] \
        #text(size: 11pt)[Can the battery be rebuilt and verified?]
      ]
    ],
  )
  #v(0.6em)
  #align(center)[#text(size: 10pt, fill: muted)[Each box is a sheet; each arrow is a data dependency. The deck follows this order.]]
  #v(0.4em)
  #callout([WHY THIS ORDER?], [
    Unit 1 fixes the vehicle-level numbers; Unit 2 reuses them instead of retyping. The 1% check links the two workbooks.
  ])
]


// ============================================================
// 4 · UNIT 1 SECTION
// ============================================================
#section-slide("01", [Can the car meet its claims?], [We started with what Kia publishes, then made every missing number explicit.])

// ============================================================
// 5 · 1_SPECS
// ============================================================
#sl([Published facts, explicit estimates])[
  #sheettag[SPECIFICATION SHEET]
  #grid(
    columns: (auto, auto),
    gutter: 1.2em,
    align: center,
    [
      #figure(
        {
          set text(size: 10.5pt)
          table(
            columns: (1.15fr, auto, 1.05fr),
            align: center,
            stroke: none,
            inset: (x: 4pt, y: 3pt),
            table.hline(stroke: 0.8pt + ink),
            table.header([*Quantity*], [*Value*], [*Status*]),
            table.hline(stroke: 0.4pt + rule),
            [Gross energy], [51.4 kWh], [Published#cite(1)],
            [Usable energy], [48.83 kWh], [Derived: 95% DoD],
            [Pack voltage], [400 V], [Derived: sibling#cite(3)],
            [Kerb weight], [1,500 kg], [Derived: 3 methods],
            [Cd / A], [0.34 / 2.56 m²], [Review#cite(4) + 0.85 fill],
            [Top speed], [180 km/h], [Sibling limiter#cite(3)],
            table.hline(stroke: 0.8pt + ink),
          )
        },
        caption: [Key inputs. The specification sheet holds 46 values and 40 source cells; derived values are tagged in the remarks column.],
        kind: table,
      )
    ],
    [
      #callout([WHY DERIVE?], [
        Kia does not publish kerb mass, cell count, $C_d$, or a Syros EV top speed. We triangulated each one and kept the method in the cell.
      ])
      - *Usable energy:* 51.4 × 0.95; cross-checked by DC charge energy.
      - *Kerb weight:* GVW ceiling + ICE delta + pack mass; mean of three.
      - *Gear ratio:* $G = 10$ from the 180 km/h limiter; circular, flagged.
      - *Sensitivity:* 1,725 kg changes margins, not verdicts.
      #v(0.3em)
      #text(size: 9pt, fill: muted)[46 values · 40 source cells · non-published inputs tagged `DERIVED ESTIMATE`.]
    ],
  )
]

// ============================================================
// 6 · 1b_ICE_vs_EV
// ============================================================
#sl([An ICE control makes the change legible])[
  #sheettag[ICE COMPARISON SHEET]
  #grid(
    columns: (auto, auto),
    gutter: 1.4em,
    align: center,
    [
      #text(size: 9pt, fill: muted)[SUBSYSTEM CLASSIFICATION · EXAMPLES] \
      #grid(
        columns: (1fr, 1fr),
        gutter: 0.45em,
        [
          #block(width: 100%, height: 2.15cm, fill: teal.lighten(94%), stroke: (left: 3pt + teal), inset: 6pt, radius: 2pt)[*Common* #h(1fr) #key[6] \ #text(size: 9pt)[doors · wheels · suspension]]
        ],
        [
          #block(width: 100%, height: 2.15cm, fill: amber.lighten(93%), stroke: (left: 3pt + amber), inset: 6pt, radius: 2pt)[*Modified* #h(1fr) #key[7] \ #text(size: 9pt)[body · safety · braking · HVAC]]
        ],
        [
          #block(width: 100%, height: 2.15cm, fill: bad.lighten(94%), stroke: (left: 3pt + bad), inset: 6pt, radius: 2pt)[*Removed* #h(1fr) #key[5] \ #text(size: 9pt)[engine · fuel · DCT · ECU]]
        ],
        [
          #block(width: 100%, height: 2.15cm, fill: navy.lighten(94%), stroke: (left: 3pt + navy), inset: 6pt, radius: 2pt)[*Added* #h(1fr) #key[9] \ #text(size: 9pt)[motor · inverter · pack · charger]]
        ],
      )
      #callout([WHY AN ICE CONTROL?], [
        It isolates what the electrification actually changes. The body, wheelbase and suspension are shared; the powertrain is not.
      ])
    ],
    [
      #figure(
        {
          set text(size: 10.5pt)
          table(
            columns: (1.1fr, auto, auto),
            align: center,
            stroke: none,
            inset: (x: 4pt, y: 3pt),
            table.hline(stroke: 0.8pt + ink),
            table.header([*Metric*], [*Syros EV*], [*Syros ICE*]),
            table.hline(stroke: 0.4pt + rule),
            [Kerb weight], [1,500 kg], [1,260 kg],
            [Peak power], [126 kW], [88.3 kW],
            [Peak torque], [255 N·m], [172 N·m],
            [0–100 km/h], [8.1 s], [12.06 s],
            [Price], [₹19.99 L], [₹14.99 L],
            [Running cost], [#key[₹0.79/km]], [₹6.09/km],
            table.hline(stroke: 0.8pt + ink),
          )
        },
        caption: [Quantitative comparison. The EV wins on torque, acceleration and running cost; the ICE wins on purchase price.],
        kind: table,
      )
      #src([Sources: Kia brochures#cite(1) and price lists; Autocar India#cite(5); TNERC EV tariff as recorded in `1b`.])
    ],
  )
  #v(0.4em)
  #callout([WHY IT MATTERS], [
    Same body, different powertrain: +240 kg and +37.7 kW, with the engine, fuel tank, DCT and engine ECU removed. The EV is a re-architected car, not a new platform.
  ], accent: navy)
]

// ============================================================
// 7 · 2_REQUIREMENTS + V-MODEL
// ============================================================
#sl([Every claim becomes a shall statement])[
  #sheettag[REQUIREMENTS SHEET]
  #grid(
    columns: (auto, auto),
    gutter: 1.2em,
    align: center,
    [
      #grid(
        columns: (1fr, 1fr, 1fr),
        gutter: 0.35em,
        [
          #block(fill: teal.lighten(94%), stroke: (left: 2pt + teal), inset: 4pt, radius: 2pt)[#text(size: 7.5pt, weight: "bold", fill: teal)[R-PERF-01] \ #text(size: 8.5pt)[180 km/h] \ #text(size: 7.5pt, weight: "bold", fill: goodc)[PASS]]
        ],
        [
          #block(fill: teal.lighten(94%), stroke: (left: 2pt + teal), inset: 4pt, radius: 2pt)[#text(size: 7.5pt, weight: "bold", fill: teal)[R-PERF-02] \ #text(size: 8.5pt)[0–100 ≤ 8.1 s] \ #text(size: 7.5pt, weight: "bold", fill: goodc)[PASS]]
        ],
        [
          #block(fill: teal.lighten(94%), stroke: (left: 2pt + teal), inset: 4pt, radius: 2pt)[#text(size: 7.5pt, weight: "bold", fill: teal)[R-PERF-03] \ #text(size: 8.5pt)[8% grade] \ #text(size: 7.5pt, weight: "bold", fill: goodc)[PASS]]
        ],
        [
          #block(fill: bad.lighten(94%), stroke: (left: 2pt + bad), inset: 4pt, radius: 2pt)[#text(size: 7.5pt, weight: "bold", fill: bad)[R-ENER-01] \ #text(size: 8.5pt)[≥ 526 km] \ #text(size: 7.5pt, weight: "bold", fill: bad)[CHECK]]
        ],
        [
          #block(fill: teal.lighten(94%), stroke: (left: 2pt + teal), inset: 4pt, radius: 2pt)[#text(size: 7.5pt, weight: "bold", fill: teal)[R-ENER-02] \ #text(size: 8.5pt)[≤ 106 Wh/km] \ #text(size: 7.5pt, weight: "bold", fill: goodc)[PASS]]
        ],
        [
          #block(fill: teal.lighten(94%), stroke: (left: 2pt + teal), inset: 4pt, radius: 2pt)[#text(size: 7.5pt, weight: "bold", fill: teal)[R-CHG-01] \ #text(size: 8.5pt)[≥ 100 kW DC] \ #text(size: 7.5pt, weight: "bold", fill: goodc)[PASS]]
        ],
        [
          #block(fill: paper, stroke: 0.5pt + rule, inset: 4pt, radius: 2pt)[#text(size: 7.5pt, weight: "bold")[R-SAFE-01] \ #text(size: 8.5pt)[HV interlock] \ #text(size: 7.5pt, fill: muted)[verify]]
        ],
        [
          #block(fill: paper, stroke: 0.5pt + rule, inset: 4pt, radius: 2pt)[#text(size: 7.5pt, weight: "bold")[R-INT-01] \ #text(size: 8.5pt)[Kia Connect] \ #text(size: 7.5pt, fill: muted)[verify]]
        ],
        [
          #block(fill: paper, stroke: 0.5pt + rule, inset: 4pt, radius: 2pt)[#text(size: 7.5pt, weight: "bold")[R-FUN-01] \ #text(size: 8.5pt)[regen 0–3] \ #text(size: 7.5pt, fill: muted)[verify]]
        ],
      )
      #v(0.35em)
      #text(size: 10pt, fill: muted)[6 computed · #good[5 PASS] · #warn[1 CHECK] · 3 qualitative]
      #v(0.25em)
      #text(size: 8.5pt, fill: muted)[Qualitative requirements are verified by inspection or functional test, not calculation.]
    ],
    [
      #figure(
        cetz.canvas(length: 1.15cm, {
          import cetz.draw: *
          let bx(cx, cy, label, fill: paper, stroke: navy + 0.6pt) = {
            rect((cx - 0.6, cy - 0.25), (cx + 0.6, cy + 0.25), radius: 0.06, fill: fill, stroke: stroke)
            content((cx, cy), text(size: 7pt, label))
          }
          // V with a short flat bottom
          line((1.0, 2.8), (2.4, 1.8), (3.8, 0.8), (5.1, 0.8), (6.3, 1.8), (7.7, 2.8), stroke: navy + 1.2pt)
          bx(1.0, 2.8, [Stakeholder])
          bx(2.4, 1.8, [System req.], fill: teal.lighten(90%), stroke: teal + 1.2pt)
          bx(3.8, 0.8, [Subsystem])
          bx(5.1, 0.8, [Unit test])
          bx(6.3, 1.8, [System test])
          bx(7.7, 2.8, [Acceptance])
          // verification link
          line((3.0, 1.8), (5.7, 1.8), mark: (end: ">"), stroke: teal + 0.6pt, dash: "dashed")
          content((0.5, 3.35), text(size: 7pt, fill: muted)[decomposition])
          content((7.0, 3.35), text(size: 7pt, fill: muted)[verification])
        }),
        caption: [V-model placement. The requirement sheet is the system-requirement vertex; Activities 3–4 close the verification loop.],
      ) <fig:vmodel>
      #callout([CHECK IS NOT FAILURE], [
        R-ENER-01 disagrees by 12.3%. The claim is a certified MIDC result; our model is a cycle-averaged loss model. The gap is explainable, and it is the one open requirement.
      ])
      #src([Left branch: decomposition. Right branch: verification. The dashed arrow is the traceability link recorded in column G.])
    ],
  )
  #v(0.35em)
  #callout([WHY THE V-MODEL?], [
    It forces every requirement to have a verification activity on the right branch. The three qualitative requirements are the ones we could not close by calculation.
  ], accent: navy)
]

// ============================================================
// 8 · 3_DYNAMICS + 3_MIDC
// ============================================================
#sl([One cycle, two checks])[
  #sheettag[DYNAMICS + MIDC SHEETS]
  #grid(
    columns: (auto, auto),
    gutter: 1.2em,
    align: center,
    [
      #text(size: 13pt)[
        $ P_"batt" = F_"trac" v / eta $ <eq:power>
      ]
      #text(size: 13pt)[
        $ R = E_"use" / e_"MIDC" $ <eq:range>
      ]
      - 1,180 s · 10.667 km · 1 s steps.
      - Traction #key[#box[1,302.3 Wh]], braking #key[#box[326.2 Wh]], net #key[#box[1,129.8 Wh]].
      - #key[105.91 Wh/km] → #key[461 km] predicted.
      - Claim: 526 km. Gap: #warn[−12.3%].
      - The gap is expected: single $eta$, fixed $mu$, no thermal or motor-map effects.
    ],
    [
      #let midc = csv("data/midc.csv").slice(1)
      #let mt = midc.map(r => float(r.at(0)))
      #let mv = midc.map(r => float(r.at(1)))
      #let mp = midc.map(r => float(r.at(2)))
      #figure(
        {
          set text(size: 9pt)
          grid(
            columns: 1,
            gutter: 0.35em,
            lq.diagram(
              width: 100%, height: 3.9cm, cycle: (teal,),
              xaxis: (ticks: (0, 200, 400, 600, 800, 1000, 1200), subticks: none),
              yaxis: (ticks: (0, 30, 60, 90)),
              xlabel: [time (s)], ylabel: [speed (km/h)],
              lq.plot(mt, mv, color: teal, stroke: teal + 1pt),
            ),
            lq.diagram(
              width: 100%, height: 3.9cm, cycle: (amber,),
              xaxis: (ticks: (0, 200, 400, 600, 800, 1000, 1200), subticks: none),
              yaxis: (ticks: (-30, -15, 0, 15, 30)),
              xlabel: [time (s)], ylabel: [battery power (kW)],
              lq.plot(mt, mp, color: amber, stroke: amber + 1pt),
              lq.plot((0, 1200), (0, 0), mark: none, stroke: (paint: muted, thickness: 0.6pt, dash: "dashed")),
            ),
          )
        },
        caption: [MIDC speed profile and battery power from the MIDC sheet. Positive power is discharge; negative power is regen.],
      ) <fig:midc>
    ],
  )
  #src([Cycle: MoRTH/CMVR/TAP-115/116 Issue 4, Tables II–III#cite(6). Values from the MIDC sheet.])
]

// ============================================================
// 9 · 4_SIZING
// ============================================================
#sl([The motor has margin; the battery does not])[
  #sheettag[SIZING SHEET]
  #grid(
    columns: (auto, auto),
    gutter: 1.2em,
    align: center,
    [
      #figure(
        {
          set text(size: 9pt)
          lq.diagram(
            width: 100%, height: 5.4cm, cycle: (teal,),
            xaxis: (ticks: ((0, [Chk 1]), (1, [Chk 3]), (2, [Chk 4]), (3, [Chk 8]), (4, [Chk 10])), subticks: none),
            yaxis: (ticks: (0, 1, 2, 3, 4, 5)),
            ylabel: [fitted ÷ required],
            lq.bar(range(5), (1.572, 1.508, 4.328, 0.877, 1.902), fill: (teal, teal, teal, bad, teal), width: 0.55),
            lq.plot((-0.5, 4.5), (1, 1), mark: none, stroke: (paint: muted, thickness: 0.8pt, dash: "dashed")),
          )
        },
        caption: [Sizing margin by check. A bar below 1.0 means the fitted component is smaller than the requirement. Chk 8 is the only short check.],
      ) <fig:sizing>
    ],
    [
      - *Top speed:* 80.2 kW required; 126 kW fitted → #key[1.57×].
      - *0–100 km/h:* 83.5 kW required; 126 kW → #key[1.51×].
      - *8% grade:* 577 N·m at the wheel; 2,499 N·m available → #key[4.33×]. The lecture target is mild.
      - *526 km:* 55.7 kWh required; #warn[48.83 kWh fitted] → #warn[0.88×].
      - *Interpretation:* the motor is sized by acceleration; the battery is sized by range.
      #callout([THE RANGE CHECK], [
        It is not a design failure. It is the gap between a cycle-averaged model and a certified MIDC claim — and it is the reason R-ENER-01 is CHECK.
      ])
    ],
  )
]

// ============================================================
// 10 · UNIT 2 SECTION
// ============================================================
#section-slide("02", [Can the battery be rebuilt and verified?], [From a representative cell to a 109S2P pack, a BMS, a thermal case, and a charging plan.])

// ============================================================
// 11 · 0_FROM_UNIT1 + 5_CELL
// ============================================================
#sl([A representative cell, declared])[
  #sheettag[STEP-0 + CELL SHEETS]
  #grid(
    columns: (1fr, 1fr),
    gutter: 1.3em,
    align: center,
    [
      #figure(
        {
          set text(size: 11pt)
          table(
            columns: (1.2fr, auto),
            align: center,
            stroke: none,
            inset: (x: 4pt, y: 3.2pt),
            table.hline(stroke: 0.8pt + ink),
            table.header([*Cell passport*], [*Value*]),
            table.hline(stroke: 0.4pt + rule),
            [Part number], [LG E66a],
            [Chemistry / format], [NMC712 / graphite pouch],
            [Nominal voltage], [3.657 V],
            [Capacity], [64.6 Ah],
            [Mass], [897 g],
            [Continuous / charge], [121 A / 167 A],
            [DCIR], [1.37 mΩ],
            [Energy], [#key[236.2 Wh]],
            [Gravimetric density], [#key[263 Wh/kg]],
            [Volumetric density], [#key[555 Wh/L]],
            [C-rate], [1.87C / 2.59C],
            table.hline(stroke: 0.8pt + ink),
          )
        },
        caption: [Representative cell data#cite(8). The E66a is documented and of the same capacity class; it is not Kia's actual cell.],
        kind: table,
      )
      #v(0.4em)
      #block(fill: paper, stroke: 0.5pt + rule, inset: 8pt, radius: 2pt)[
        #text(size: 9pt, fill: muted)[DERIVED FROM THE DATASHEET] \
        #text(size: 10.5pt)[$E = 3.657 × 64.6 = 236.2$ Wh · $236.2/0.897 = 263$ Wh/kg · $0.104 × 0.0117 × 0.350 = 0.426$ L]
      ]
    ],
    [
      #callout([WHY E66A?], [
        Kia does not publish its cell part number. A documented NMC pouch cell makes the rebuild reproducible and lets every parameter be sourced. The limitation is stated on the slide, not hidden.
      ])
      - *Step 0* copies 26 values once; no retyping.
      - Consistency: Unit 2 MIDC Wh/km must match Unit 1 within #key[1%].
      - *Why not the exact cell?* It is not public.
      - *If the cell changes:* mass, DCIR, C-rate; the arithmetic does not.
    ],
  )
]

// ============================================================
// 12 · 6_PACK
// ============================================================
#sl([109S2P is the closest integer build])[
  #sheettag[PACK SHEET]
  #grid(
    columns: (1fr, 1fr),
    gutter: 1.2em,
    align: center,
    [
      #text(size: 13pt)[
        $ N_s = round(V_"pack" / V_"cell") = round(400 / 3.657) = 109 $ <eq:ns>
      ]
      #text(size: 13pt)[
        $ N_p = round(E_"gross" / (N_s V_"cell" Q_"cell")) = 2 $ <eq:np>
      ]
      #figure(
        cetz.canvas(length: 1.1cm, {
          import cetz.draw: *
          let cell(x, y) = {
            rect((x, y), (x + 1.4, y + 0.5), radius: 0.06, fill: teal.lighten(93%), stroke: teal + 0.7pt)
            content((x + 0.7, y + 0.25), text(size: 6pt)[cell])
          }
          // string 1
          cell(0, 1.3)
          cell(1.8, 1.3)
          content((3.15, 1.55), text(size: 8pt)[…])
          cell(3.7, 1.3)
          line((1.4, 1.55), (1.8, 1.55), stroke: teal + 0.7pt)
          line((3.2, 1.55), (3.7, 1.55), stroke: teal + 0.7pt)
          // string 2
          cell(0, 0.4)
          cell(1.8, 0.4)
          content((3.15, 0.65), text(size: 8pt)[…])
          cell(3.7, 0.4)
          line((1.4, 0.65), (1.8, 0.65), stroke: teal + 0.7pt)
          line((3.2, 0.65), (3.7, 0.65), stroke: teal + 0.7pt)
          // series dimension
          line((0, -0.25), (5.1, -0.25), mark: (start: "|", end: "|"), stroke: muted + 0.6pt)
          content((2.55, -0.55), text(size: 7pt)[109 series groups])
          // parallel bracket
          line((-0.35, 0.4), (-0.35, 1.8), mark: (start: "|", end: "|"), stroke: amber + 0.8pt)
          content((-0.55, 1.1), anchor: "east", text(size: 7pt)[2P])
          // terminals
          line((0, 1.55), (-0.15, 1.55), stroke: navy + 1pt)
          content((-0.2, 1.55), anchor: "east", text(size: 7pt)[+])
          line((5.1, 1.55), (5.25, 1.55), stroke: navy + 1pt)
          content((5.3, 1.55), anchor: "west", text(size: 7pt)[−])
        }),
        caption: [Pack topology: 2 parallel strings of 109 series groups = 218 cells. Schematic, not a CAD layout.],
      ) <fig:pack>
    ],
    [
      #figure(
        {
          set text(size: 10.5pt)
          table(
            columns: (1.1fr, auto),
            align: center,
            stroke: none,
            inset: (x: 4pt, y: 2.5pt),
            table.hline(stroke: 0.8pt + ink),
            table.header([*Result*], [*Value*]),
            table.hline(stroke: 0.4pt + rule),
            [Cells], [218],
            [Rebuilt energy], [#key[51.5008 kWh]],
            [Difference vs 51.4], [#good[+0.196%]],
            [Pack capacity], [129.2 Ah],
            [Max / min voltage], [457.8 V / 272.5 V],
            [Cell mass], [195.55 kg],
            [Cell-to-pack], [60.9%],
            [Pack density], [160.1 Wh/kg],
            [Peak cell current], [169.2 A (2.62C)],
            [DC cell current], [125.0 A (1.94C)],
            table.hline(stroke: 0.8pt + ink),
          )
        },
        caption: [Rebuild results from the pack sheet using the representative E66a cell#cite(8). The energy match is 0.2%; the module voltage is the open design issue.],
        kind: table,
      )
      #callout([THE MODULE CONSTRAINT], [
        One module of 109 series cells sits at #warn[398.6 V], above the 60 V service limit. A production pack would use 108S or 110S to keep modules serviceable.
      ], accent: bad)
    ],
  )
]

// ============================================================
// 13 · 0_MIDC + 7_BMS
// ============================================================
#sl([The pack inherits the cycle])[
  #sheettag[PACK-CYCLE + BMS SHEETS]
  #grid(
    columns: (0.92fr, 1.08fr),
    gutter: 1.2em,
    align: center,
    [
      #text(size: 13pt)[
        $ "SoC"_k = "SoC"_(k-1) - (I_"cell" Delta t) / (3600 Q_"cell") $ <eq:soc>
      ]
      - 1,181 samples; pack/cell current, Coulomb SoC, $I^2 R$ heat.
      - Peak cell on MIDC: #key[27.2 A].
      - Peak motor: #key[169.2 A] (pulse, < 297 A).
      - #key[7] × LTC6813 AFEs (18 ch) for 109 series groups.
      - #key[2] coolant sensors: inlet and outlet.
      - CAN: SoC 100 ms; V/I 10 ms; limits 100 ms.
      #callout([THE BRIDGE], [
        If the pack-cycle sheet does not reproduce Unit 1's 105.9 Wh/km within 1%, the Unit 2 chain is invalid. That check is the reason the two workbooks form one chain of evidence.
      ], accent: amber)
    ],
    [
      #figure(
        cetz.canvas(length: 0.95cm, {
          import cetz.draw: *
          let box(x, y, w, h, label, fill: paper) = {
            rect((x, y), (x + w, y + h), radius: 0.06, fill: fill, stroke: navy + 0.6pt)
            content((x + w/2, y + h/2), text(size: 6.5pt, label))
          }
          box(0.0, 1.2, 2.2, 0.7, [109S2P cells], fill: teal.lighten(94%))
          box(2.9, 1.2, 2.0, 0.7, [7 × AFE], fill: amber.lighten(92%))
          box(5.6, 1.2, 2.2, 0.7, [BMS controller], fill: teal.lighten(94%))
          box(8.5, 1.2, 2.0, 0.7, [VCU / CAN], fill: paper)
          box(5.6, 0.0, 2.2, 0.55, [coolant sensors], fill: paper)
          line((2.2, 1.55), (2.9, 1.55), mark: (end: ">"), stroke: teal + 0.8pt)
          line((4.9, 1.55), (5.6, 1.55), mark: (end: ">"), stroke: teal + 0.8pt)
          line((7.8, 1.55), (8.5, 1.55), mark: (end: ">"), stroke: teal + 0.8pt)
          line((6.7, 0.55), (6.7, 1.2), mark: (end: ">"), stroke: amber + 0.8pt)
          content((0.0, 2.2), anchor: "west", text(size: 6.5pt, fill: muted)[measurement])
          content((5.6, 2.2), anchor: "west", text(size: 6.5pt, fill: muted)[protection & communication])
        }),
        caption: [BMS sensing and communication chain. The pack model and the BMS share the same 1 s MIDC cycle.],
      ) <fig:bms>
      #src([AFE choice: LTC6813, 18 channels per IC#cite(10). Two temperature sensors measure coolant inlet/outlet, not every cell.])
    ],
  )
]

// ============================================================
// 14 · 7_BMS BALANCING
// ============================================================
#sl([Passive balancing does not close in one shift])[
  #sheettag[BMS SHEET]
  #grid(
    columns: (auto, auto),
    gutter: 1.2em,
    align: center,
    [
      #text(size: 13pt)[
        $ I_"bleed" = V_"cell" / R_"bleed" = 3.657 / 100 = 36.6 " mA" $ <eq:bleed-i>
      ]
      #text(size: 13pt)[
        $ Q_"bleed" = Delta "SoC" · Q_"cell" · N_p = 2.58 " Ah" $ <eq:bleed-q>
      ]
      #text(size: 13pt)[
        $ t_"bleed" = Q_"bleed" / I_"bleed" = 70.7 " h" $ <eq:bleed-t>
      ]
      - 100 Ω bleed → #key[0.134 W] per resistor.
      - A 2% SoC correction is not a serviceable task in one shift.
      #callout([DESIGN CONSEQUENCE], [
        If we keep 100 Ω passive balancing, then the pack needs 70.7 h to correct 2% imbalance. That is why the workbook recommends active balancing.
      ], accent: bad)
    ],
    [
      #figure(
        {
          set text(size: 9pt)
          lq.diagram(
            width: 100%, height: 5.2cm, cycle: (bad,),
            xaxis: (ticks: ((0, [Passive 100 Ω]), (1, [One shift])), subticks: none),
            yaxis: (lim: (0, 85), ticks: (0, 20, 40, 60, 80)),
            ylabel: [time (h)],
            lq.bar((0, 1), (70.7, 8.0), fill: (bad, teal), width: 0.5),
          )
        },
        caption: [Balancing time for a 2% SoC correction. A single 8 h shift is not enough with 100 Ω passive bleed.],
      ) <fig:balance>
      #src([Design inputs: the BMS sheet, rows 17–22. The 8 h shift is a service assumption, not a workbook input.])
    ],
  )
]

// ============================================================
// 15 · 8_PULSE_DATA + 8_FIT
// ============================================================
#sl([Fit the cell, not the datasheet])[
  #sheettag[PULSE + CELL-FIT SHEETS]
  #grid(
    columns: (auto, auto),
    gutter: 1.2em,
    align: center,
    [
      #text(size: 13pt)[
        $ V = U_"oc" - I R_0 - v_"RC" $ <eq:rc-v>
      ]
      #text(size: 13pt)[
        $ (dif v_"RC")/(dif t) = -v_"RC"/(R_1 C_1) + I/C_1 $ <eq:rc-dyn>
      ]
      - Public CALB 58 Ah NMC HPPC pulse, 25 °C, ~80% SoC.
      - 58 A discharge, 30 s on, then rest; 694 samples.
      - $R_0 = #key[1.217 mΩ]$ from the instantaneous step.
      - $R_1 = #key[0.812 mΩ]$; $tau = #key[24.97 s]$; $C_1 = #key[30,766 F]$.
      - Pack resistance: $R_0 · N_s/N_p = #key[66.35 mΩ]$.
      - E66a datasheet DCIR is 1.37 mΩ; the 11% difference is reasonable for a different cell.
    ],
    [
      #let pulse = csv("data/hppc.csv").slice(1)
      #let pt = pulse.map(r => float(r.at(0)))
      #let pi = pulse.map(r => float(r.at(1)))
      #let pv = pulse.map(r => float(r.at(2)))
      #figure(
        {
          set text(size: 9pt)
          grid(
            columns: 1,
            gutter: 0.35em,
            lq.diagram(
              width: 100%, height: 3.6cm, cycle: (teal,),
              xaxis: (ticks: (0, 100, 200, 300, 400, 500, 600), subticks: none),
              yaxis: (ticks: (0, 20, 40, 60)),
              xlabel: [time (s)], ylabel: [current (A)],
              lq.plot(pt, pi, color: teal, stroke: teal + 1pt),
              lq.plot((119.56, 119.56), (0, 60), mark: none, stroke: (paint: muted, thickness: 0.6pt, dash: "dashed")),
              lq.plot((149.551, 149.551), (0, 60), mark: none, stroke: (paint: muted, thickness: 0.6pt, dash: "dashed")),
            ),
            lq.diagram(
              width: 100%, height: 3.6cm, cycle: (amber,),
              xaxis: (ticks: (0, 100, 200, 300, 400, 500, 600), subticks: none),
              yaxis: (ticks: (3.88, 3.92, 3.96, 4.00, 4.04)),
              xlabel: [time (s)], ylabel: [voltage (V)],
              lq.plot(pt, pv, color: amber, stroke: amber + 1pt),
              lq.plot((119.56, 119.56), (3.88, 4.04), mark: none, stroke: (paint: muted, thickness: 0.6pt, dash: "dashed")),
              lq.plot((149.551, 149.551), (3.88, 4.04), mark: none, stroke: (paint: muted, thickness: 0.6pt, dash: "dashed")),
            ),
          )
        },
        caption: [Measured HPPC pulse used in the cell-fit sheet. Dashed lines mark the current step on/off; the ohmic jump gives $R_0$, the relaxation gives $R_1 C_1$.],
      ) <fig:hppc>
      #src([Data: CALB Cell 4-5 HPPC, Zenodo 10.5281/zenodo.22301764#cite(7). The E66a#cite(8) is a different cell; the fit is representative, not exact.])
    ],
  )
]

// ============================================================
// 16 · 9_THERMAL
// ============================================================
#sl([Liquid cooling is not optional])[
  #sheettag[THERMAL SHEET]
  #grid(
    columns: (auto, auto),
    gutter: 1.2em,
    align: center,
    [
      #text(size: 13pt)[
        $ Q = I^2 R $ <eq:heat>
      ]
      #text(size: 13pt)[
        $ Delta T = Q / (m c_p) $ <eq:dt>
      ]
      - 100 kW DC → #key[250 A] pack current.
      - Heat: #key[4.15 kW] with the HPPC fit; #key[4.67 kW] with datasheet DCIR.
      - Thermal mass: 218 × 0.897 × 1,040 → #key[#box[203 kJ/K]]
      - Without cooling: #warn[47.7 K] (fit) or #warn[53.7 K] (datasheet).
      - Comfort window 15–30 °C; both bases exceed it.
    ],
    [
      #figure(
        {
          set text(size: 9pt)
          lq.diagram(
            width: 100%, height: 5.2cm, cycle: (teal,),
            xaxis: (ticks: ((0, [HPPC fit]), (1, [Datasheet])), subticks: none),
            yaxis: (ticks: (0, 15, 30, 45, 60)),
            ylabel: [ΔT without cooling (K)],
            lq.bar((0, 1), (47.7, 53.7), fill: (teal, amber), width: 0.5),
            lq.plot((-0.5, 1.5), (15, 15), mark: none, stroke: (paint: bad, thickness: 0.8pt, dash: "dashed")),
          )
        },
        caption: [Temperature rise over 39 min of 100 kW charging with no cooling. The dashed line is the 15 K comfort threshold.],
      ) <fig:thermal>
      #src([Case study: Hyundai Kona / Ioniq LG Nanjing folded anode tab, NHTSA 21V-127#cite(11). BMS should flag voltage spread and temperature, not just one cell.])
    ],
  )
]

// ============================================================
// 17 · 10_CHARGING
// ============================================================
#sl([One stop, because the math says so])[
  #sheettag[CHARGING SHEET]
  #grid(
    columns: (auto, auto),
    gutter: 1.2em,
    align: center,
    [
      - CBE → BLR: #key[360 km] at 80 km/h.
      - Consumption: #key[126.3 Wh/km] → #key[45.5 kWh].
      - Start 90%; reserve 10%; charge to 80%.
      - Available: #key[39.1 kWh], added #key[34.2 kWh].
      - Stops: #key[1]. Charge: #key[39 min] + 15 min overhead.
      - Total: #key[5.4 h]. AC 0–100%: #key[4.67 h].
      #callout([WHY 80%?], [
        The 10–80% window is the published fast-charge window#cite(1). Charging to 100% hits the CC–CV taper: more time, more heat, and no benefit for this trip.
      ])
    ],
    [
      #figure(
        cetz.canvas(length: 1.1cm, {
          import cetz.draw: *
          line((0, 0.8), (10, 0.8), stroke: navy + 1.4pt)
          circle((0, 0.8), radius: 0.13, fill: teal, stroke: none)
          circle((5, 0.8), radius: 0.13, fill: amber, stroke: none)
          circle((10, 0.8), radius: 0.13, fill: teal, stroke: none)
          content((0, 1.25), text(size: 7pt)[CBE])
          content((5, 1.25), text(size: 7pt)[1 stop])
          content((10, 1.25), text(size: 7pt)[BLR])
          content((0, 0.25), anchor: "west", text(size: 6.5pt)[90%])
          content((5, 0.25), text(size: 6.5pt)[10% → 80%])
          content((10, 0.25), anchor: "east", text(size: 6.5pt)[10%])
          content((5, -0.2), text(size: 6.5pt, fill: muted)[360 km])
        }),
        caption: [One-stop route. The SoC labels show the start, the charge window at the stop, and the arrival reserve; the energy arithmetic is in the charging sheet.],
      ) <fig:trip>
      #v(0.3em)
      #grid(
        columns: (1fr, 1fr),
        gutter: 0.35em,
        [
          #block(fill: paper, stroke: 0.5pt + rule, inset: 6pt, radius: 2pt)[
            #text(size: 8pt, fill: muted)[DC] \ #text(size: 10pt)[CCS2]
          ]
        ],
        [
          #block(fill: paper, stroke: 0.5pt + rule, inset: 6pt, radius: 2pt)[
            #text(size: 8pt, fill: muted)[AC] \ #text(size: 10pt)[Type 2]
          ]
        ],
        [
          #block(fill: paper, stroke: 0.5pt + rule, inset: 6pt, radius: 2pt)[
            #text(size: 8pt, fill: muted)[MODES] \ #text(size: 10pt)[IEC 61851 · 3 / 4]
          ]
        ],
        [
          #block(fill: paper, stroke: 0.5pt + rule, inset: 6pt, radius: 2pt)[
            #text(size: 8pt, fill: muted)[COMMS] \ #text(size: 10pt)[DIN 70121 · ISO 15118]
          ]
        ],
      )
      #text(size: 8pt, fill: muted)[Kia does not state IS 17017 / AIS-138 compliance; V2L yes, V2G not published.#cite(12)]
    ],
  )
]

// ============================================================
// 18 · ASSUMPTIONS / LIMITATIONS
// ============================================================
#sl([Assumptions, limitations, and verification])[
  #grid(
    columns: (auto, auto),
    gutter: 1.4em,
    align: center,
    [
      #text(size: 10pt, weight: "bold", fill: teal)[ASSUMPTIONS]
      #v(0.3em)
      - *Kerb mass:* 1,500 kg from a 3-method estimate, capped by GVW.
      - *Energy window:* 95% usable DoD; 400 V pack; $G = 10$.
      - *Aerodynamics:* $C_d = 0.34$; $A = 2.56$ m² from the 0.85 fill factor.
      - *Cell:* LG E66a is a representative cell, not Kia's cell.
      - *Cycle model:* single $eta$, fixed $mu$, no thermal or motor-map effects.
    ],
    [
      #text(size: 10pt, weight: "bold", fill: bad)[LIMITATIONS]
      #v(0.3em)
      - Unit 2 cached values need a recalculate-and-save before submission.
      - The thermal sheet text says 54 K; the HPPC-fit basis gives #warn[47.7 K].
      - The pack sheet says 458.2 V; $109 × 4.2 = #key[457.8 V]$.
      - The cell-fit sheet leaves the model RMS error blank.
      - One 109S module sits at 398.6 V, above the 60 V service limit.
      - Only two coolant sensors; no per-cell temperature map.
    ],
  )
  #v(0.4em)
  #callout([VERIFICATION STATUS], [
    Six requirements are closed by calculation: #good[five PASS], #warn[one CHECK]. Three qualitative requirements are verified by inspection or functional test. The CHECK is explained by the certified-cycle gap, not hidden.
  ], accent: navy)
]

// ============================================================
// 19 · CLOSING
// ============================================================
#slide(config: config-page(fill: navy, header: none, footer: none, margin: 2em))[
  #align(center + horizon)[
    #set text(font: "New Computer Modern", fill: paper)
    #text(size: 10pt, weight: "bold", fill: amber)[CLOSING STATEMENT]
    #v(0.5em)
    #text(size: 30pt, weight: "bold")[The workbook is the evidence.]
    #v(0.7em)
    #line(length: 35%, stroke: 2.5pt + amber)
    #v(0.7em)
    #text(size: 15pt)[
      Every published number has a source. \
      Every derived number has a method. \
      Every unmet target has an explanation.
    ]
    #v(0.8em)
    #text(size: 11pt, fill: paper.transparentize(20%))[
      Unit 1: 5 PASS · 1 CHECK. Unit 2: 51.50 kWh rebuild · 66.35 mΩ pack · one charging stop.
    ]
  ]
]

// ============================================================
// 20 · REFERENCES
// ============================================================
#sltop([References])[
  #set text(size: 10pt)
  #set align(left)
  #set par(justify: false)
  #grid(
    columns: (1fr, 1fr),
    gutter: 1.6em,
    align: left,
    [
      [1] Kia India, *Syros EV brochure 2026*; *Syros EV owner's manual 2026*. kia.com.
      [2] Kia India, *Syros price list and EV warranty policy*. kia.com.
      [3] Hyundai India, *Creta Electric specifications* (shared 51.4 kWh / 126 kW powertrain; 400 V, 180 km/h). hyundai.com.
      [4] Team-BHP, *2026 Kia Syros EV review* (Cd 0.34). team-bhp.com.
      [5] Autocar India, *Kia Syros EV specifications and review*; CarWale first drive; The Hindu review.
      [6] MoRTH/CMVR/TAP-115/116 Issue 4, Chapter 3, Tables II–III: MIDC cycle and reference mass.
    ],
    [
      [7] CALB Cell 4-5 HPPC dataset, Zenodo 10.5281/zenodo.22301764 (CC BY 4.0).
      [8] Battery Design, *LG E66a*; Batemo Cell Explorer, *LG Chem E66a*. batterydesign.net; batemo.com.
      [9] Sandia NMC cycle-life study, DOI 10.1149/1945-7111/abae37.
      [10] Analog Devices, *LTC6813-1* 18-channel battery monitor. analog.com.
      [11] NHTSA recall 21V-127, Hyundai Kona / Ioniq LG Nanjing cells, 2021.
      [12] AIS-156, IS 16893, IS 17017, IEC 61851, ISO 15118 / DIN 70121 (standards referenced in the charging sheet).
    ],
  )
  #v(0.6em)
  #callout([SOURCE REGISTER], [
    Primary data: the Unit 1 and Unit 2 team workbooks. Every derived value is tagged in the workbook; every cited value was cross-checked against the source or the workbook formula. The calculation trail and symbol register follow in the backup.
  ], accent: navy)
]

// ============================================================
// BACKUP · CALCULATION TRAIL 1/3
// ============================================================
#sltop([Backup — calculation trail (1/3)])[
  #sheettag[BACKUP · VEHICLE AND CYCLE]
  #set text(size: 11.5pt)
  #trail((
    ([Kerb mass], [mean of 1,590 · 1,510 · 1,401], [1,500 kg]),
    ([Usable energy], [51.4 × 0.95], [48.83 kWh]),
    ([Frontal area], [0.85 × 1.805 × 1.670], [2.562 m²]),
    ([Wheel radius], [(17×25.4/2 + 215×0.55)/1000], [0.33415 m]),
    ([Max motor speed], [(180/3.6)/(2π×0.33415)×60×10], [14,290 rpm]),
    ([Top-speed check], [(14290/10)×2π×0.33415/60×3.6], [180.013 km/h]),
    ([MIDC consumption], [1129.77/10.667], [105.909 Wh/km]),
    ([Predicted range], [48.83/105.909×1000], [461.05 km]),
    ([Range gap], [(461.05 − 526)/526], [−12.35%]),
  ))
  #src([Linear notation: “/” is division, “×” is multiplication. First row: (GVW − payload), (ICE kerb + EV delta), (ICE kerb + pack − ICE powertrain).])
  #v(0.4em)
  #callout([WHAT THIS SHOWS], [
    The model gives 105.9 Wh/km and 461 km; the certified claim is 12.35% higher.
  ])
]

// ============================================================
// BACKUP · CALCULATION TRAIL 2/3
// ============================================================
#sltop([Backup — calculation trail (2/3)])[
  #sheettag[BACKUP · SIZING AND PACK]
  #set text(size: 10.5pt)
  #trail((
    ([Top-speed power], [(0.5×1.2×0.34×2.56×50² + 0.01×1600×9.81×50)/0.91238/1000], [80.15 kW]),
    ([0–100 power], [0.5×1600×(100/3.6)²/8.1/0.91238/1000], [83.53 kW]),
    ([Grade torque], [(1600×0.2 + 0.01×1600×9.81×cos θ + 1600×9.81×sin θ)×0.33415; θ = tan⁻¹(0.08)], [577.46 N·m]),
    ([Battery energy for 526 km], [105.909×526/1000], [55.708 kWh]),
    ([Cell energy], [3.657×64.6], [236.24 Wh]),
    ([Series cells], [round(400/3.657)], [109]),
    ([Parallel strings], [round(51400/(109×3.657×64.6))], [2]),
    ([Pack energy], [109×2×3.657×64.6/1000], [51.5008 kWh]),
    ([Pack resistance], [0.00121747×109/2], [0.06635 Ω]),
  ))
  #src([Top-speed power uses v = 50 m/s; the chain efficiency is 0.98×0.95×0.98 = 0.91238. “round” is the nearest integer.])
  #v(0.4em)
  #callout([WHAT THIS SHOWS], [
    The motor has 1.5× margin; the battery is 0.88× short.
  ])
]

// ============================================================
// BACKUP · CALCULATION TRAIL 3/3
// ============================================================
#sltop([Backup — calculation trail (3/3)])[
  #sheettag[BACKUP · BMS, THERMAL, CHARGING]
  #set text(size: 9.5pt)
  #trail((
    ([Bleed current], [3.657/100], [36.6 mA]),
    ([Bleed charge], [0.02×64.6×2], [2.58 Ah]),
    ([Bleed time], [2.584/0.03657], [70.7 h]),
    ([DC pack current], [100000/400], [250 A]),
    ([DC heat], [250²×0.06635], [4.15 kW]),
    ([ΔT without cooling], [4.15×39×60/(218×0.897×1040)], [47.7 K]),
    ([Trip energy], [360×126.3/1000], [45.47 kWh]),
    ([Available energy], [(0.9 − 0.1)×48.83], [39.06 kWh]),
    ([Added per stop], [(0.8 − 0.1)×48.83], [34.18 kWh]),
    ([Stops], [ceil((45.47 − 39.06)/34.18)], [1]),
    ([Charge time], [34.18/52.586×60], [39.0 min]),
    ([Total trip], [360/80 + (39+15)/60], [5.4 h]),
    ([AC charge], [51.4/11], [4.67 h]),
  ))
  #src([DC heat uses the HPPC-fit pack resistance of 66.35 mΩ. The datasheet basis gives 4.67 kW and 53.7 K. “ceil” rounds up to the next integer.])
  #v(0.4em)
  #callout([WHAT THIS SHOWS], [
    One stop is sufficient; DC heat makes liquid cooling mandatory.
  ])
]

// ============================================================
// BACKUP · SYMBOL REGISTER
// ============================================================
#sltop([Backup — symbol register (1/2)])[
  #sheettag[BACKUP · SYMBOLS 1/2]
  #set text(size: 11pt)
  #show math.equation: set text(size: 11pt)
  #grid(
    columns: (1fr, 1fr),
    gutter: 0.8em,
    align: center,
    [
      #text(size: 8pt, weight: "bold", fill: teal)[VEHICLE AND CYCLE]
      #table(
        columns: (auto, 1fr, auto),
        align: center,
        stroke: none,
        inset: (x: 8pt, y: 3.5pt),
        table.hline(stroke: 0.6pt + ink),
        table.header([*Sym.*], [*Meaning*], [*Unit*]),
        table.hline(stroke: 0.3pt + rule),
        table.vline(x: 1, stroke: 0.3pt + rule),
        [$m$], [test mass], [kg],
        [$a$], [acceleration], [m/s²],
        [$C_d$], [drag coefficient], [–],
        [$A$], [frontal area], [m²],
        [$ρ$], [air density], [kg/m³],
        [$μ$], [rolling resistance], [–],
        [$g$], [gravity], [m/s²],
        [$θ$], [grade angle], [rad],
        [$v$], [speed], [m/s],
        [$F_"trac"$], [traction force], [N],
        [$P_"batt"$], [battery power], [W],
        [$P_"wheel"$], [wheel power], [W],
        [$η_T$], [transmission efficiency], [–],
        [$η_M$], [motor efficiency], [–],
        [$η_"PC"$], [converter efficiency], [–],
      )
    ],
    [
      #text(size: 8pt, weight: "bold", fill: teal)[VEHICLE AND PACK]
      #table(
        columns: (auto, 1fr, auto),
        align: center,
        stroke: none,
        inset: (x: 8pt, y: 3.5pt),
        table.hline(stroke: 0.6pt + ink),
        table.header([*Sym.*], [*Meaning*], [*Unit*]),
        table.hline(stroke: 0.3pt + rule),
        table.vline(x: 1, stroke: 0.3pt + rule),
        [$η$], [chain efficiency], [–],
        [$E_"use"$], [usable energy], [kWh],
        [$e_"MIDC"$], [cycle consumption], [Wh/km],
        [$R$], [predicted range], [km],
        [$G$], [gear ratio], [–],
        [$N_s$], [series cells], [–],
        [$N_p$], [parallel strings], [–],
        [$V_"pack"$], [pack voltage], [V],
        [$V_"cell"$], [cell voltage], [V],
        [$Q_"cell"$], [cell capacity], [Ah],
        [$E_"gross"$], [gross energy], [kWh],
        [$"SoC"$], [state of charge], [–],
        [$I_"cell"$], [cell current], [A],
        [$Delta t$], [time step], [s],
        [$R_0$], [ohmic resistance], [Ω],
      )
    ],
  )
  #src([Units are SI unless stated; dimensionless quantities are marked “–”. The two tables cover the vehicle, cycle, and pack symbols.])
  #v(0.4em)
  #callout([HOW TO READ], [
    Each symbol is defined once and keeps the same meaning in every equation. The next slide continues with the cell, thermal, and charging symbols.
  ], accent: navy)
]

#sltop([Backup — symbol register (2/2)])[
  #sheettag[BACKUP · SYMBOLS 2/2]
  #set text(size: 11pt)
  #show math.equation: set text(size: 11pt)
  #grid(
    columns: (1.1fr, 0.9fr),
    gutter: 1em,
    align: center,
    [
      #text(size: 9pt, weight: "bold", fill: teal)[CELL, THERMAL, CHARGING]
      #table(
        columns: (auto, 1fr, auto),
        align: center,
        stroke: none,
        inset: (x: 8pt, y: 3.5pt),
        table.hline(stroke: 0.6pt + ink),
        table.header([*Sym.*], [*Meaning*], [*Unit*]),
        table.hline(stroke: 0.3pt + rule),
        [$R_1$], [polarisation resistance], [Ω],
        [$C_1$], [RC capacitance], [F],
        [$τ$], [RC time constant], [s],
        [$U_"oc"$], [open-circuit voltage], [V],
        [$v_"RC"$], [polarisation voltage], [V],
        [$Q$], [heat], [J],
        [$c_p$], [specific heat], [J/(kg·K)],
        [$Delta T$], [temperature rise], [K],
        [$I_"bleed"$], [bleed current], [A],
        [$R_"bleed"$], [bleed resistor], [Ω],
        [$Q_"bleed"$], [bled charge], [Ah],
        [$Delta "SoC"$], [SoC imbalance], [–],
        [$P_"avg"$], [average DC power], [kW],
        [$t_"stop"$], [charge time], [min],
        [$E_"stop"$], [energy added], [kWh],
      )
    ],
    [
      #block(fill: paper, stroke: 0.5pt + rule, inset: 12pt, radius: 2pt)[
        #text(size: 9pt, weight: "bold", fill: teal)[CONSTANTS AND CONVENTIONS]
        #v(0.4em)
        #text(size: 10.5pt)[
          $m = 1600$ kg · $C_d = 0.34$ · $A = 2.56$ m² \
          $mu = 0.010$ · $rho = 1.2$ kg/m³ · $g = 9.81$ m/s² \
          $eta_T = 0.98$ · $eta_M = 0.95$ · $eta_"PC" = 0.98$ \
          $eta = 0.98 × 0.95 × 0.98 = 0.9124$ \
          $I > 0$ discharge · $I < 0$ charge · $P > 0$ discharge
        ]
      ]
    ],
  )
  #src([Sign convention: discharge-positive current and power. All symbols follow the workbook; units are SI unless stated.])
]
