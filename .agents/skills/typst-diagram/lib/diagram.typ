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
// Primary sans: Allo Variable (opsz 9..32, wght 100..900, ROND 0..100).
// Primary mono: Paper Mono Variable (wght 100..800, ss01..ss04, zero).
#let sans = ("Allo", "Helvetica Neue")
#let mono = ("Paper Mono", "Menlo")

// Shared OpenType feature sets
#let sans-feats = (ss02: 1, ss05: 1, tnum: 1, clig: 1, calt: 1, liga: 1, frac: 1)
#let caps-feats = (case: 1, tnum: 1, ss02: 1, ss05: 1, calt: 1)
#let mono-feats = (ss01: 1, ss02: 1, ss03: 1, ss04: 1, zero: 1, calt: 1)
#let mono-caps-feats = (ss01: 1, ss02: 1, ss03: 1, ss04: 1, zero: 1, case: 1, calt: 1)

#let ink = rgb("#0f172a")     // text, default strokes
#let muted = rgb("#64748b")   // notes, captions, neutral arrows
#let hair = rgb("#e2e8f0")    // dividers
#let paper = rgb("#fcfbf8")   // warm whisper-white paper base; labels on bare page use bg: paper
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

// Subtle, non-uniform paper and fine-grain background rendered as one inline SVG.
#let _rnd(seed) = calc.fract(calc.abs(calc.sin(seed * 12.9898 + 78.233) * 43758.5453))
#let _paper-svg = {
  let parts = (
    "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 1200 800' preserveAspectRatio='xMidYMid slice'>",
    "<defs>",
    "<radialGradient id='c1'><stop offset='0%' stop-color='#e6dfd1' stop-opacity='0.26'/><stop offset='100%' stop-color='#e6dfd1' stop-opacity='0'/></radialGradient>",
    "<radialGradient id='c2'><stop offset='0%' stop-color='#e2e5ea' stop-opacity='0.20'/><stop offset='100%' stop-color='#e2e5ea' stop-opacity='0'/></radialGradient>",
    "<radialGradient id='c3'><stop offset='0%' stop-color='#ece5d6' stop-opacity='0.24'/><stop offset='100%' stop-color='#ece5d6' stop-opacity='0'/></radialGradient>",
    "</defs>",
    // Non-uniform organic paper mottling clouds
    "<ellipse cx='210' cy='180' rx='390' ry='280' fill='url(#c1)'/>",
    "<ellipse cx='960' cy='260' rx='420' ry='310' fill='url(#c2)'/>",
    "<ellipse cx='540' cy='690' rx='460' ry='290' fill='url(#c3)'/>",
    "<ellipse cx='1060' cy='680' rx='320' ry='240' fill='url(#c1)'/>",
    "<ellipse cx='140' cy='620' rx='300' ry='230' fill='url(#c2)'/>",
  )
  // Semi-random fine grain with gentle non-uniform density variation
  for i in range(2000) {
    let x = calc.round(_rnd(i * 1.13 + 3.7) * 1200, digits: 1)
    let y = calc.round(_rnd(i * 2.41 + 9.1) * 800, digits: 1)
    // Modulate opacity by a smooth low-frequency wave so texture isn't uniform
    let wave = 0.55 + 0.45 * calc.sin(x * 0.006 + y * 0.004) * calc.cos(x * 0.003 - y * 0.007)
    let r = calc.round(0.35 + _rnd(i * 3.17 + 1.3) * 0.72, digits: 2)
    let op = calc.round((0.025 + _rnd(i * 4.71 + 5.9) * 0.055) * wave, digits: 3)
    let col = if calc.rem(i, 3) == 0 { "#525866" } else { "#6e6456" }
    parts.push("<circle cx='" + str(x) + "' cy='" + str(y) + "' r='" + str(r) + "' fill='" + col + "' fill-opacity='" + str(op) + "'/>")
  }
  // Faint organic paper micro-fibers
  for i in range(130) {
    let x = calc.round(_rnd(i * 7.13 + 41.2) * 1200, digits: 1)
    let y = calc.round(_rnd(i * 5.89 + 17.4) * 800, digits: 1)
    let ang = _rnd(i * 9.31 + 2.1) * 6.283
    let len = 6.0 + _rnd(i * 3.77 + 8.8) * 12.0
    let x2 = calc.round(x + calc.cos(ang) * len, digits: 1)
    let y2 = calc.round(y + calc.sin(ang) * len, digits: 1)
    let op = calc.round(0.022 + _rnd(i * 6.11 + 3.3) * 0.036, digits: 3)
    parts.push("<line x1='" + str(x) + "' y1='" + str(y) + "' x2='" + str(x2) + "' y2='" + str(y2) + "' stroke='#73695b' stroke-width='0.55' stroke-linecap='round' stroke-opacity='" + str(op) + "'/>")
  }
  parts.push("</svg>")
  bytes(parts.join(""))
}

// Custom inline TextMate theme: bolds code symbols (functions, types, operators, constants).
#let _code-theme = bytes("<?xml version=\"1.0\" encoding=\"UTF-8\"?>
<!DOCTYPE plist PUBLIC \"-//Apple//DTD PLIST 1.0//EN\" \"http://www.apple.com/DTDs/PropertyList-1.0.dtd\">
<plist version=\"1.0\"><dict>
  <key>name</key><string>TypstDiagram</string>
  <key>settings</key><array>
    <dict><key>settings</key><dict>
      <key>background</key><string>#f8fafc</string>
      <key>foreground</key><string>#1e293b</string>
    </dict></dict>
    <dict><key>scope</key><string>comment</string><key>settings</key><dict>
      <key>foreground</key><string>#64748b</string>
    </dict></dict>
    <dict><key>scope</key><string>string</string><key>settings</key><dict>
      <key>foreground</key><string>#047857</string>
    </dict></dict>
    <dict><key>scope</key><string>constant.numeric, constant.language</string><key>settings</key><dict>
      <key>foreground</key><string>#b45309</string>
      <key>fontStyle</key><string>bold</string>
    </dict></dict>
    <dict><key>scope</key><string>keyword.control, keyword.declaration, storage.type, storage.modifier</string><key>settings</key><dict>
      <key>foreground</key><string>#7c3aed</string>
    </dict></dict>
    <dict><key>scope</key><string>keyword.operator, storage.type.function.arrow, punctuation.definition.typeparameters</string><key>settings</key><dict>
      <key>foreground</key><string>#be123c</string>
      <key>fontStyle</key><string>bold</string>
    </dict></dict>
    <dict><key>scope</key><string>punctuation.section, punctuation.separator, punctuation.accessor</string><key>settings</key><dict>
      <key>foreground</key><string>#475569</string>
      <key>fontStyle</key><string>bold</string>
    </dict></dict>
    <dict><key>scope</key><string>entity.name.function, variable.function, support.function, meta.function-call entity.name</string><key>settings</key><dict>
      <key>foreground</key><string>#1d4ed8</string>
      <key>fontStyle</key><string>bold</string>
    </dict></dict>
    <dict><key>scope</key><string>entity.name.type, entity.name.class, entity.name.interface, support.type, support.class</string><key>settings</key><dict>
      <key>foreground</key><string>#0f766e</string>
      <key>fontStyle</key><string>bold</string>
    </dict></dict>
  </array>
</dict></plist>")

// Call once at the top of the document.
#let setup(title: none, width: 43cm, texture: true, body) = {
  set document(title: title) if title != none
  set page(
    width: width,
    height: auto,
    margin: (x: 1.5cm, y: 1.3cm),
    fill: paper,
    background: if texture {
      place(top + left, image(_paper-svg, format: "svg", width: 100%, height: 100%, fit: "cover"))
    } else { none },
  )
  set text(
    font: sans,
    size: 9pt,
    weight: 430,
    fill: ink,
    ligatures: true,
    features: sans-feats,
    variations: (opsz: 14, ROND: 50),
  )
  set raw(theme: _code-theme)
  show raw: set text(
    font: mono,
    size: 7.2pt,
    weight: 440,
    ligatures: true,
    features: mono-feats,
  )
  show raw.line: it => {
    show "→": set text(weight: 760)
    show regex("(->|=>|<->|<-|===|!==|<=|>=|==|!=|::|\|>|[|{}()\\[\\]<>])"): set text(weight: 760)
    it
  }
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

// Small status or role pill. Uses Allo opsz 9 (small-size spacing), ROND 75 (capsule harmony), and case-raised punctuation.
#let pill(t, c: slate, filled: false, lift: -0.9pt) = box(
  fill: if filled { c } else { c.lighten(88%) },
  stroke: if filled { none } else { 0.5pt + c.lighten(62%) },
  inset: (x: 4.5pt, y: 1.9pt),
  radius: 6pt,
  baseline: lift,
  text(
    size: 5.6pt,
    weight: 700,
    fill: if filled { white } else { c.darken(25%) },
    tracking: 0.4pt,
    features: caps-feats,
    variations: (opsz: 9, ROND: 75),
    upper(t),
  ),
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
  let head = title-with-tag(
    text(size: size, weight: 650, fill: c.darken(35%), features: sans-feats, variations: (opsz: 14, ROND: 45), title),
    tag,
    opt: opt,
  )
  let txt = if note == none { head } else {
    stack(
      spacing: 3.2pt,
      head,
      text(size: 6.8pt, weight: 420, fill: muted, features: sans-feats, variations: (opsz: 9, ROND: 55), note),
    )
  }
  if icon == none { txt } else {
    grid(columns: (auto, 1fr), column-gutter: 6pt, align: horizon, ico(icon, c: c, h: 15pt), txt)
  }
}

// Port number badge, e.g. ":8443" (Paper Mono medium-bold with slashed zero).
#let pin-body(t) = box(
  fill: ink,
  radius: 2.5pt,
  inset: (x: 3pt, y: 1.7pt),
  text(font: mono, size: 6.1pt, weight: 620, fill: white, features: mono-caps-feats, t),
)

// Syntax-highlighted code well (Paper Mono with ligatures + bold symbols & ligatures).
#let code-well(code, lang: "ts", size: 6.2pt) = block(
  width: 100%,
  fill: code-bg,
  stroke: 0.5pt + hair,
  radius: 4pt,
  inset: (x: 5.5pt, y: 4.5pt),
  {
    set par(leading: 0.52em)
    set raw(theme: _code-theme)
    show raw: set text(font: mono, size: size, weight: 430, ligatures: true, features: mono-feats)
    // Reach inside raw.line so `->` forms Paper Mono's true 2-cell bold ligature (not 1-cell `→`)
    show raw.line: it => {
      show "→": text(weight: 760, fill: rgb("#be123c"), "->")
      show regex("(===|!==|<=|>=|==|!=|=>|::|\|>)"): set text(weight: 760)
      it
    }
    let rendered = if lang == "ts" or lang == "js" or lang == "tsx" or lang == "jsx" { code.replace("->", "→") } else { code }
    raw(rendered, lang: lang, block: true)
  },
)

// Helper to render inline Paper Mono code with bold ligatures & operator symbols.
#let _mono-code(s, size: 6.1pt, c: ink, base: 460) = {
  show regex("(->|=>|<->|<-|===|!==|<=|>=|==|!=|::|\|>|[|{}()\\[\\]<>])"): set text(weight: 760)
  text(font: mono, size: size, weight: base, fill: c, ligatures: true, features: mono-feats, s)
}

// Relation pill on an arrow: Allo opsz 9 verb + Paper Mono code/type with bold symbols.
#let edge-chip(verb, code: none, c: indigo) = box(
  fill: c.lighten(93%),
  stroke: 0.6pt + c.lighten(52%),
  radius: 3.5pt,
  inset: (x: 4.2pt, y: 2pt),
  {
    text(size: 6.3pt, weight: 460, fill: c.darken(30%), features: sans-feats, variations: (opsz: 9, ROND: 55), verb)
    if code != none [#h(3pt)#_mono-code(code, size: 6.2pt, c: c.darken(38%), base: 520)]
  },
)

#let lbl-body(body, c, bg) = box(
  fill: bg,
  inset: (x: 2.8pt, y: 1.4pt),
  radius: 2.5pt,
  text(size: 6.7pt, weight: 450, fill: c, features: sans-feats, variations: (opsz: 9, ROND: 50), body),
)

// Icon with a small caption under it, for rows of resources.
#let ic-cap(name, cap, c: ink, h: 16pt) = box(align(center)[
  #ico(name, c: c, h: h) \
  #v(-3pt)
  #text(size: 6pt, weight: 440, fill: muted, features: sans-feats, variations: (opsz: 9, ROND: 50), cap)
])

// Numbered circle, used for step order (Allo tabular footed digits).
#let badge(n, c) = box(
  width: 11.2pt, height: 11.2pt, radius: 5.6pt, fill: c, baseline: 25%,
  align(center + horizon, text(size: 6.3pt, weight: 700, fill: white, features: caps-feats, variations: (opsz: 9, ROND: 60), str(n))),
)

// Display page title (Allo opsz 32 display optical cut, firmer ROND 38).
#let page-title(t, logo: none) = {
  let heading = text(size: 20.5pt, weight: 700, tracking: -0.35pt, features: sans-feats, variations: (opsz: 32, ROND: 38), t)
  if logo == none {
    heading
  } else {
    grid(
      columns: (auto, auto, auto),
      column-gutter: 12pt,
      align: horizon,
      image(logo, height: 24pt),
      line(angle: 90deg, length: 22pt, stroke: 1pt + hair),
      heading,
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
    #title-with-tag(text(size: 11.5pt, weight: 680, features: sans-feats, variations: (opsz: 20, ROND: 42), title), tag)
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
    [#lead#text(size: 6.6pt, weight: 780, fill: c.darken(22%), tracking: 0.45pt, features: caps-feats, variations: (opsz: 9, ROND: 50), upper(tag-text))#h(5pt)#text(size: 7.6pt, weight: 430, fill: ink, features: sans-feats, variations: (opsz: 9, ROND: 50), body-text)]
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
        title-with-tag([#lead#text(size: 9.8pt, weight: 760, fill: c.darken(22%), tracking: 0.3pt, features: sans-feats, variations: (opsz: 18, ROND: 40), it.title)], it.at("tag", default: none))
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
  title-with-tag([#lead#text(size: 9.8pt, weight: 780, fill: c, tracking: 0.6pt, features: caps-feats, variations: (opsz: 20, ROND: 35), upper(t))], tag)
}

#let code-card-header(c, title, icon, tag) = {
  let lead = if icon == none { [] } else [#ico(icon, c: c, h: 11pt) #h(3pt)]
  title-with-tag([#lead#text(size: 8.6pt, weight: 650, fill: c.darken(35%), features: sans-feats, variations: (opsz: 14, ROND: 45), title)], tag)
}

#let step-lbl-body(on, when, calls, returns, c, bg) = box(
  fill: bg,
  inset: (x: 4pt, y: 2.5pt),
  radius: 3.5pt,
  {
    set par(leading: 0.5em)
    let key(k) = text(size: 5.8pt, weight: 700, fill: muted, features: caps-feats, variations: (opsz: 9, ROND: 50), k)
    let lines = ()
    if on != none {
      lines.push([#key("on") #h(2.5pt)#text(size: 6.7pt, weight: 650, fill: c.darken(15%), features: sans-feats, variations: (opsz: 9, ROND: 50), on)])
    }
    if when != none {
      lines.push([#key("if") #h(2.5pt)#_mono-code(when, c: ink)])
    }
    if calls != none {
      let call-list = if type(calls) == array { calls } else { (calls,) }
      for fn in call-list {
        lines.push([#key("calls") #h(2.5pt)#_mono-code(fn, c: c.darken(25%))])
      }
    }
    if returns != none {
      lines.push([#key("adds") #h(2.5pt)#_mono-code(returns, c: c.darken(32%))])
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
        #text(size: 5.9pt, weight: 750, fill: crimson.darken(15%), features: caps-feats, variations: (opsz: 9, ROND: 50), "RETURNS ERR:")#h(3.5pt)#_mono-code(errors, size: 6.1pt, c: crimson.darken(30%), base: 480)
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
// Set `stream: true` for continuous streams / reactive push (draws a double-chevron tip).
#let arrow(..pts, c: ink, dash: none, both: false, head: true, stream: false, w: 1.05pt) = {
  import draw: *
  let m = (symbol: "stealth", fill: c, scale: 0.75)
  line(
    ..pts,
    stroke: (paint: c, thickness: w, dash: dash, cap: "round", join: "round"),
    mark: (end: if head { m } else { none }, start: if both { m } else { none }),
  )
  let p = pts.pos()
  if stream and head and p.len() >= 2 {
    let (ax, ay) = p.at(-2)
    let (bx, by) = p.last()
    let dx = bx - ax
    let dy = by - ay
    let dist = calc.sqrt(dx * dx + dy * dy)
    if dist > 0.45 {
      let ux = dx / dist
      let uy = dy / dist
      line(
        (bx - ux * 0.30, by - uy * 0.30),
        (bx - ux * 0.21, by - uy * 0.21),
        stroke: (paint: c, thickness: w),
        mark: (end: m),
      )
    }
  }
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
// True 2D isotropic radiant beam: stacked round-cap strokes with smooth Gaussian falloff
// dissolve seamlessly into the paper on all sides and at both tips (no hard capsule edge).
#let boundary-line(a, b, c, title: none) = {
  import draw: *
  let (x1, y1) = a
  let (x2, y2) = b
  let is-vert = calc.abs(x1 - x2) < 0.001
  // Inset slightly from endpoints so the soft halo tip never crowds the title pill
  let p1 = if is-vert { (x1, y1 - 0.12) } else { (x1 + 0.12, y1) }
  let p2 = if is-vert { (x2, y2 + 0.12) } else { (x2 - 0.12, y2) }

  // 22 concentric round-cap glow layers: smooth 2D falloff to 0% in every direction
  let n = 22
  for k in range(n) {
    let t = (k + 1) / n // 0 -> 1 (narrow inner to wide outer)
    let w = (1.6 + 24.0 * t * t) * 1pt
    let alpha = (3.4 * (1.0 - t) * (1.0 - t) + 0.35) * 1%
    line(p1, p2, stroke: (paint: c.transparentize(100% - alpha), thickness: w, cap: "round"))
  }
  // Subtle luminous inner core + crisp translucent filament
  line(p1, p2, stroke: (paint: c.lighten(32%).transparentize(38%), thickness: 1.4pt, cap: "round"))
  line(p1, p2, stroke: (paint: white.transparentize(25%), thickness: 0.75pt, cap: "round"))

  if title != none {
    if is-vert {
      content((x1, y1 + 0.28), pill(title, c: c, filled: true, lift: 0pt))
    } else {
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
      [#lead#text(size: 6.5pt, weight: 780, fill: c.darken(20%), tracking: 0.45pt, features: caps-feats, variations: (opsz: 9, ROND: 50), upper(tag-text))#h(5pt)#text(size: 7.4pt, weight: 430, fill: ink, features: sans-feats, variations: (opsz: 9, ROND: 50), body-text)]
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
//          stream: bool, err: bool, die: bool, tag: ("text", colour), time: "+180ms TTFT")
//      or (note: true, span: (a, b), label: [...], c: colour, time: "...")
// groups: ((from: row-idx, to: row-idx, span: (a, b), label: "...", c: colour,
//           dash: "dashed", inset: 0.0), ...)
#let _seq-time-chip(t, c: slate) = box(
  fill: c.lighten(93%),
  stroke: 0.5pt + c.lighten(65%),
  radius: 3pt,
  inset: (x: 4pt, y: 1.6pt),
  text(font: mono, size: 5.9pt, weight: 600, fill: c.darken(25%), features: mono-feats, t),
)

#let seq(actors, msgs, groups: (), w: 18.4, dy: 1.05) = canvas(length: 1cm, {
  import draw: *
  let n = actors.len()
  let xs = range(n).map(i => w * (i + 0.5) / n)
  let bw = calc.min(w / n - 0.35, 4.8)
  let top = -1.25

  let ys = ()
  let cur-y = top - 0.78
  for (k, m) in msgs.enumerate() {
    let starts-here = groups.filter(g => g.from == k).len()
    if starts-here > 0 { cur-y -= 0.46 * starts-here }
    ys.push(cur-y)
    cur-y -= if "note" in m { dy + 0.16 } else { dy }
  }
  let total = cur-y - 0.15

  for g in groups {
    let (a, b) = g.span
    let ins = g.at("inset", default: 0.0)
    let pad-top = g.at("pad-top", default: 0.64 - ins * 0.4)
    let pad-bot = g.at("pad-bot", default: 0.46 - ins * 0.35)
    let x1 = xs.at(a) - bw / 2 - 0.15 + ins
    let x2 = xs.at(b) + bw / 2 + 0.15 - ins
    let y1 = ys.at(g.from) + pad-top
    let y2 = ys.at(g.to) - pad-bot
    rect(
      (x1, y1), (x2, y2),
      radius: 0.18,
      fill: if ins > 0 { g.c.lighten(95%) } else { tint(g.c) },
      stroke: (paint: soft(g.c).darken(15%), thickness: 0.9pt, dash: g.at("dash", default: "dashed")),
    )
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
      #lead#text(size: 8.2pt, weight: 680, fill: c.darken(30%), features: sans-feats, variations: (opsz: 14, ROND: 45), t)#if sub != none [\ #text(size: 6.1pt, weight: 420, fill: muted, features: sans-feats, variations: (opsz: 9, ROND: 55), sub)]
    ]))
  }

  for g in groups {
    let (a, b) = g.span
    let ins = g.at("inset", default: 0.0)
    let pad-top = g.at("pad-top", default: 0.64 - ins * 0.4)
    let x1 = xs.at(a) - bw / 2 - 0.15 + ins
    let y1 = ys.at(g.from) + pad-top
    content((x1 + 0.22, y1), anchor: "west", pill(g.label, c: g.c, filled: true, lift: 0pt))
  }

  let has-time = msgs.any(m => "time" in m and m.time != none)
  let x-right-edge = xs.last() + bw / 2 + 0.18
  let x-time = x-right-edge + 0.42
  if has-time {
    content((x-time, top / 2), anchor: "west", text(size: 6.1pt, weight: 740, fill: muted, tracking: 0.5pt, features: caps-feats, variations: (opsz: 9, ROND: 50), "TIMING"))
  }

  for (k, m) in msgs.enumerate() {
    let y = ys.at(k)
    let is-err = m.at("err", default: false)
    let is-die = m.at("die", default: false)
    let is-stream = m.at("stream", default: false)
    let mc = if is-err or is-die { crimson } else { m.c }
    if "note" in m {
      let (a, b) = m.span
      let x1 = xs.at(a) - bw / 2 - 0.05
      let x2 = xs.at(b) + bw / 2 + 0.05
      rect((x1, y + 0.34), (x2, y - 0.34), radius: 0.12, fill: white, stroke: (paint: soft(mc).darken(22%), thickness: 0.8pt))
      content(((x1 + x2) / 2, y), box(width: (x2 - x1 - 0.25) * 1cm, align(center, text(size: 6.5pt, fill: mc.darken(35%))[#badge(k + 1, mc) #h(2pt) #m.label])))
    } else {
      let x1 = xs.at(m.from)
      let x2 = xs.at(m.to)
      let dash = if is-die { none } else if is-err or m.at("resp", default: false) { "dashed" } else { none }
      let sw = if is-die { 1.6pt } else { 1.05pt }
      arrow((x1, y - 0.12), (x2, y - 0.12), c: mc, dash: dash, both: m.at("both", default: false), stream: is-stream, w: sw)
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
    if "time" in m and m.time != none {
      let tc = m.at("time-c", default: if is-err or is-die { crimson } else { slate })
      line((x-right-edge + 0.02, y - 0.06), (x-time - 0.08, y - 0.06), stroke: (paint: hair.darken(12%), thickness: 0.6pt, dash: "dotted"))
      content((x-time, y - 0.06), anchor: "west", _seq-time-chip(m.time, c: tc))
    }
  }
})

// ─────────────── concurrency & latency timeline ──────────────────
// lanes:   ((title: "...", role: "...", icon: "lu-...", c: colour,
//            segs: ((t0: 0, t1: 180, label: "...", c: colour, kind: "run"|"wait"|"stream"|"cleanup",
//                    interrupted: bool, done: bool, tag: ("...", colour)), ...)), ...)
// links:   ((from: lane-idx, to: lane-idx, t: num, c: colour, dash: none|"dashed", label: none), ...)
// markers: ((t: num, label: "...", c: colour, pos: "top"|"bottom"), ...)
#let _tl-lane-body(title, role, icon, c) = {
  set par(leading: 0.36em)
  let txt = if role == none {
    text(size: 7.8pt, weight: 650, fill: c.darken(32%), features: sans-feats, variations: (opsz: 14, ROND: 45), title)
  } else {
    stack(
      spacing: 2.2pt,
      text(size: 7.8pt, weight: 650, fill: c.darken(32%), features: sans-feats, variations: (opsz: 14, ROND: 45), title),
      text(size: 6.1pt, weight: 420, fill: muted, features: sans-feats, variations: (opsz: 9, ROND: 55), role),
    )
  }
  if icon == none { txt } else {
    grid(columns: (auto, 1fr), column-gutter: 5pt, align: horizon, ico(icon, c: c, h: 12.5pt), txt)
  }
}

// Full diagonal hatch tiling fill for streaming timeline bars.
#let _stream-hatch(c) = tiling(size: (6.5pt, 6.5pt), {
  place(rect(width: 6.5pt, height: 6.5pt, fill: c.lighten(93%), stroke: none))
  place(line(start: (0pt, 6.5pt), end: (6.5pt, 0pt), stroke: 0.6pt + c.lighten(70%)))
  place(line(start: (-6.5pt, 6.5pt), end: (6.5pt, -6.5pt), stroke: 0.6pt + c.lighten(70%)))
  place(line(start: (0pt, 13pt), end: (13pt, 0pt), stroke: 0.6pt + c.lighten(70%)))
})

#let _tl-seg-body(label, c, kind, dur: none, tag: none) = {
  let txt-c = if kind == "wait" { c.darken(25%) } else { c.darken(38%) }
  let lead = if kind == "stream" [#text(font: mono, size: 6.2pt, weight: 760, fill: c.darken(18%), "»")#h(2.5pt)] else []
  let dur-piece = if dur != none [#h(4pt)#text(font: mono, size: 5.7pt, weight: 520, fill: c.darken(10%), features: mono-feats, dur)] else []
  let tail = if tag != none [#h(4pt)#pill(tag.at(0), c: tag.at(1), lift: -0.4pt)] else []
  [#lead#text(size: 6.4pt, weight: if kind == "wait" { 460 } else { 580 }, fill: txt-c, features: sans-feats, variations: (opsz: 9, ROND: 50), label)#dur-piece#tail]
}

#let timeline(
  lanes,
  max-t,
  unit: "ms",
  ticks: (),
  minor-step: none,
  links: (),
  markers: (),
  w: 25.0,
  label-w: 5.5,
  lane-h: 1.32,
) = canvas(length: 1cm, {
  import draw: *
  let x0 = label-w + 0.35
  let tx(t) = x0 + (t / max-t) * w
  let ly(i) = -0.82 - i * lane-h
  let y-top = -0.18
  let y-bot = ly(lanes.len() - 1) - lane-h / 2 - 0.32
  let bh = 0.62

  // Alternating lane bands for effortless horizontal scanning
  for (i, lane) in lanes.enumerate() {
    let ym = ly(i)
    let fill-c = if calc.rem(i, 2) == 0 { rgb("#f8fafc") } else { white }
    rect((0, ym + lane-h / 2), (x0 + w + 0.3, ym - lane-h / 2), radius: 0.04, fill: fill-c, stroke: none)
    line((0, ym - lane-h / 2), (x0 + w + 0.3, ym - lane-h / 2), stroke: 0.45pt + hair)
  }
  line((0, y-top), (x0 + w + 0.3, y-top), stroke: 0.75pt + hair.darken(14%))
  line((x0, y-top), (x0, y-bot), stroke: 0.75pt + hair.darken(14%))

  // Precision ruler minor ticks along top axis
  if minor-step != none and minor-step > 0 {
    let n-minor = int(calc.floor(max-t / minor-step))
    for k in range(n-minor + 1) {
      let mt = k * minor-step
      let x = tx(mt)
      line((x, y-top), (x, y-top + 0.08), stroke: 0.5pt + hair.darken(18%))
    }
  }

  // Major vertical time grid ticks
  for t in ticks {
    let x = tx(t)
    line((x, y-top), (x, y-top + 0.15), stroke: 0.75pt + muted.lighten(20%))
    line((x, y-top), (x, y-bot), stroke: (paint: hair.darken(4%), thickness: 0.55pt, dash: if t == 0 { none } else { "dotted" }))
    content((x, y-top + 0.20), anchor: "south", text(font: mono, size: 6.1pt, weight: 560, fill: muted, features: mono-feats, str(t) + unit))
  }

  // Subtle vertical guide lines for milestone markers (drawn behind connectors and bars)
  for m in markers {
    let x = tx(m.t)
    let mc = m.c
    let pos = m.at("pos", default: "top")
    line((x, y-top), (x, y-bot - 0.06), stroke: (paint: mc.transparentize(60%), thickness: 0.75pt, dash: "dashed"))
    if pos == "bottom" {
      content((x, y-bot - 0.20), anchor: "north", pill(m.label, c: mc, filled: true, lift: 0pt))
    } else {
      content((x, y-top + 0.66), anchor: "south", pill(m.label, c: mc, filled: true, lift: 0pt))
    }
  }

  // Lane labels on left
  for (i, lane) in lanes.enumerate() {
    let ym = ly(i)
    let lc = lane.at("c", default: slate)
    content(
      (0.22, ym),
      anchor: "west",
      box(width: (label-w - 0.3) * 1cm, _tl-lane-body(lane.title, lane.at("role", default: none), lane.at("icon", default: none), lc)),
    )
  }

  // Exact-time causal connectors at true x = tx(t), drawn strictly in the gaps between bars.
  // Never offset off `t`, never cut into the middle of a bar.
  for lnk in links {
    let x = tx(lnk.t)
    let lc = lnk.at("c", default: slate)
    let dash = lnk.at("dash", default: none)
    let targets = if type(lnk.to) == array { lnk.to } else { (lnk.to,) }
    let ordered = targets.sorted()
    if lnk.from < ordered.first() {
      // Downward cascade: overlap 0.03cm into the straight bar edge so corner fuses seamlessly
      let prev = lnk.from
      for tgt in ordered {
        let sy = ly(prev) - bh / 2 + 0.03
        let ey = ly(tgt) + bh / 2
        arrow((x, sy), (x, ey), c: lc, dash: dash, w: 0.9pt)
        prev = tgt
      }
    } else if lnk.from > ordered.last() {
      // Upward handoff / join
      let prev = lnk.from
      for tgt in ordered.rev() {
        let sy = ly(prev) + bh / 2 - 0.03
        let ey = ly(tgt) - bh / 2
        arrow((x, sy), (x, ey), c: lc, dash: dash, w: 0.9pt)
        prev = tgt
      }
    }
    if "tick" in lnk and lnk.tick {
      line((x, y-top), (x, y-top + 0.13), stroke: 0.9pt + lc)
      content((x, y-top + 0.18), anchor: "south", text(font: mono, size: 5.7pt, weight: 650, fill: lc.darken(15%), features: mono-feats, str(lnk.t) + unit))
    }
  }

  // Crisp precision bars (tight 0.04cm corners so start/end edges align dead-flush on exact t)
  for (i, lane) in lanes.enumerate() {
    let ym = ly(i)
    let lc = lane.at("c", default: slate)
    for seg in lane.segs {
      let sc = seg.at("c", default: lc)
      let kind = seg.at("kind", default: "run")
      let x1 = tx(seg.t0)
      let x2 = tx(seg.t1)
      let fill-c = if kind == "stream" {
        _stream-hatch(sc)
      } else if kind == "wait" {
        sc.lighten(94%)
      } else if kind == "cleanup" {
        sc.lighten(90%)
      } else {
        sc.lighten(86%)
      }
      let dash = if kind == "wait" { "dashed" } else { none }
      rect((x1, ym + bh / 2), (x2, ym - bh / 2), radius: 0, fill: fill-c, stroke: (paint: sc, thickness: 0.9pt, dash: dash))
      if "label" in seg and seg.label != none {
        let seg-w = x2 - x1
        let dur = seg.at("dur", default: none)
        let tag = seg.at("tag", default: none)
        let est-w = (seg.label.len() + (if dur != none { dur.len() + 2 } else { 0 }) + (if kind == "stream" { 2 } else { 0 })) * 0.125
        if seg-w - 0.24 >= est-w {
          content(
            (x1 + 0.16, ym),
            anchor: "west",
            box(width: (seg-w - 0.24) * 1cm, _tl-seg-body(seg.label, sc, kind, dur: dur, tag: tag)),
          )
        } else {
          let lane-bg = if calc.rem(i, 2) == 0 { rgb("#f8fafc") } else { white }
          content(
            (x2 + 0.14, ym),
            anchor: "west",
            box(fill: lane-bg, inset: (x: 2.5pt, y: 1pt), radius: 2pt, _tl-seg-body(seg.label, sc, kind, dur: dur, tag: tag)),
          )
        }
      }
      if seg.at("interrupted", default: false) {
        line((x2, ym + bh / 2), (x2, ym - bh / 2), stroke: (paint: crimson, thickness: 1.8pt, cap: "butt"))
        if not seg.at("has-cleanup", default: false) {
          content((x2 + 0.14, ym), anchor: "west", pill("INTERRUPTED", c: crimson, filled: true, lift: 0pt))
        }
      }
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
