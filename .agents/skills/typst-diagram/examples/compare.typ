// Example: composable `compare()` primitive for side-by-side options (`flow: false`)
// and failure-driven evolutions (`flow: true`). Any diagram canvas fits inside `body`.
// Build: typst compile compare.typ

#import "diagram.typ": *

#show: setup.with(title: "Comparing options and evolutions", width: 31cm)

#page-title[Comparing candidate shapes and failure-driven evolution]

#panel(teal, "Compare two candidate shapes", compare((
  (
    title: "Option A: Shared Config bag",
    icon: "lu-layers",
    c: slate,
    dash: "dashed",
    tag: ("rejected", crimson),
    body: canvas(length: 1cm, {
      import draw: *
      code-card(
        (0, 0), (5.5, -2.7), slate, "type Config",
        "type Config = {\n  dgKey?: string\n  aiKey?: string\n  wantVisuals: boolean\n}",
        lang: "ts",
      )
      card((6.9, 0), (12.1, -1.05), slate, "cli.ts", note: "Re-checks if (!dgKey)")
      card((6.9, -1.35), (12.1, -2.4), slate, "transcribe.ts", note: "Uses dgKey! non-null cast")
      card((6.9, -2.7), (12.1, -3.75), slate, "visuals.ts", note: "Re-checks wantVisuals && aiKey")

      arrow((5.5, -0.52), (6.9, -0.52), c: crimson, dash: "dashed")
      arrow((5.5, -1.35), (6.3, -1.35), (6.3, -1.88), (6.9, -1.88), c: crimson, dash: "dashed")
      arrow((5.5, -2.15), (6.0, -2.15), (6.0, -3.22), (6.9, -3.22), c: crimson, dash: "dashed")
    }),
    footer: ("Trade-offs", "Zero boundary boilerplate, but 3 callers re-check optional keys and share hidden flag coupling.", crimson),
  ),
  (
    title: "Option B: Single owner + union",
    icon: "lu-shield-check",
    c: emerald,
    tag: ("picked", emerald),
    body: canvas(length: 1cm, {
      import draw: *
      card((0, 0), (5.5, -1.2), emerald, "requireAuth()", tag: ("owner", emerald), note: "Sole validator at startup")
      code-card(
        (0, -1.7), (5.5, -3.75), teal, "type RunAuth",
        "| { mode: \"audio\", dgKey }\n| { mode: \"visuals\", dgKey, aiKey }",
        lang: "ts",
      )
      arrow((2.75, -1.2), (2.75, -1.7), c: emerald)

      card((6.9, -0.45), (12.1, -1.75), teal, "transcribe.ts", note: "Receives required dgKey: string")
      card((6.9, -2.3), (12.1, -3.6), teal, "visuals.ts", note: "Only called on visuals branch")

      arrow((5.5, -2.45), (6.2, -2.45), (6.2, -1.1), (6.9, -1.1), c: teal)
      arrow((5.5, -3.05), (6.9, -3.05), c: teal)
    }),
    footer: ("Trade-offs", "One owner and zero optional checks downstream. Cost: one extra union type at startup.", emerald),
  ),
)))

#v(10pt)

#panel(sky, "Failure-driven evolution (compare with flow: true)", compare(
  flow: true,
  (
    (
      title: "1. Naive",
      c: slate,
      dash: "dashed",
      tag: ("fails", crimson),
      body: canvas(length: 1cm, {
        import draw: *
        card((0, 0), (3.1, -1.05), slate, "Run A", icon: "lu-terminal")
        card((4.2, 0), (7.3, -1.05), slate, "Run B", icon: "lu-terminal")
        card((1.2, -1.7), (6.1, -2.65), amber, "cache.json", icon: "lu-file-json")
        arrow((1.55, -1.05), (1.55, -1.38), (3.1, -1.38), (3.1, -1.7), c: crimson)
        arrow((5.75, -1.05), (5.75, -1.38), (4.2, -1.38), (4.2, -1.7), c: crimson)
      }),
      footer: ("Breaks", "Two runs write at the same time and corrupt the JSON.", crimson),
    ),
    (
      title: "2. Add lockfile",
      c: amber,
      tag: ("fails", crimson),
      body: canvas(length: 1cm, {
        import draw: *
        card((0, 0), (3.3, -1.05), amber, "acquire .lock", icon: "lu-lock")
        card((4.1, 0), (7.3, -1.05), amber, "write file", icon: "lu-file-json")
        arrow((3.3, -0.52), (4.1, -0.52), c: amber)
        card((1.4, -1.7), (5.9, -2.65), crimson, "crash mid-write", icon: "lu-ban")
        arrow((5.7, -1.05), (5.7, -1.38), (3.65, -1.38), (3.65, -1.7), c: crimson, dash: "dashed")
      }),
      footer: ("Breaks", "A crash mid-write leaves a stale .lock file so the next run hangs.", crimson),
    ),
    (
      title: "3. Temp file + rename",
      c: emerald,
      tag: ("works", emerald),
      body: canvas(length: 1cm, {
        import draw: *
        card((0, -0.3), (3.35, -1.65), teal, "cache.pid.tmp", icon: "lu-file-json", note: "Per-process file")
        card((4.25, -0.3), (7.3, -1.65), emerald, "cache.json", icon: "lu-shield-check", note: "Atomic swap")
        arrow((3.35, -0.98), (4.25, -0.98), c: emerald)
        lbl((3.8, -2.15), [POSIX rename()], c: emerald, bg: tint(emerald))
        rect((0, 0), (7.3, -2.65), stroke: none, fill: none)
      }),
      footer: ("Works", "Crashing at any step leaves the previous valid cache.json intact.", emerald),
    ),
  ),
))
