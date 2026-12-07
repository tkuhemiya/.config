---
name: typst-diagram
description: Draw polished architecture diagrams in Typst with CeTZ, in a fixed visual style (tinted zones, icon cards, port badges, right-angle arrows, sequence diagrams, pipeline chevrons) that compiles to PDF/PNG. Use for "diagram this in typst", architecture or system overviews, request-path or sequence diagrams, or any .typ diagram request.
---

# Typst diagrams

The style comes from a hand-drawn architecture document: each part of the system gets one colour, components are white cards with an icon, zones are tinted regions, arrows run at right angles and carry small labels, and port numbers sit as black badges where an arrow enters a card. Everything is placed by hand in cm coordinates. There is no auto-layout, so the work is in planning coordinates and then checking the render.

The skill ships:

- `lib/diagram.typ`: the helpers (theme, `card`, `region`, `arrow`, `to-port`, `seq`, …). Read its comments for every signature.
- `scripts/icons.sh`: fetches icons into an `icons/` folder.
- `examples/example.typ`: a two-page diagram using every helper. Read it before writing a new diagram; copy its patterns.

## Set up

```
my-diagram/
  architecture.typ    // #import "diagram.typ": *
  diagram.typ         // copied from lib/diagram.typ
  icons/*.svg
```

`ico` reads `icons/<name>.svg` relative to `diagram.typ`, so the copy must sit beside `icons/`. Copy it rather than importing across folders: Typst can't read files outside the project root.

Fetch icons with `<skill>/scripts/icons.sh icons <name>...`:

| prefix | source | recoloured? |
|---|---|---|
| `lu-server` | Lucide (lucide.dev/icons) | yes, to the card's colour |
| `si-docker` | Simple Icons (simpleicons.org) | filled with `brand.at(name)`, else ink; add brand hexes to `brand` |
| `k8s-deploy` | Kubernetes community icons: deploy svc cm secret ing netpol ns pod sa sts job cronjob crd hpa pv pvc, plus etcd node control-plane | no |
| `prometheus` | CNCF artwork (project logo) | no |

If a fetch fails, find an SVG by hand and save it under the same name. Check Lucide names on lucide.dev before guessing.

Start the document with:

```typst
#import "diagram.typ": *
#show: setup.with(title: "…", width: 43cm)   // height grows to fit
#page-title[System overview]                // logo: "icons/x.svg" optional
#align(center, canvas(length: 1cm, {
  import draw: *
  …
}))
```

Use `#pagebreak()` between pages: one idea per page (overview, resource model, request paths).

## Plan before drawing

1. List the zones (planes, clusters, networks, external parties) and give each one hue from the palette (`indigo teal amber purple sky pink lime`; `slate` for people and outside systems). Bind them to names that say what they mean: `#let cp = indigo // control plane`.
2. List the components per zone, and the edges between them with protocol and port.
3. Sketch a grid. Lay zones as columns or bands; put the request flow top to bottom. Pick round numbers for rows and columns and keep them in `let` bindings when they repeat (`let lane-y = (build: (-2.2, -3.5), …)`).
4. Size: card height 0.9 for a title only, 1.4–1.75 with a note; gaps between cards 1.0–1.5 so labels fit on the arrows between them; region padding ~0.6; region title needs ~0.8 above the first card.

## Drawing rules

- **One colour per zone.** A zone's region, cards, internal arrows and labels all use its colour. An arrow takes the colour of the zone or party that starts the call.
- **Right angles only.** Give `arrow` the corner points: `arrow((a), (x, ya), (x, yb), (b))`.
- **Ports.** When a call enters a listening port, use `to-port(…, t: ":8443")` with the last point on the card edge; the badge sits on the edge and the arrow stops at it.
- **Joins.** Lines that merge or split get a `junction` dot, never an arrowhead in the middle.
- **Crossings.** If a line must cross another, draw it last with `bridged(…)` so it hops over. Better: reroute.
- **Labels.** `lbl` text is short (2–5 words), lowercase except names. Its `bg` must match what is under it: `tint(c)` inside a region, `paper` on the bare page, `white` inside a card. Otherwise it shows as a white patch. For a label beside a vertical line use `at: "west"` and x + 0.12–0.15.
- **Line kinds**: solid for calls; `dash: "dashed"` for responses, tunnels, optional or async paths; `dash: "dotted"` with `w: 1.4pt` for telemetry.
- **Optional components**: `card(…, opt: true)` dashes the border and adds an OPTIONAL tag. "Many of these": `stack-shadow` before the card.
- **Groups of resources**: a white `rect` with a bold title and a row of `ic-cap` icons.
- **Draw order**: regions, then cards, then arrows and labels, then `bridged` lines last.

## Other diagram kinds

- **Sequence**: `seq(actors, msgs, w: …)` inside a `panel`. Messages auto-number; `resp: true` is a dashed return; a `note` spans lifelines `(a, b)`. Keep each label under ~40 characters, or widen `w`.
- **Pipeline / stages**: `chevrons(x0, x1, y, ((colour, icon, title), …))`, with `bracket(x1, x2, y, t, c)` above to say who does each part.
- **Matrix of lanes** (stages × kinds): compute column x's with `range(n).map(…)` and draw `card`s per cell, arrows between columns.
- **Deployment variants side by side**: two `rect` frames in one canvas inside a `panel`.

## Check the render

Never hand back a diagram you have not looked at.

```
typst compile architecture.typ /tmp/…/out-{p}.png --ppi 110
```

Read each PNG and check:

- no text overflows a card or collides with a line, badge or another label
- every arrowhead lands on an edge, not inside a card or short of it
- every label background matches what is under it
- spacing between cards and rows is even
- no stray diagonal lines (a missing corner point)

To fix positions, add `debug-grid((x1, y1), (x2, y2))` as the last call in the canvas: it overlays a labelled 1 cm grid so you can read coordinates off the PNG. Remove it before finishing. For detail, render at `--ppi 200` and read again.

The `unknown font family` warnings for Inter and DejaVu Sans are harmless; the fallback (Helvetica Neue) is used. Install Inter for the intended look.

## Pitfalls

- A parameter named `h` shadows Typst's `h()` spacing function inside that function's body. Name it `height`.
- `content` widths are lengths: multiply cm numbers by `1cm` (`box(width: w * 1cm, …)`).
- `card` coordinates are corners `(x1, y1)` top-left and `(x2, y2)` bottom-right, with y negative going down.
- The library pins `@preview/cetz:0.3.4`. If you change the version, check that `line(…, mark:)` and `content(…, anchor:)` still behave.
