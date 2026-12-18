#let data_path = sys.inputs.at("data_path", default: none)
#assert(data_path != none, message: "PLANETS_MISALIGNED: missing sys.inputs.data_path")

#let cfg = json(data_path)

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
#assert(cells.len() == 24, message: "PLANETS_MISALIGNED: expected 24 matrix cells (6x4)")

#let tier_map = (:)
#for t in tiers {
  tier_map.insert(t.id, t)
}

#let cell_map = (:)
#for c in cells {
  #assert(c.tier_id in tier_map, message: "PLANETS_MISALIGNED: unknown tier_id " + c.tier_id)
  let key = c.phase_id + "::" + c.perspective_id
  #assert(key not in cell_map, message: "PLANETS_MISALIGNED: duplicate cell " + key)
  cell_map.insert(key, c)
}

#set page(
  paper: "a3",
  flipped: true,
  margin: (top: 12mm, bottom: 12mm, left: 12mm, right: 12mm),
)

#set text(font: "Inter", size: 8.5pt, fill: rgb("#1A202C"))

// Header
#grid(
  columns: (1fr, auto),
  align: (left + bottom, right + bottom),
  [
    #text(size: 17pt, weight: "bold", fill: rgb("#102A43"))[#cfg.title] \
    #text(size: 9.5pt, fill: rgb("#4A5568"))[#cfg.subtitle]
  ],
  [
    #text(size: 8.5pt, weight: "semibold")[#cfg.author] \
    #text(size: 8pt, fill: rgb("#718096"))[Schema v#cfg.schema_version | #cfg.date | A3 Reference Sheet]
  ]
)

#v(4mm)

// Tier Legend Strip
#grid(
  columns: (1fr, 1fr, 1fr, 1fr),
  gutter: 3mm,
  ..tiers.map(t => block(
    width: 100%,
    inset: 2.5mm,
    radius: 2pt,
    fill: rgb(t.fill_hex),
    stroke: 0.8pt + rgb(t.border_hex),
    [
      #text(weight: "bold", size: 8pt, fill: rgb(t.text_hex))[#t.label] \
      #text(size: 7pt, fill: rgb(t.text_hex))[#t.posture]
    ]
  ))
)

#v(4mm)

// 6 Phases x 4 Perspectives Matrix
#table(
  columns: (13%, 21.75%, 21.75%, 21.75%, 21.75%),
  stroke: 0.6pt + rgb("#CBD5E0"),
  inset: 2.5mm,
  align: left + top,
  // Header Row
  table.header(
    table.cell(fill: rgb("#102A43"))[
      #text(fill: white, weight: "bold", size: 8pt)[Lifecycle Phase \ / Perspective]
    ],
    ..perspectives.map(p => table.cell(fill: rgb("#102A43"))[
      #text(fill: white, weight: "bold", size: 8pt)[#p.name] \
      #text(fill: rgb("#BEE3F8"), size: 7pt)[#p.focus]
    ])
  ),
  // Data Rows
  ..phases.map(ph => (
    table.cell(fill: rgb("#F7FAFC"))[
      #text(weight: "bold", size: 8pt, fill: rgb("#102A43"))[#ph.name] \
      #v(1mm)
      #text(size: 7pt, style: "italic", fill: rgb("#4A5568"))[#ph.stage]
    ],
    ..perspectives.map(pr => {
      let key = ph.id + "::" + pr.id
      #assert(key in cell_map, message: "PLANETS_MISALIGNED: missing cell " + key)
      let cell = cell_map.at(key)
      let tier = tier_map.at(cell.tier_id)
      table.cell(fill: rgb(tier.fill_hex))[
        #text(weight: "bold", size: 7pt, fill: rgb(tier.text_hex))[#tier.label] \
        #v(0.8mm)
        #text(size: 7.5pt, fill: rgb(tier.text_hex))[#cell.summary] \
        #v(0.8mm)
        #text(size: 6.8pt, weight: "semibold", fill: rgb(tier.text_hex))[Gate: #cell.contract]
      ]
    })
  )).flatten()
)
