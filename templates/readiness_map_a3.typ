#let data_path = sys.inputs.at("data_path", default: none)
#assert(data_path != none, message: "PLANETS_MISALIGNED: missing sys.inputs.data_path")

#let resolved_data_path = if data_path.starts-with("/") {
  data_path
} else {
  "/" + data_path
}
#let cfg = json(resolved_data_path)

// 1. Paper form alignment check (A3 landscape only)
#assert(cfg.at("paper_format", default: "") == "A3", message: "PLANETS_MISALIGNED: paper_format must be strictly A3")
#assert(cfg.at("orientation", default: "") == "landscape", message: "PLANETS_MISALIGNED: orientation must be landscape")

// 2. Structural alignment checks
#let tiers = cfg.at("tiers", default: ())
#let phases = cfg.at("axes", default: (:)).at("lifecycle_phases", default: ())
#let perspectives = cfg.at("axes", default: (:)).at("value_perspectives", default: ())
#let cells = cfg.at("cells", default: ())

#assert(tiers.len() == 4, message: "PLANETS_MISALIGNED: expected exactly 4 readiness tiers")
#assert(phases.len() == 6, message: "PLANETS_MISALIGNED: expected exactly 6 lifecycle phases")
#assert(perspectives.len() == 4, message: "PLANETS_MISALIGNED: expected exactly 4 value perspectives")
#assert(cells.len() == 24, message: "PLANETS_MISALIGNED: expected 24 matrix cells (4x6)")

#let s = 1.8
#let pt_s(v) = (v * s) * 1pt

#let tier_map = (:)
#let tier_code_map = (
  "TIER_0_SAFE": "T0",
  "TIER_1_BOUNDED": "T1",
  "TIER_2_FRICTION": "T2",
  "TIER_3_NO_GO": "T3",
)
#for t in tiers {
  tier_map.insert(t.id, t)
}

#let cell_map = (:)
#for c in cells {
  assert(c.tier_id in tier_map, message: "PLANETS_MISALIGNED: unknown tier_id " + c.tier_id)
  let key = c.perspective_id + "::" + c.phase_id
  assert(key not in cell_map, message: "PLANETS_MISALIGNED: duplicate cell " + key)
  cell_map.insert(key, c)
}

#set page(
  paper: "a3",
  flipped: true,
  margin: (top: 10mm, bottom: 10mm, left: 10mm, right: 10mm),
)

#set text(font: "Inter", size: pt_s(7.8), fill: rgb("#1A202C"))

#let chevron_header(title, stage, is_first: false, is_last: false, fill_hex: "#1B222C", accent_hex: "#60A5FA") = {
  let depth = 4.5mm
  layout(size => {
    let w = size.width
    let h = 18mm
    let pts = if is_first {
      ((0pt, 0pt), (w - depth, 0pt), (w, h / 2), (w - depth, h), (0pt, h))
    } else if is_last {
      ((0pt, 0pt), (w, 0pt), (w, h), (0pt, h), (depth, h / 2))
    } else {
      ((0pt, 0pt), (w - depth, 0pt), (w, h / 2), (w - depth, h), (0pt, h), (depth, h / 2))
    }
    box(width: w, height: h)[
      #polygon(fill: rgb(fill_hex), stroke: 0.7pt + white, ..pts)
      #place(center + horizon, dx: if is_first { -depth / 4 } else if is_last { depth / 4 } else { 0pt })[
        #box(width: w - depth * 1.35)[
          #align(center)[
            #text(size: pt_s(5.4), weight: "bold", fill: rgb(accent_hex), tracking: 0.4pt)[#upper(stage)] \
            #text(size: pt_s(6.6), weight: "bold", fill: white)[#title]
          ]
        ]
      ]
    ]
  })
}

// Header with One Blue AI accent bar
#grid(
  columns: (1fr, auto),
  align: (left + bottom, right + bottom),
  block(
    stroke: (left: 3.5pt + rgb("#1D6FD8")),
    inset: (left: 4mm, y: 1mm),
  )[
    #text(size: pt_s(16), weight: "bold", fill: rgb("#102A43"))[#cfg.title] \
    #text(size: pt_s(9), fill: rgb("#4A5568"))[#cfg.subtitle]
  ],
  [
    #text(size: pt_s(8), weight: "semibold", fill: rgb("#102A43"))[#cfg.author] \
    #text(size: pt_s(7.5), fill: rgb("#718096"))[v#cfg.schema_version | #cfg.date | A3]
  ]
)

#v(2.5mm)

// Compact Legend (equal-height boxes)
#table(
  columns: (1fr, 1fr, 1fr, 1fr),
  rows: auto,
  column-gutter: 2.5mm,
  stroke: none,
  inset: 0pt,
  ..tiers.map(t => {
    let code = tier_code_map.at(t.id, default: t.id)
    table.cell(
      fill: rgb(t.fill_hex),
      stroke: (top: 0.7pt + rgb(t.border_hex), bottom: 0.7pt + rgb(t.border_hex), left: 2.4pt + rgb(t.border_hex), right: 0.7pt + rgb(t.border_hex)),
      inset: 2mm,
      align: left + top,
      [
        #text(weight: "bold", size: pt_s(7.5), fill: rgb(t.text_hex))[#code · #t.label] \
        #text(size: pt_s(6.8), fill: rgb(t.text_hex))[#t.posture]
      ]
    )
  })
)

#v(3mm)

// Transposed Matrix: expands vertically to fill the A3 sheet
#let phase_col = (100% - 13%) / 6
#block(
  height: 1fr,
  width: 100%,
  table(
    columns: (13%, phase_col, phase_col, phase_col, phase_col, phase_col, phase_col),
    rows: (auto, 1fr, 1fr, 1fr, 1fr),
    stroke: 0.6pt + rgb("#CBD5E1"),
    inset: 2.2mm,
    align: left + top,
    table.header(
      table.cell(
        fill: rgb("#0F172A"),
        stroke: none,
        inset: 2.5mm,
        align: left + horizon,
      )[
        #text(size: pt_s(5.8), weight: "bold", fill: rgb("#94A3B8"), tracking: 0.5pt)[TRUTH PLANE] \
        #text(size: pt_s(6.8), weight: "bold", fill: white)[× Lifecycle]
      ],
      ..phases.enumerate().map(((i, ph)) => {
        table.cell(inset: 0pt, stroke: none)[
          #chevron_header(
            ph.name,
            ph.stage,
            is_first: i == 0,
            is_last: i == phases.len() - 1,
            fill_hex: if i < 2 { "#1B2F4A" } else if i < 4 { "#1E293B" } else { "#0F172A" },
            accent_hex: "#60A5FA",
          )
        ]
      }),
    ),
    ..perspectives.map(pr => (
      table.cell(
        fill: rgb("#F8FAFC"),
        stroke: (top: 0.6pt + rgb("#CBD5E1"), bottom: 0.6pt + rgb("#CBD5E1"), left: 2.2pt + rgb("#102A43"), right: 0.6pt + rgb("#CBD5E1")),
        inset: 2.4mm,
        align: left + horizon,
      )[
        #text(weight: "bold", size: pt_s(7.4), fill: rgb("#102A43"))[#pr.name] \
        #v(0.8mm)
        #text(size: pt_s(6.2), style: "italic", fill: rgb("#4A5568"))[#pr.focus]
      ],
      ..phases.map(ph => {
        let key = pr.id + "::" + ph.id
        assert(key in cell_map, message: "PLANETS_MISALIGNED: missing cell " + key)
        let cell = cell_map.at(key)
        let tier = tier_map.at(cell.tier_id)
        let code = tier_code_map.at(cell.tier_id, default: cell.tier_id)
        table.cell(
          fill: rgb(tier.fill_hex),
          stroke: (top: 0.6pt + rgb("#CBD5E1"), bottom: 0.6pt + rgb("#CBD5E1"), left: 2.4pt + rgb(tier.border_hex), right: 0.6pt + rgb("#CBD5E1")),
          inset: 2.2mm,
          align: left + top,
        )[
          #grid(
            columns: (auto, 1fr),
            align: (left + horizon, right + horizon),
            box(
              inset: (x: 3pt, y: 1.2pt),
              radius: 1.5pt,
              fill: rgb(tier.border_hex),
              text(size: pt_s(5.6), weight: "bold", fill: white)[#code]
            ),
            text(size: pt_s(5.2), weight: "bold", fill: rgb(tier.text_hex), tracking: 0.3pt)[#upper(tier.label.split(" ").first())],
          )
          #v(1.2mm)
          #text(size: pt_s(6.6), fill: rgb(tier.text_hex))[#cell.summary]
          #v(1fr)
          #line(length: 100%, stroke: 0.45pt + rgb(tier.border_hex).transparentize(50%))
          #v(0.8mm)
          #text(size: pt_s(5.9), weight: "bold", fill: rgb(tier.text_hex))[Gate: ]
          #text(size: pt_s(5.9), style: "italic", fill: rgb(tier.text_hex))[#cell.contract]
        ]
      })
    )).flatten()
  )
)
