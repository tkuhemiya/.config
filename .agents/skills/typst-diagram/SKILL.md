---
name: typst-diagram
description: Use when asked to "diagram this in typst", draw an architecture, codebase map, boundary, state, sequence, timeline, blast radius, invalidation, or comparison diagram, or edit a .typ diagram.
disable-model-invocation: true
---

# Typst diagrams

The style comes from a hand-drawn architecture document: each part of the system gets one colour, components are white cards with an icon, zones are tinted regions, arrows run at right angles and carry clear labels, and port numbers sit as black badges where an arrow enters a card. Everything is placed by hand in cm coordinates. There is no auto-layout, so the work is in planning coordinates and checking the render.

The skill ships:

- `lib/diagram.typ`: the helpers (theme, `card`, `code-card`, `region`, `boundary-line`, `arrow`, `to-port`, `edge-lbl`, `step-lbl`, `seq`, `timeline`, `compare`, `callout`, `chevrons`). Read its comments for every signature.
- `fonts/`: bundled variable fonts (`AlloVariable.ttf` for UI/titles with `opsz`/`ROND` axes, `PaperMono[wght].ttf` for code with bold ligatures and symbols). Pass `--font-path <skill>/fonts` when compiling if they are not installed in the system font folder.
- `scripts/icons.sh`: fetches icons into an `icons/` folder.
- `examples/`: standalone examples for every diagram kind. Read only the example matching the diagram you are about to draw.

## Pick one diagram kind

Draw only the diagram kind that answers the user's question. Do not tack on unrequested chevron pipelines, sequence diagrams, or extra pages.

| Question | Diagram kind | Example to read |
|---|---|---|
| Services, networks, ports, trust boundaries, sharded workers | Architecture | `examples/example.typ` or `examples/architecture-boundaries.typ` |
| Modules, functions, parse/auth/I/O boundaries, errors | Codebase map | `examples/codebase-map.typ` |
| Lifecycle with states, conditions, side effects, illegal transitions | State diagram | `examples/state.typ` |
| Step-by-step calls across actors (success, retry, streaming, loops, parallel tools, timing, error, crash) | Sequence diagram | `examples/sequence.typ` or `examples/sequence-agent.typ` |
| Concurrency, fiber races, interruption, streaming TTFT, latency waterfalls | Timeline | `examples/timeline.typ` |
| What a code change breaks or what a write invalidates across 1 to N hops | Blast radius / invalidation | `examples/blast-radius.typ` or `examples/invalidation.typ` |
| Comparing options (A vs B) or failure-driven steps (v1 -> v2 -> v3) | `compare(...)` wrapping any diagram above | `examples/compare.typ` |

## Set up

```
my-diagram/
  diagram-name.typ    // #import "diagram.typ": *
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
#show: setup.with(title: "...", width: 36cm)   // height grows to fit
#page-title[System overview]                   // logo: "icons/x.svg" optional
#align(center, canvas(length: 1cm, {
  import draw: *
  ...
}))
```

Use `#pagebreak()` only when the user actually asks for multiple views.

## Plan before drawing

1. Pick the one diagram kind from the table above and read its matching example in `examples/`.
2. List every real zone, input, module, state, or external dependency involved. Give each zone one hue from the palette (`indigo teal amber purple sky pink lime`; `slate` for people and outside systems; `crimson` for failures, crashes, and breakage; `emerald` for safe, verified, success, and picked outcomes). Bind them to names that say what they mean: `#let cp = indigo // control plane`.
3. Sketch a grid. Lay zones as columns or bands; put request flow top to bottom or causal flow left to right. Pick round numbers for rows and columns and keep repeating coordinates in `let` bindings.
4. Size: card height 0.9 for a title only, 1.4 to 1.75 with a note; gaps between cards 1.0 to 1.6 so labels fit cleanly; region padding ~0.5 to 0.6; region title needs ~0.9 above the first card.

## Clarity rules (zero context required)

Write every diagram so a teammate with no context on our skills or codebase conventions understands it on sight.

- **No legends.** Every box, colour, arrow, and tag must explain itself in place.
- **No page subtitles.** Keep `#page-title[...]` clean. Put component descriptions inside card `note:` text instead.
- **No middle-dot chains (`A · B · C`).** Write a plain short phrase with real grammar (`logs once, returns HTTP 402`, not `LOG ONCE · HTTP 402`).
- **No mystery nouns on arrows.** Use `edge-lbl(p, "returns", code: "RunAuth", c: teal)` or a plain verb phrase (`reads same file`, `if cues empty, throws AssertionError`) so the relation to code is unmistakable.
- **No orphan boxes.** Every box on the canvas must connect to the flow. Do not leave out real external dependencies (if the code calls OpenAI and Deepgram, show both).
- **No UML shorthand or internal jargon.** In state diagrams, write `on`, `if`, `calls`, `adds` via `step-lbl` instead of `[guard] / action`, and mark end states `FINAL, NO EXIT` instead of `TERMINAL`. In blast radius diagrams, write `SAFE`, `BREAKS`, or `UNTESTED` and explain how you checked it in the card note, never `CLEARED STEP 4`.
- **Syntax-highlighted code.** Put code, function signatures, types, and state fields inside `code-card` (which renders a tinted `code-well` with language highlighting).

## Drawing rules

- **One colour per zone.** A zone's region, cards, internal arrows, and labels use its colour. An arrow takes the colour of the caller or outcome (`crimson` for failure or breakage, `emerald` for success or safe).
- **Right angles only.** Give `arrow` corner points: `arrow((a), (x, ya), (x, yb), (b))`.
- **Ports.** When a call enters a listening port, use `to-port(..., t: ":8443")` with the last point on the card edge; the badge sits on the edge and the arrow stops at it.
- **Joins and crossings.** Lines that merge or split get a `junction` dot, never an arrowhead in the middle. If a line must cross another, draw it last with `bridged(..., bg: ...)` matching the background under the crossing, or reroute.
- **Labels.** `lbl` background (`bg`) must match what is under it: `tint(c)` inside a region, `paper` on bare page, `white` inside a card. For a label beside a vertical line use `at: "west"` and x + 0.12 to 0.15.
- **Line kinds.** Solid for direct calls; `dash: "dashed"` for responses, error returns, implicit/file couplings, or async paths; `dash: "dotted"` with `w: 1.15pt` to `1.4pt` for telemetry or external trigger links; `stream: true` for continuous streams or reactive push (draws a double-chevron tip).
- **Optional, sharded, and repeated components.** `card(..., opt: true)` dashes the border and adds an OPTIONAL tag. `card(..., tag: ("safe", emerald))` adds any custom aligned pill. Use `stack-shadow` before `card` for "many of these", paired with pills like `SHARDED BY sessionId` or `1..N workers` for sharded actors and auto-scaled workers.
- **Draw order.** Regions, then radiant `boundary-line` dividers, then cards, then arrows and labels, then `bridged` lines last.

## Diagram-specific patterns

- **Architecture (`examples/example.typ`, `examples/architecture-boundaries.typ`).** Use radiant `boundary-line` dividers across trust, network, or credential boundaries (`LOCAL MACHINE | PUBLIC EDGE | CREDENTIALS`). Use `stack-shadow` plus a sharded/worker pill for dynamic actor pools, and `stream: true` for pushed SSE or live feeds.
- **Codebase map (`examples/codebase-map.typ`).** Separate raw inputs, parsers, pure core (zero direct external I/O), and I/O adapters + external systems with `boundary-line`. List module functions in `code-card`. Put module-local errors in `code-card(..., errors: "...")` and errors returned by multiple modules in a bottom `SHARED ERRORS` region routed to the edge handler. Show crash paths with the exact trigger (`if cues empty, throws AssertionError`).
- **State diagram (`examples/state.typ`).** Use `code-card` per state so each box carries only the fields valid in that state. Omit tags on normal states; tag entry with `START` plus `state-start` and end states with `tag: ("final, no exit", c)` plus `final: true`. Label transitions with `step-lbl(p, on: ..., when: ..., calls: ..., returns: ...)`. Use `forbidden-x` for impossible transitions. When transitions depend on external webhooks or APIs, add a top `External triggers and services` strip connected down with dotted arrows.
- **Sequence diagram (`examples/sequence.typ`, `examples/sequence-agent.typ`).** Use `seq(actors, msgs, groups: (), w: ...)` inside a `panel`. Always include the success path alongside retries, expected failures (`err: true`), and bug crashes (`die: true`). Use plain-English `groups` titles (`Success path: ...`, `Agent loop: ...`), nested `groups` with `inset: 0.28` for parallel blocks inside a loop, `stream: true` for SSE/streaming arrows, optional right-margin `time:` chips (`+180ms TTFT`), and inline `tag:` pills on key steps.
- **Timeline (`examples/timeline.typ`).** Use `timeline(lanes, max-t, ticks: (...), minor-step: ..., links: (...), markers: (...))` inside a `panel` for concurrent fibers, races, interruption/finalizers, streaming TTFT, and latency waterfalls. Keep bars sharp (`radius: 0`, no left accent bars, no overhanging endcaps) and lock every causal connector to exact `t` in the gaps between bars with no connector dots. Use `kind: "stream"` for full hatched streaming bars, `kind: "wait"` for dashed waiting bars, `interrupted: true` for flush crimson cuts, and `dur:` for inline durations.
- **Blast radius and reactive invalidation (`examples/blast-radius.typ`, `examples/invalidation.typ`).** Lay out causal hop columns left to right: `1. The change`, `2. Direct (1 hop)`, `3. Indirect (2 hops)`, `4. Downstream (3 hops)` (add columns and widen the page for deeper chains). Keep following each branch until it is safe/absorbed or reaches a concrete failure. For reactive invalidation (live DB queries, UI memoization), reuse the same hop layout with `CACHED`, `INVALIDATED`, `RE-RUNS`, and `BAILS OUT` pills plus `stream: true` push edges. End with two `callout` strips: why safe/cached paths hold, and what to fix before shipping.
- **Comparisons and evolutions (`examples/compare.typ`).** Use one composable `compare(items, flow: false | true)` helper. Any canvas (architecture, codebase map, state, sequence, timeline, blast radius) goes in `body`, with optional `tag` and `footer`. Set `flow: false` for side-by-side options (Option A vs Option B) and `flow: true` for failure-driven progressions (1. Naive -> 2. Fix -> 3. Final).
- **Pipeline / stages.** `chevrons(x0, x1, y, ((colour, icon, title), ...))`, with `bracket(x1, x2, y, t, c)` above. Only use when the user asks for a pipeline.

## Check the render

Never hand back a diagram you have not looked at.

```
typst compile --font-path <skill>/fonts my-diagram.typ /tmp/out-{p}.png --ppi 130
```

Read every PNG and check:

- no text overflows a card or collides with a line, pill, badge, or another label
- every arrowhead lands on an edge, not inside a card or short of it
- every label background matches what is under it
- pills sit vertically centered with their titles
- no orphan boxes, no middle-dot chains, no legend needed to read it
- no stray diagonal lines (a missing corner point)

To fix positions, add `debug-grid((x1, y1), (x2, y2))` as the last call in the canvas, render, read coordinates off the PNG, and delete it before finishing. For dense text, render at `--ppi 200` and read again.

Pass `texture: false` to `setup(...)` if you ever want a flat paper fill instead of the default subtle paper grain.

## Pitfalls

- **Parameter `h` shadowing:** A parameter named `h` shadows Typst's `h()` horizontal spacing function inside that function's body. Name it `height` if the function uses `h(...)`.
- **`grid(...)` shadowing inside CeTZ:** Calling `grid(...)` after `import draw: *` resolves to CeTZ's `draw.grid`, not Typst's `std.grid`. Define content helpers that use `grid(...)` outside `import draw: *`.
- **Generics and comments in Typst markup:** `<Item>` or `//` inside `[...]` markup is parsed as a label or line comment. Pass code strings to `code-card` or `raw(...)` instead.
- **`content` widths are lengths:** Multiply cm numbers by `1cm` (`box(width: w * 1cm, ...)`).
- **`card` coordinates:** Top-left `(x1, y1)` and bottom-right `(x2, y2)`, with y negative going down.
- **CeTZ version:** The library pins `@preview/cetz:0.3.4`. If you change the version, verify `line(..., mark:)` and `content(..., anchor:)` still behave.
