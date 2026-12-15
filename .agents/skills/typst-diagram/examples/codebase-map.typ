// Example: codebase map showing raw inputs, parsers, pure core, I/O adapters,
// external systems, module-local errors, and shared error types.
// Build: typst compile codebase-map.typ

#import "diagram.typ": *

#show: setup.with(title: "Codebase map", width: 36cm)

#page-title[Codebase map: modules, boundaries, functions, and errors]

#align(center, canvas(length: 1cm, {
  import draw: *

  // ── Column 1: Raw inputs ────────────────────────────────
  region((0, -0.5), (4.6, -12.6), slate, dash: "dashed")
  region-title((0.32, -0.75), slate, "lu-globe", "Raw inputs")

  card((0.35, -1.75), (4.25, -3.3), slate, "CLI argv", icon: "lu-terminal", note: "Raw flags and URL")
  card((0.35, -4.15), (4.25, -5.7), slate, "config.json + env", icon: "lu-file-json", note: "API keys and defaults")
  card((0.35, -6.55), (4.25, -8.1), slate, "disk cache.json", icon: "lu-hard-drive", note: "Saved JSON from prior run")
  card((0.35, -9.05), (4.25, -10.5), slate, "Deepgram JSON", icon: "lu-globe", note: "Raw transcript response")
  card((0.35, -10.85), (4.25, -12.25), slate, "OpenAI JSON", icon: "lu-globe", note: "Raw vision response")

  // ── Boundary 1: Parse & validate ────────────────────────
  boundary-line((5.75, -0.5), (5.75, -12.6), amber, title: "Boundary: parse once")

  // ── Column 2: Parsers ───────────────────────────────────
  region((6.9, -0.5), (13.3, -12.6), amber)
  region-title((7.22, -0.75), amber, "lu-shield-check", "Parsers")

  code-card(
    (7.25, -1.7), (12.95, -4.0), amber, "cli.ts",
    "parseCli(argv) -> Result<CliCmd>",
    tag: ("parser", amber),
    errors: "ArgProblem[]",
    code-size: 5.8pt,
  )

  code-card(
    (7.25, -4.35), (12.95, -6.65), amber, "config.ts",
    "loadConfig(path) -> Result<Config>\nrequireAuth(cfg, vis) -> Result<RunAuth>",
    tag: ("parser", amber),
    errors: "MissingKeys | ConfigInvalid",
    code-size: 5.7pt,
  )

  code-card(
    (7.25, -7.0), (12.95, -9.15), amber, "cache.ts (read)",
    "parseCache(raw) -> Result<CacheDoc>",
    tag: ("parser", amber),
    errors: "CorruptCacheJson",
    code-size: 5.8pt,
  )

  code-card(
    (7.25, -9.5), (12.95, -12.25), amber, "schemas.ts",
    "parseDeepgram(raw) -> Result<Transcript>\nparseOpenAi(raw) -> Result<VisualNote[]>",
    tag: ("zod", amber),
    errors: "InvalidApiPayload",
    code-size: 5.6pt,
  )

  // Raw inputs -> Parsers
  arrow((4.25, -2.52), (7.25, -2.52), c: slate)
  edge-lbl((5.75, -2.08), "parses", code: "string[]", c: slate)

  arrow((4.25, -4.92), (7.25, -4.92), c: slate)
  edge-lbl((5.75, -4.48), "parses", code: "unknown", c: slate)

  arrow((4.25, -7.32), (7.25, -7.32), c: slate)
  edge-lbl((5.75, -6.88), "parses", code: "unknown", c: slate)

  arrow((4.25, -9.8), (7.25, -9.8), c: slate)
  edge-lbl((5.75, -9.38), "validates", code: "unknown", c: slate)

  arrow((4.25, -11.55), (7.25, -11.55), c: slate)
  edge-lbl((5.75, -11.12), "validates", code: "unknown", c: slate)

  // ── Column 3: Pure core (no direct external I/O) ────────
  region((14.9, -0.5), (20.9, -10.4), teal)
  region-title((15.22, -0.75), teal, "lu-cpu", "Pure core", tag: ("no I/O", teal))

  code-card(
    (15.25, -1.7), (20.55, -4.45), teal, "types.ts",
    "type RunAuth =\n  | { mode: \"audio\", dgKey }\n  | { mode: \"visuals\", dgKey, aiKey }\ntype Transcript = { cues: Cue[] }\ntype VisualNote = { atSec, text }",
    tag: ("types", teal),
    code-size: 5.5pt,
  )

  code-card(
    (15.25, -4.95), (20.55, -7.3), teal, "pipeline.ts",
    "planRun(cmd, auth) -> RunPlan\nbuildWindows(cues) -> Window[]",
    tag: ("pure", teal),
    code-size: 5.7pt,
  )

  code-card(
    (15.25, -7.8), (20.55, -10.05), teal, "format.ts",
    "mergeNotes(t, notes) -> Doc\nrenderMarkdown(doc) -> string",
    tag: ("pure", teal),
    code-size: 5.7pt,
  )

  // Parsers -> Pure core
  arrow((12.95, -2.85), (14.1, -2.85), (14.1, -5.6), (15.25, -5.6), c: teal)
  edge-lbl((14.1, -4.15), "returns", code: "CliCmd", c: teal)

  arrow((12.95, -5.3), (13.7, -5.3), (13.7, -6.3), (15.25, -6.3), c: teal)
  edge-lbl((14.1, -6.3), "returns", code: "RunAuth", c: teal)

  arrow((12.95, -8.1), (15.25, -8.1), c: teal)
  edge-lbl((14.1, -7.68), "returns", code: "CacheDoc", c: teal)

  arrow((12.95, -10.8), (14.1, -10.8), (14.1, -9.2), (15.25, -9.2), c: teal)
  edge-lbl((14.1, -10.05), "returns", code: "Transcript", c: teal)

  arrow((17.9, -4.45), (17.9, -4.95), c: teal)
  arrow((17.9, -7.3), (17.9, -7.8), c: teal)

  // Bug crash path with explicit trigger
  card((14.9, -11.35), (20.9, -12.6), crimson, "Uncaught crash (exit 1)", icon: "lu-ban", note: "Broken invariant; never caught")
  arrow((17.9, -10.05), (17.9, -11.35), c: crimson, w: 1.35pt)
  edge-lbl((17.9, -10.72), "if cues empty, throws", code: "AssertionError", c: crimson)

  // ── Boundary 2: Side effects ────────────────────────────
  boundary-line((22.05, -0.5), (22.05, -12.6), indigo, title: "Boundary: side effects")

  // ── Column 4: I/O adapters and external systems ─────────
  region((23.15, -0.5), (32.8, -12.6), indigo)
  region-title((23.48, -0.75), indigo, "lu-zap", "I/O adapters & external systems")

  code-card((23.5, -1.7), (28.1, -3.7), indigo, "transcribe.ts", "postAudio(url, dgKey)\n// retries 3x", tag: ("I/O", indigo), code-size: 5.6pt)
  card((28.85, -1.8), (32.45, -3.6), indigo, "Deepgram API", icon: "lu-zap", note: "POST audio")
  arrow((28.1, -2.7), (28.85, -2.7), c: indigo)

  code-card((23.5, -4.2), (28.1, -6.2), indigo, "visuals.ts", "analyzeFrames(aiKey)\n// retries 3x", tag: ("I/O", indigo), code-size: 5.6pt)
  card((28.85, -4.3), (32.45, -6.1), indigo, "OpenAI API", icon: "lu-zap", note: "POST frames")
  arrow((28.1, -5.2), (28.85, -5.2), c: indigo)

  code-card((23.5, -6.7), (28.1, -8.7), indigo, "cache.ts (write)", "writeCache(id, doc)\n// temp + rename", tag: ("I/O", indigo), code-size: 5.6pt)
  card((28.85, -6.8), (32.45, -8.6), indigo, "cache.json", icon: "lu-hard-drive", note: "Atomic swap")
  arrow((28.1, -7.7), (28.85, -7.7), c: indigo)

  code-card((23.5, -9.2), (28.1, -11.2), indigo, "output.ts", "writeDoc(md, dest)\n// stdout or file", tag: ("I/O", indigo), code-size: 5.6pt)
  card((28.85, -9.3), (32.45, -11.1), indigo, "stdout / -o file", icon: "lu-terminal", note: "Final output")
  arrow((28.1, -10.2), (28.85, -10.2), c: indigo)

  // Pure core -> I/O adapters
  arrow((20.55, -5.6), (21.35, -5.6), (21.35, -2.7), (23.5, -2.7), c: indigo)
  edge-lbl((22.05, -2.25), "passes", code: "dgKey", c: indigo)

  arrow((20.55, -6.2), (21.55, -6.2), (21.55, -5.2), (23.5, -5.2), c: indigo)
  edge-lbl((22.05, -4.75), "passes", code: "aiKey", c: indigo)

  arrow((20.55, -6.8), (21.55, -6.8), (21.55, -7.7), (23.5, -7.7), c: indigo)
  edge-lbl((22.05, -7.25), "passes", code: "Transcript", c: indigo)

  arrow((20.55, -9.0), (21.55, -9.0), (21.55, -10.2), (23.5, -10.2), c: indigo)
  edge-lbl((22.05, -9.75), "writes", code: "markdown", c: indigo)

  // ── Bottom band: Shared error types across multiple modules ──
  region((0, -13.9), (32.8, -17.35), crimson, dash: "dashed")
  region-title((0.4, -14.12), crimson, "lu-triangle-alert", "Shared errors")

  code-card(
    (0.45, -15.05), (9.8, -16.95), crimson, "NetworkError",
    "service: \"deepgram\" | \"openai\"\nstatus: number | \"timeout\"",
    tag: ("shared", crimson),
    code-size: 5.9pt,
  )

  code-card(
    (11.1, -15.05), (20.4, -16.95), crimson, "DiskIoError",
    "path: string\nop: \"read\" | \"write\" | \"rename\"",
    tag: ("shared", crimson),
    code-size: 5.9pt,
  )

  card(
    (22.2, -15.05), (32.35, -16.95), crimson, "main.ts: formatError() and exit",
    icon: "lu-terminal",
    tag: ("handles all", crimson),
    note: "Maps module-local and shared errors to stderr message and exit code 2",
  )

  line((28.1, -3.25), (28.48, -3.25), (28.48, -13.15), stroke: (paint: crimson, thickness: 0.95pt, dash: "dashed"))
  line((28.1, -5.75), (28.48, -5.75), stroke: (paint: crimson, thickness: 0.95pt, dash: "dashed"))
  junction((28.48, -5.75), crimson)
  arrow((28.48, -13.15), (6.5, -13.15), (6.5, -15.05), c: crimson, dash: "dashed")
  edge-lbl((25.2, -13.15), "transcribe.ts + visuals.ts", c: crimson)

  line((7.25, -6.15), (7.05, -6.15), (7.05, -13.48), stroke: (paint: crimson, thickness: 0.95pt, dash: "dashed"))
  line((7.25, -8.65), (7.05, -8.65), stroke: (paint: crimson, thickness: 0.95pt, dash: "dashed"))
  junction((7.05, -8.65), crimson)
  arrow((7.05, -13.48), (15.75, -13.48), (15.75, -15.05), c: crimson, dash: "dashed")
  edge-lbl((11.4, -13.48), "config.ts + cache.ts", c: crimson)

  arrow((9.8, -16.0), (10.45, -16.0), (10.45, -17.18), (27.25, -17.18), (27.25, -16.95), c: crimson, dash: "dashed")
  arrow((20.4, -16.0), (22.2, -16.0), c: crimson, dash: "dashed")
}))
