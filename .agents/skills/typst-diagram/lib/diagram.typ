// diagram.typ — helpers for architecture diagrams drawn with CeTZ.
// Copy this file next to the diagram so icons/ resolves beside it:
//   my-diagram/
//     architecture.typ   #import "diagram.typ": *
//     diagram.typ
//     icons/*.svg        fetched with scripts/icons.sh
//
// Coordinates are in cm. Canvases grow downward through negative y.
// Every helper that draws inside a canvas must be called inside
// `canvas(length: 1cm, { import draw: *; ... })`.

#import "@preview/cetz:0.3.4": canvas, draw

// ───────────────────────────── theme ─────────────────────────────
#let sans = ("Inter", "Helvetica Neue", "DejaVu Sans") // Inter if installed
#let mono = ("JetBrains Mono", "Menlo", "DejaVu Sans Mono")

#let ink = rgb("#0f172a")   // text, default strokes
#let muted = rgb("#64748b") // notes, captions, neutral arrows
#let hair = rgb("#e2e8f0")  // dividers
#let paper = rgb("#ffffff") // page background; labels sitting on bare page use bg: paper

// A starter palette. Give each zone of the system one hue and use it for
// that zone's region, cards, arrows and labels.
#let indigo = rgb("#4f46e5")
#let teal = rgb("#0d9488")
#let amber = rgb("#d97706")
#let purple = rgb("#9333ea")
#let sky = rgb("#0284c7")
#let pink = rgb("#db2777")
#let lime = rgb("#65a30d")
#let slate = rgb("#475569") // people and systems outside the platform

#let tint(c) = c.lighten(93%) // region fill
#let soft(c) = c.lighten(78%) // region stroke, lifelines

// Call once at the top of the document.
#let setup(title: none, width: 43cm, body) = {
  set document(title: title) if title != none
  set page(width: width, height: auto, margin: (x: 1.5cm, y: 1.3cm), fill: paper)
  set text(font: sans, size: 9pt, fill: ink)
  body
}

// ───────────────────────────── icons ─────────────────────────────
// lu-*  Lucide line icons, recoloured to `c`
// si-*  Simple Icons, filled with the colour in `brand` (or ink)
// other files are full-colour logos, used as they are
#let brand = (
  "si-docker": "#2496ED",
  "si-git": "#F05032",
  "si-github": "#181717",
  "si-opensearch": "#005EB8",
  "si-postgresql": "#4169E1",
  "si-redis": "#FF4438",
)
#let ico(name, c: ink, h: 12pt) = {
  let path = "icons/" + name + ".svg"
  let img = if name.starts-with("lu-") {
    image(bytes(read(path).replace("currentColor", c.to-hex())), format: "svg", height: h)
  } else if name.starts-with("si-") {
    let fill = brand.at(name, default: ink.to-hex())
    image(bytes(read(path).replace("<svg ", "<svg fill=\"" + fill + "\" ")), format: "svg", height: h)
  } else {
    image(path, height: h)
  }
  box(img, baseline: 22%)
}

// ───────────────────────── content atoms ─────────────────────────
// These are plain Typst content: usable in and out of a canvas.

#let opt-tag = box(
  fill: rgb("#f1f5f9"),
  inset: (x: 3.5pt, y: 1.8pt),
  radius: 6pt,
  baseline: 15%,
  text(size: 5.4pt, weight: "bold", fill: muted, tracking: 0.5pt, "OPTIONAL"),
)

#let card-body(c, title, icon, note, opt, size) = {
  set par(leading: 0.42em, spacing: 0.5em)
  let txt = [#text(size: size, weight: "bold", fill: c.darken(35%), title)#if opt [#h(4pt)#opt-tag]#if note != none [\ #text(size: 6.7pt, fill: muted, note)]]
  if icon == none { txt } else {
    grid(columns: (auto, 1fr), column-gutter: 6pt, align: horizon, ico(icon, c: c, h: 15pt), txt)
  }
}

// Port number badge, e.g. ":8443".
#let pin-body(t) = box(
  fill: ink,
  radius: 2.5pt,
  inset: (x: 2.8pt, y: 1.6pt),
  text(font: mono, size: 6pt, weight: "bold", fill: white, t),
)

#let lbl-body(body, c, bg) = box(fill: bg, inset: (x: 2.5pt, y: 1.2pt), radius: 2.5pt, text(size: 6.6pt, fill: c, body))

// Icon with a small caption under it, for rows of resources.
#let ic-cap(name, cap, c: ink, h: 16pt) = box(align(center)[
  #ico(name, c: c, h: h) \
  #v(-3pt)
  #text(size: 6pt, fill: muted, cap)
])

// Numbered circle, used for step order.
#let badge(n, c) = box(
  width: 11pt, height: 11pt, radius: 5.5pt, fill: c, baseline: 25%,
  align(center + horizon, text(size: 6.4pt, weight: "bold", fill: white, str(n))),
)

#let page-title(t, logo: none) = {
  if logo == none {
    text(size: 21pt, weight: "bold", t)
  } else {
    grid(
      columns: (auto, auto, auto),
      column-gutter: 12pt,
      align: horizon,
      image(logo, height: 24pt),
      line(angle: 90deg, length: 22pt, stroke: 1pt + hair),
      text(size: 21pt, weight: "bold", t),
    )
  }
  v(12pt)
}

// A white rounded box with a bold title, for grouping a canvas on a page.
#let panel(c, title, body) = block(
  width: 100%,
  inset: (x: 12pt, top: 11pt, bottom: 12pt),
  radius: 8pt,
  fill: white,
  stroke: 0.8pt + soft(c),
  [#text(size: 12.5pt, weight: "bold", title) #v(4pt) #body],
)

// ───────────────────────── canvas helpers ────────────────────────
// a and b are opposite corners: a = top-left (x1, y1), b = bottom-right (x2, y2).

// Tinted zone: a plane, cluster, network or team boundary.
#let region(a, b, c, dash: none) = {
  import draw: *
  rect(a, b, radius: 0.35, fill: tint(c), stroke: (paint: soft(c).darken(8%), thickness: 1.1pt, dash: dash))
}

// Upper-case title at a region's top-left; p is about (x1 + 0.4, y1 - 0.18).
#let region-title(p, c, icon, t) = {
  import draw: *
  let lead = if icon == none { [] } else [#ico(icon, c: c, h: 15pt) #h(3pt)]
  content(p, anchor: "north-west", [#lead#text(size: 11.5pt, weight: "black", fill: c, tracking: 0.8pt, upper(t))])
}

// A component: rounded rect, icon at left, bold title, optional grey note.
// opt: true dashes the border and adds an OPTIONAL tag.
// Height: 0.9 for title only, 1.4 to 1.75 with a note.
#let card(a, b, c, title, icon: none, note: none, opt: false, bg: white, size: 9pt, pad: 0.24) = {
  import draw: *
  let (x1, y1) = a
  let (x2, y2) = b
  rect(a, b, radius: 0.16, fill: bg, stroke: (paint: c, thickness: 0.9pt, dash: if opt { "dashed" } else { none }))
  content(
    (x1 + pad, (y1 + y2) / 2),
    anchor: "west",
    box(width: (calc.abs(x2 - x1) - pad - 0.18) * 1cm, card-body(c, title, icon, note, opt, size)),
  )
}

// Offset sheets behind a card, so it reads as "many of these". Draw before the card.
#let stack-shadow(a, b, c, n: 2, d: 0.14) = {
  import draw: *
  let (x1, y1) = a
  let (x2, y2) = b
  for i in range(n, 0, step: -1) {
    rect((x1 + i * d, y1 + i * d), (x2 + i * d, y2 + i * d), radius: 0.16, fill: white, stroke: 0.7pt + soft(c).darken(5%))
  }
}

#let port(p, t) = {
  import draw: *
  content(p, pin-body(t))
}

// Polyline through pts with a stealth head. Use only right angles.
#let arrow(..pts, c: ink, dash: none, both: false, head: true, w: 1.05pt) = {
  import draw: *
  let m = (symbol: "stealth", fill: c, scale: 0.75)
  line(
    ..pts,
    stroke: (paint: c, thickness: w, dash: dash, cap: "round", join: "round"),
    mark: (end: if head { m } else { none }, start: if both { m } else { none }),
  )
}

// An arrow whose last point is the card edge it enters: the arrow stops at
// the edge of a port badge t drawn centred on that point.
#let to-port(..args, t: "", c: ink, dash: none, w: 1.05pt) = {
  let pts = args.pos()
  let (lx, ly) = pts.last()
  let (px, py) = pts.at(-2)
  let hw = (t.len() * 0.127 + 0.2) / 2 + 0.02
  let hh = 0.18
  let end = if calc.abs(px - lx) < 0.001 {
    (lx, ly + (if py > ly { hh } else { -hh }))
  } else {
    (lx + (if px > lx { hw } else { -hw }), ly)
  }
  arrow(..pts.slice(0, -1), end, c: c, dash: dash, w: w)
  port((lx, ly), t)
}

// Where one line joins another: a dot, not an arrowhead.
#let junction(p, c) = {
  import draw: *
  circle(p, radius: 0.085, fill: c, stroke: none)
}

// A line that hops over what it crosses: a thick bg-coloured underlay, then
// the line. Draw it last. bg must match what is underneath.
#let bridged(..pts, c: ink, dash: none, w: 1.05pt, bg: paper, head: true) = {
  import draw: *
  line(..pts, stroke: (paint: bg, thickness: 5pt, join: "round"))
  arrow(..pts, c: c, dash: dash, w: w, head: head)
}

// Small label on a line. bg must match what is underneath: tint(c) inside a
// region, paper on bare page, white inside a card. at: "west" puts the
// label to the right of p; nudge p 0.12–0.15 off the line.
#let lbl(p, body, c: muted, at: "center", bg: white, angle: 0deg) = {
  import draw: *
  content(p, anchor: at, angle: angle, lbl-body(body, c, bg))
}

// Debug overlay: a labelled 1 cm grid over the box a..b. Draw it last while
// laying out, render, read coordinates off the PNG, then delete the call.
#let debug-grid(a, b) = {
  import draw: *
  let (x1, y1) = a
  let (x2, y2) = b
  for x in range(int(calc.floor(x1)), int(calc.ceil(x2)) + 1) {
    line((x, y1), (x, y2), stroke: 0.3pt + red.transparentize(60%))
    content((x, y1), anchor: "south", text(size: 5pt, fill: red, str(x)))
  }
  for y in range(int(calc.floor(y2)), int(calc.ceil(y1)) + 1) {
    line((x1, y), (x2, y), stroke: 0.3pt + red.transparentize(60%))
    content((x1, y), anchor: "east", text(size: 5pt, fill: red, str(y) + " "))
  }
}

// ──────────────────────── sequence diagram ───────────────────────
// actors: ((title, icon, colour), ...)
// msgs:   (from: i, to: j, label: [...], c: colour, resp: bool, both: bool)
//      or (note: true, span: (a, b), label: [...], c: colour)
// resp: true draws a dashed return. Each row is numbered.
#let seq(actors, msgs, w: 18.4, dy: 0.98) = canvas(length: 1cm, {
  import draw: *
  let n = actors.len()
  let xs = range(n).map(i => w * (i + 0.5) / n)
  let bw = calc.min(w / n - 0.35, 4.2)
  let top = -1.25
  let total = top - 0.55 - msgs.len() * dy
  for (i, (t, icon, c)) in actors.enumerate() {
    let x = xs.at(i)
    line((x, top), (x, total), stroke: (paint: soft(c).darken(5%), thickness: 1pt, dash: "dashed"))
    rect((x - bw / 2, 0), (x + bw / 2, top), radius: 0.15, fill: tint(c), stroke: 0.9pt + c)
    let lead = if icon == none { [] } else [#ico(icon, c: c, h: 13pt) #h(2pt)]
    content((x, top / 2), box(width: (bw - 0.2) * 1cm, align(center)[
      #lead#text(size: 8.2pt, weight: "bold", fill: c.darken(30%), t)
    ]))
  }
  for (k, m) in msgs.enumerate() {
    let y = top - 0.75 - k * dy
    if "note" in m {
      let (a, b) = m.span
      let x1 = xs.at(a) - bw / 2 + 0.1
      let x2 = xs.at(b) + bw / 2 - 0.1
      rect((x1, y + 0.36), (x2, y - 0.36), radius: 0.12, fill: tint(m.c), stroke: (paint: soft(m.c), thickness: 0.6pt))
      content(((x1 + x2) / 2, y), box(width: (x2 - x1 - 0.3) * 1cm, align(center, text(size: 6.6pt, fill: m.c.darken(35%))[#badge(k + 1, m.c) #h(2pt) #m.label])))
    } else {
      let x1 = xs.at(m.from)
      let x2 = xs.at(m.to)
      arrow((x1, y - 0.12), (x2, y - 0.12), c: m.c, dash: if m.at("resp", default: false) { "dashed" } else { none }, both: m.at("both", default: false))
      content(((x1 + x2) / 2, y - 0.04), anchor: "south", box(
        width: (calc.abs(x2 - x1) - 0.1) * 1cm,
        align(center, text(size: 6.6pt, fill: ink)[#badge(k + 1, m.c) #h(2pt) #m.label]),
      ))
    }
  }
})

// Upper-case caption with ticks spanning x1..x2 at height y, e.g. "who does
// this part" above a row of chevrons. bg must match what is underneath.
#let bracket(x1, x2, y, t, c, bg: paper) = {
  import draw: *
  line((x1, y - 0.16), (x1, y), (x2, y), (x2, y - 0.16), stroke: 0.8pt + c)
  content(((x1 + x2) / 2, y), lbl-body(text(weight: "bold", tracking: 0.6pt, upper(t)), c, bg))
}

// ───────────────────────── pipeline chevrons ─────────────────────
// Filled chevrons from x0 to x1 at height y, one per stage (colour, icon, title).
#let chevrons(x0, x1, y, stages, height: 0.9, gap: 0.12, tip: 0.45) = {
  import draw: *
  let n = stages.len()
  let cw = (x1 - x0 - (n - 1) * gap) / n
  for (i, (c, icon, t)) in stages.enumerate() {
    let a = x0 + i * (cw + gap)
    let b = a + cw
    let (y1, y2) = (y, y - height)
    let ym = y - height / 2
    let first = i == 0
    let last = i == n - 1
    let pts = ((a, y1),)
    pts += if last { ((b, y1), (b, y2)) } else { ((b - tip, y1), (b, ym), (b - tip, y2)) }
    pts += ((a, y2),)
    if not first { pts += ((a + tip, ym),) }
    line(..pts, close: true, fill: c, stroke: none)
    let lead = if icon == none { [] } else [#ico(icon, c: white, h: 12pt) #h(2pt)]
    content(((a + b) / 2 + (if first { -0.1 } else { 0.15 }), ym), [
      #lead#text(size: 9pt, weight: "bold", fill: white)[#(i + 1) #h(2pt) #t]
    ])
  }
}
