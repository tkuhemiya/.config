// diagram.typ — helpers for architecture and engineering diagrams drawn with CeTZ.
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

#let ink = rgb("#0f172a")     // text, default strokes
#let muted = rgb("#64748b")   // notes, captions, neutral arrows
#let hair = rgb("#e2e8f0")    // dividers
#let paper = rgb("#ffffff")   // page background; labels sitting on bare page use bg: paper
#let code-bg = rgb("#f8fafc") // subtle code well inside code-card

// Palette. Give each zone of the system one hue and use it for that zone's
// region, cards, arrows and labels. Use crimson/emerald for outcomes.
#let indigo = rgb("#4f46e5")
#let teal = rgb("#0d9488")
#let amber = rgb("#d97706")
#let purple = rgb("#9333ea")
#let sky = rgb("#0284c7")
#let pink = rgb("#db2777")
#let lime = rgb("#65a30d")
#let slate = rgb("#475569")   // people and systems outside the platform
#let crimson = rgb("#dc2626") // failures, crashes, breakage, rejected
#let emerald = rgb("#059669") // safe, verified, picked, success

#let tint(c) = c.lighten(93%) // region fill
#let soft(c) = c.lighten(78%) // region stroke, lifelines

// Call once at the top of the document.
#let setup(title: none, width: 43cm, body) = {
  set document(title: title) if title != none
  set page(width: width, height: auto, margin: (x: 1.5cm, y: 1.3cm), fill: paper)
  set text(font: sans, size: 9pt, fill: ink)
  show raw: set text(font: mono, size: 7.2pt)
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
// Plain Typst content: usable in and out of a canvas. Define these outside
// `import draw: *` so `grid(...)` resolves to Typst's grid, not CeTZ's.

// Small status or role pill. Use `title-with-tag` next to titles so it stays centered.
#let pill(t, c: slate, filled: false, lift: -0.9pt) = box(
  fill: if filled { c } else { c.lighten(88%) },
  stroke: if filled { none } else { 0.5pt + c.lighten(62%) },
  inset: (x: 4.2pt, y: 1.8pt),
  radius: 6pt,
  baseline: lift,
  text(size: 5.6pt, weight: "bold", fill: if filled { white } else { c.darken(25%) }, tracking: 0.35pt, upper(t)),
)

#let opt-tag = pill("OPTIONAL", c: slate, lift: 0pt)

#let title-with-tag(title-el, tag, opt: false) = {
  let tag-el = if tag != none {
    pill(tag.at(0), c: tag.at(1), lift: 0pt)
  } else if opt {
    opt-tag
  } else {
    none
  }
  if tag-el == none {
    title-el
  } else {
    grid(columns: (auto, auto), column-gutter: 5pt, align: horizon, title-el, tag-el)
  }
}

#let card-body(c, title, icon, note, opt, tag, size) = {
  set par(leading: 0.44em, spacing: 0.35em)
  let head = title-with-tag(text(size: size, weight: "bold", fill: c.darken(35%), title), tag, opt: opt)
  let txt = if note == none { head } else {
    stack(spacing: 3.2pt, head, text(size: 6.8pt, fill: muted, note))
  }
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

// Syntax-highlighted code well for code, types, and state payloads.
#let code-well(code, lang: "ts", size: 6.1pt) = block(
  width: 100%,
  fill: code-bg,
  stroke: 0.5pt + hair,
  radius: 4pt,
  inset: (x: 5.5pt, y: 4.5pt),
  {
    set par(leading: 0.5em)
    show raw: set text(font: mono, size: size)
    raw(code, lang: lang, block: true)
  },
)

// Relation pill on an arrow: plain verb plus optional code/type name.
#let edge-chip(verb, code: none, c: indigo) = box(
  fill: c.lighten(93%),
  stroke: 0.6pt + c.lighten(52%),
  radius: 3.5pt,
  inset: (x: 4pt, y: 2pt),
  {
    text(size: 6.3pt, fill: c.darken(30%), verb)
    if code != none [#h(3pt)#text(font: mono, size: 6.1pt, weight: "semibold", fill: c.darken(38%), code)]
  },
)

#let lbl-body(body, c, bg) = box(fill: bg, inset: (x: 2.8pt, y: 1.4pt), radius: 2.5pt, text(size: 6.7pt, fill: c, body))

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
    text(size: 20pt, weight: "bold", t)
  } else {
    grid(
      columns: (auto, auto, auto),
      column-gutter: 12pt,
      align: horizon,
      image(logo, height: 24pt),
      line(angle: 90deg, length: 22pt, stroke: 1pt + hair),
      text(size: 20pt, weight: "bold", t),
    )
  }
  v(12pt)
}

// A white rounded box with a bold title, for grouping a canvas on a page.
#let panel(c, title, body, tag: none) = block(
  width: 100%,
  inset: (x: 12pt, top: 11pt, bottom: 12pt),
  radius: 8pt,
  fill: white,
  stroke: 0.8pt + soft(c),
  [
    #title-with-tag(text(size: 11.5pt, weight: "bold", title), tag)
    #v(6pt)
    #body
  ],
)

// Tinted callout strip usable outside a canvas (e.g. inside `compare`).
#let callout-box(c, tag-text, body-text, icon: none) = block(
  width: 100%,
  radius: 4.5pt,
  fill: tint(c),
  stroke: (left: 3pt + c, rest: 0.7pt + soft(c).darken(8%)),
  inset: (x: 9pt, y: 6.5pt),
  {
    set par(leading: 0.45em)
    let lead = if icon == none { [] } else [#ico(icon, c: c, h: 11pt) #h(4pt)]
    [#lead#text(size: 6.6pt, weight: "black", fill: c.darken(22%), tracking: 0.45pt, upper(tag-text))#h(5pt)#text(size: 7.6pt, fill: ink, body-text)]
  },
)

// Composable comparison container.
// Use `flow: false` for side-by-side options (Option A vs Option B) and
// `flow: true` to connect frames with arrows for step-by-step evolutions (v1 -> v2 -> v3).
// Each item is a dict:
//   (title: "...", c: colour, icon: none, dash: none, tag: ("picked", emerald),
//    body: <any canvas or diagram>, footer: ("Trade-offs", "...", colour))
#let compare(items, flow: false, gutter: 10pt) = {
  let render-item(it) = {
    let c = it.at("c", default: slate)
    let dash = it.at("dash", default: none)
    block(
      width: 100%,
      radius: 7pt,
      fill: tint(c),
      stroke: (paint: soft(c).darken(12%), thickness: 1pt, dash: dash),
      inset: (x: 10pt, y: 9pt),
      {
        let lead = if "icon" in it and it.icon != none [#ico(it.icon, c: c, h: 13pt) #h(4pt)] else []
        title-with-tag([#lead#text(size: 9.8pt, weight: "black", fill: c.darken(22%), tracking: 0.4pt, it.title)], it.at("tag", default: none))
        v(7pt)
        align(center, it.body)
        if "footer" in it and it.footer != none {
          let (ftag, fbody, fc) = it.footer
          v(7pt)
          callout-box(fc, ftag, fbody)
        }
      },
    )
  }

  if not flow {
    grid(columns: (1fr,) * items.len(), column-gutter: gutter, align: top, ..items.map(render-item))
  } else {
    let cols = ()
    let cells = ()
    for (i, it) in items.enumerate() {
      cols.push(1fr)
      cells.push(render-item(it))
      if i < items.len() - 1 {
        cols.push(auto)
        cells.push(align(center + horizon, canvas(length: 1cm, {
          import draw: *
          line((0, 0), (0.85, 0), stroke: (paint: ink, thickness: 1.35pt, cap: "round"), mark: (end: (symbol: "stealth", fill: ink, scale: 0.78)))
        })))
      }
    }
    grid(columns: cols, column-gutter: 5pt, align: horizon, ..cells)
  }
}

#let region-title-body(c, icon, t, tag) = {
  let lead = if icon == none { [] } else [#ico(icon, c: c, h: 13.5pt) #h(3pt)]
  title-with-tag([#lead#text(size: 9.8pt, weight: "black", fill: c, tracking: 0.6pt, upper(t))], tag)
}

#let code-card-header(c, title, icon, tag) = {
  let lead = if icon == none { [] } else [#ico(icon, c: c, h: 11pt) #h(3pt)]
  title-with-tag([#lead#text(size: 8.5pt, weight: "bold", fill: c.darken(35%), title)], tag)
}

#let step-lbl-body(on, when, calls, returns, c, bg) = box(
  fill: bg,
  inset: (x: 4pt, y: 2.5pt),
  radius: 3.5pt,
  {
    set par(leading: 0.48em)
    let key(k) = text(size: 5.8pt, weight: "bold", fill: muted, k)
    let lines = ()
    if on != none {
      lines.push([#key("on") #h(2pt)#text(size: 6.6pt, weight: "bold", fill: c.darken(15%), on)])
    }
    if when != none {
      lines.push([#key("if") #h(2pt)#text(font: mono, size: 6pt, fill: ink, when)])
    }
    if calls != none {
      let call-list = if type(calls) == array { calls } else { (calls,) }
      for fn in call-list {
        lines.push([#key("calls") #h(2pt)#text(font: mono, size: 6pt, fill: c.darken(25%), fn)])
      }
    }
    if returns != none {
      lines.push([#key("adds") #h(2pt)#text(font: mono, size: 6pt, fill: c.darken(32%), returns)])
    }
    lines.join(linebreak())
  },
)

// ───────────────────────── canvas helpers ────────────────────────
// a and b are opposite corners: a = top-left (x1, y1), b = bottom-right (x2, y2).

// Tinted zone: a plane, cluster, network, module layer, or hop column.
#let region(a, b, c, dash: none) = {
  import draw: *
  rect(a, b, radius: 0.35, fill: tint(c), stroke: (paint: soft(c).darken(8%), thickness: 1.1pt, dash: dash))
}

// Upper-case title at a region's top-left; p is about (x1 + 0.35, y1 - 0.22).
#let region-title(p, c, icon, t, tag: none) = {
  import draw: *
  content(p, anchor: "north-west", region-title-body(c, icon, t, tag))
}

// A component: rounded rect, icon at left, bold title, optional grey note.
// opt: true dashes the border and adds an OPTIONAL tag; tag: ("text", colour) adds a custom pill.
// Height: 0.9 for title only, 1.4 to 1.75 with a note.
#let card(a, b, c, title, icon: none, note: none, opt: false, tag: none, bg: white, size: 9pt, pad: 0.24, stroke-w: 0.9pt) = {
  import draw: *
  let (x1, y1) = a
  let (x2, y2) = b
  rect(a, b, radius: 0.16, fill: bg, stroke: (paint: c, thickness: stroke-w, dash: if opt { "dashed" } else { none }))
  content(
    (x1 + pad, (y1 + y2) / 2),
    anchor: "west",
    box(width: (calc.abs(x2 - x1) - pad - 0.18) * 1cm, card-body(c, title, icon, note, opt, tag, size)),
  )
}

// Module, type, or state card with a tinted header, syntax-highlighted code well,
// optional `final: true` double border (for final states), and optional `errors:` strip.
#let code-card(a, b, c, title, code, lang: "ts", tag: none, icon: none, final: false, errors: none, bg: white, header-h: 0.66, code-size: 6.1pt) = {
  import draw: *
  let (x1, y1) = a
  let (x2, y2) = b
  if final {
    rect((x1 - 0.1, y1 + 0.1), (x2 + 0.1, y2 - 0.1), radius: 0.22, fill: none, stroke: 0.95pt + c)
  }
  rect(a, b, radius: 0.16, fill: bg, stroke: 0.95pt + c)
  rect((x1 + 0.02, y1 - 0.02), (x2 - 0.02, y1 - header-h), radius: (north-west: 0.14, north-east: 0.14), fill: tint(c), stroke: none)
  line((x1, y1 - header-h), (x2, y1 - header-h), stroke: 0.65pt + soft(c).darken(12%))

  content(
    (x1 + 0.22, y1 - header-h / 2),
    anchor: "west",
    box(width: (calc.abs(x2 - x1) - 0.36) * 1cm, code-card-header(c, title, icon, tag)),
  )

  let err-h = if errors != none { 0.54 } else { 0.0 }
  let body-mid = (y1 - header-h + (y2 + err-h)) / 2
  content(
    ((x1 + x2) / 2, body-mid),
    box(width: (calc.abs(x2 - x1) - 0.32) * 1cm, code-well(code, lang: lang, size: code-size)),
  )

  if errors != none {
    rect((x1 + 0.02, y2 + err-h), (x2 - 0.02, y2 + 0.02), radius: (south-west: 0.14, south-east: 0.14), fill: tint(crimson), stroke: none)
    line((x1, y2 + err-h), (x2, y2 + err-h), stroke: 0.55pt + soft(crimson).darken(10%))
    content(
      (x1 + 0.22, y2 + err-h / 2),
      anchor: "west",
      box(width: (calc.abs(x2 - x1) - 0.36) * 1cm, [
        #text(size: 5.9pt, weight: "bold", fill: crimson.darken(15%), "RETURNS ERR:")#h(3.5pt)#text(font: mono, size: 6pt, fill: crimson.darken(30%), errors)
      ]),
    )
  }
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

// Arrow relation pill: verb + optional code/type, e.g. `edge-lbl(p, "returns", code: "RunAuth", c: teal)`.
#let edge-lbl(p, verb, code: none, c: indigo, at: "center") = {
  import draw: *
  content(p, anchor: at, edge-chip(verb, code: code, c: c))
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

// General boundary divider (parse, side effects, auth, tenant, process, network).
#let boundary-line(a, b, c, title: none) = {
  import draw: *
  let (x1, y1) = a
  let (x2, y2) = b
  if calc.abs(x1 - x2) < 0.001 {
    rect((x1 - 0.11, y1), (x1 + 0.11, y2), fill: c.lighten(91%), stroke: none)
    line(a, b, stroke: (paint: c, thickness: 1.35pt, dash: "dashed"))
    if title != none {
      content((x1, y1 + 0.28), pill(title, c: c, filled: true, lift: 0pt))
    }
  } else {
    rect((x1, y1 + 0.11), (x2, y1 - 0.11), fill: c.lighten(91%), stroke: none)
    line(a, b, stroke: (paint: c, thickness: 1.35pt, dash: "dashed"))
    if title != none {
      content(((x1 + x2) / 2, y1), pill(title, c: c, filled: true, lift: 0pt))
    }
  }
}

// State diagram markers.
#let state-start(p, c: ink) = {
  import draw: *
  circle(p, radius: 0.18, fill: c, stroke: none)
}

#let forbidden-x(p, c: crimson, r: 0.15) = {
  import draw: *
  let (x, y) = p
  circle(p, radius: r + 0.08, fill: white, stroke: 0.85pt + c)
  line((x - r * 0.72, y - r * 0.72), (x + r * 0.72, y + r * 0.72), stroke: (paint: c, thickness: 1.4pt, cap: "round"))
  line((x - r * 0.72, y + r * 0.72), (x + r * 0.72, y - r * 0.72), stroke: (paint: c, thickness: 1.4pt, cap: "round"))
}

// Plain-English state transition label: `on` (event), `when` (condition), `calls` (fn), `returns` (new fields added).
#let step-lbl(p, on: none, when: none, calls: none, returns: none, c: ink, at: "center", bg: paper) = {
  import draw: *
  content(p, anchor: at, step-lbl-body(on, when, calls, returns, c, bg))
}

// Canvas callout strip with left accent bar (for blast radius takeaways or summary notes).
#let callout(a, b, c, tag-text, body-text, icon: none) = {
  import draw: *
  let (x1, y1) = a
  let (x2, y2) = b
  rect(a, b, radius: 0.14, fill: tint(c), stroke: 0.75pt + soft(c).darken(8%))
  rect((x1, y1), (x1 + 0.14, y2), radius: (north-west: 0.14, south-west: 0.14), fill: c, stroke: none)
  let lead = if icon == none { [] } else [#ico(icon, c: c, h: 11pt) #h(3pt)]
  content(
    (x1 + 0.34, (y1 + y2) / 2),
    anchor: "west",
    box(width: (calc.abs(x2 - x1) - 0.5) * 1cm, {
      set par(leading: 0.44em)
      [#lead#text(size: 6.5pt, weight: "black", fill: c.darken(20%), tracking: 0.45pt, upper(tag-text))#h(5pt)#text(size: 7.4pt, fill: ink, body-text)]
    }),
  )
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
// actors: ((title, icon, colour), ...) or ((title, icon, colour, role-note), ...)
// msgs:   (from: i, to: j, label: [...], c: colour, resp: bool, both: bool,
//          err: bool, die: bool, tag: ("text", colour))
//      or (note: true, span: (a, b), label: [...], c: colour)
// groups: ((from: row-idx, to: row-idx, span: (a, b), label: "...", c: colour, dash: "dashed"), ...)
#let seq(actors, msgs, groups: (), w: 18.4, dy: 1.05) = canvas(length: 1cm, {
  import draw: *
  let n = actors.len()
  let xs = range(n).map(i => w * (i + 0.5) / n)
  let bw = calc.min(w / n - 0.35, 4.8)
  let top = -1.25

  let group-starts = groups.map(g => g.from)
  let ys = ()
  let cur-y = top - 0.78
  for (k, m) in msgs.enumerate() {
    if k in group-starts { cur-y -= 0.46 }
    ys.push(cur-y)
    cur-y -= if "note" in m { dy + 0.16 } else { dy }
  }
  let total = cur-y - 0.15

  for g in groups {
    let (a, b) = g.span
    let x1 = xs.at(a) - bw / 2 - 0.15
    let x2 = xs.at(b) + bw / 2 + 0.15
    let y1 = ys.at(g.from) + 0.64
    let y2 = ys.at(g.to) - 0.46
    rect((x1, y1), (x2, y2), radius: 0.18, fill: tint(g.c), stroke: (paint: soft(g.c).darken(15%), thickness: 0.9pt, dash: g.at("dash", default: "dashed")))
  }

  for (i, actor) in actors.enumerate() {
    let t = actor.at(0)
    let icon = actor.at(1)
    let c = actor.at(2)
    let sub = if actor.len() > 3 { actor.at(3) } else { none }
    let x = xs.at(i)
    line((x, top), (x, total), stroke: (paint: soft(c).darken(5%), thickness: 1pt, dash: "dashed"))
    rect((x - bw / 2, 0), (x + bw / 2, top), radius: 0.15, fill: tint(c), stroke: 0.9pt + c)
    let lead = if icon == none { [] } else [#ico(icon, c: c, h: 13pt) #h(2pt)]
    content((x, top / 2), box(width: (bw - 0.2) * 1cm, align(center)[
      #lead#text(size: 8.2pt, weight: "bold", fill: c.darken(30%), t)#if sub != none [\ #text(size: 6.1pt, fill: muted, sub)]
    ]))
  }

  for g in groups {
    let (a, b) = g.span
    let x1 = xs.at(a) - bw / 2 - 0.15
    let y1 = ys.at(g.from) + 0.64
    content((x1 + 0.22, y1), anchor: "west", pill(g.label, c: g.c, filled: true, lift: 0pt))
  }

  for (k, m) in msgs.enumerate() {
    let y = ys.at(k)
    if "note" in m {
      let (a, b) = m.span
      let x1 = xs.at(a) - bw / 2 - 0.05
      let x2 = xs.at(b) + bw / 2 + 0.05
      let mc = m.c
      rect((x1, y + 0.34), (x2, y - 0.34), radius: 0.12, fill: white, stroke: (paint: soft(mc).darken(22%), thickness: 0.8pt))
      content(((x1 + x2) / 2, y), box(width: (x2 - x1 - 0.25) * 1cm, align(center, text(size: 6.5pt, fill: mc.darken(35%))[#badge(k + 1, mc) #h(2pt) #m.label])))
    } else {
      let x1 = xs.at(m.from)
      let x2 = xs.at(m.to)
      let is-err = m.at("err", default: false)
      let is-die = m.at("die", default: false)
      let mc = if is-err or is-die { crimson } else { m.c }
      let dash = if is-die { none } else if is-err or m.at("resp", default: false) { "dashed" } else { none }
      let sw = if is-die { 1.6pt } else { 1.05pt }
      arrow((x1, y - 0.12), (x2, y - 0.12), c: mc, dash: dash, both: m.at("both", default: false), w: sw)
      if is-die {
        forbidden-x((x2, y - 0.12), c: crimson, r: 0.13)
      }
      let tag-piece = if "tag" in m {
        let (tt, tc) = m.tag
        [#h(4pt)#pill(tt, c: tc, filled: is-die, lift: -0.6pt)]
      } else { [] }
      let txt-c = if is-err or is-die { crimson.darken(25%) } else { ink }
      content(((x1 + x2) / 2, y - 0.02), anchor: "south", box(
        width: (calc.abs(x2 - x1) - 0.1) * 1cm,
        align(center, text(size: 6.6pt, fill: txt-c)[#badge(k + 1, mc) #h(2pt) #m.label#tag-piece]),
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
