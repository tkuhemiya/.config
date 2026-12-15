// Example: multi-hop blast radius tracing a change outward through direct callers,
// shared files, timing paths, and downstream consequences.
// Build: typst compile blast-radius.typ

#import "diagram.typ": *

#show: setup.with(title: "Blast radius", width: 36cm)

#page-title[Blast radius of rewriting cache.json on write]

#align(center, canvas(length: 1cm, {
  import draw: *

  // Column 1: The Change
  region((0, -0.4), (6.5, -9.8), crimson)
  region-title((0.35, -0.65), crimson, "lu-flame", "1. The change")

  card(
    (0.38, -3.55), (6.12, -6.95), crimson, "cache.ts:48 (evictStale)",
    icon: "lu-flame",
    note: "Deletes expired entries inside writeCache() and rewrites cache.json in place.",
    stroke-w: 1.35pt,
  )

  // Column 2: Direct Impact (1 hop)
  region((8.1, -0.4), (15.7, -9.8), sky)
  region-title((8.45, -0.65), sky, "lu-file-code", "2. Direct (1 hop)")

  card((8.48, -1.6), (15.32, -3.3), emerald, "lookupCache()", icon: "lu-circle-check", tag: ("safe", emerald), note: "cache.ts:19 handles missing keys. Tested.")
  card((8.48, -3.7), (15.32, -5.4), emerald, "warmCache()", icon: "lu-circle-check", tag: ("safe", emerald), note: "pipeline.ts:91 only caller. Read source.")
  card((8.48, -5.8), (15.32, -7.5), amber, "cache.json on disk", icon: "lu-file-json", tag: ("shared file", amber), note: "Rewritten in place on every write.")
  card((8.48, -7.9), (15.32, -9.5), amber, "SIGINT handler", icon: "lu-clock", tag: ("timing risk", amber), note: "Flushes in microtask on Ctrl-C.")

  // Column 3: Indirect Impact (2 hops)
  region((17.4, -0.4), (24.8, -9.8), amber, dash: "dashed")
  region-title((17.75, -0.65), amber, "lu-triangle-alert", "3. Indirect (2 hops)")

  card((17.78, -1.6), (24.42, -3.3), emerald, "Hit-rate metric", icon: "lu-activity", tag: ("safe", emerald), note: "Walked code: no double-counted misses.")
  card((17.78, -5.8), (24.42, -7.5), crimson, "Older CLI binary", icon: "lu-triangle-alert", tag: ("breaks", crimson), note: "Crashes when cache.json omits field.")
  card((17.78, -7.9), (24.42, -9.5), amber, "Corrupted cache.json", icon: "lu-clock", tag: ("untested", amber), note: "Ctrl-C mid-write may truncate JSON.")

  // Column 4: Downstream Consequence (3 hops)
  region((26.5, -0.4), (32.8, -9.8), crimson, dash: "dashed")
  region-title((26.85, -0.65), crimson, "lu-ban", "4. Downstream (3 hops)")

  card((26.88, -5.8), (32.42, -7.5), crimson, "Nightly CI job", icon: "lu-ban", tag: ("fails", crimson), note: "Runs pinned older CLI against shared cache volume.")
  card((26.88, -7.9), (32.42, -9.5), amber, "Next CLI run", icon: "lu-triangle-alert", tag: ("fails parse", amber), note: "Fails startup until user deletes cache.json.")

  // Arrows Col 1 -> Col 2
  arrow((6.12, -4.4), (7.3, -4.4), (7.3, -2.45), (8.48, -2.45), c: sky)
  arrow((6.12, -4.95), (7.3, -4.95), (7.3, -4.55), (8.48, -4.55), c: sky)
  arrow((6.12, -5.5), (7.3, -5.5), (7.3, -6.65), (8.48, -6.65), c: amber, dash: "dashed")
  arrow((6.12, -6.1), (7.0, -6.1), (7.0, -8.7), (8.48, -8.7), c: amber, dash: "dashed")
  lbl((7.3, -1.95), [callers], c: sky, bg: paper)
  lbl((7.25, -7.45), [file & exit], c: amber, bg: paper)

  // Arrows Col 2 -> Col 3
  arrow((15.32, -2.45), (17.78, -2.45), c: emerald)
  lbl((16.55, -2.05), [counter], c: emerald, bg: paper)

  arrow((15.32, -6.65), (17.78, -6.65), c: crimson, dash: "dashed", w: 1.3pt)
  lbl((16.55, -6.22), [reads file], c: crimson, bg: paper)

  arrow((15.32, -8.7), (17.78, -8.7), c: amber, dash: "dashed")
  lbl((16.55, -8.28), [mid-write], c: amber, bg: paper)

  // Arrows Col 3 -> Col 4
  arrow((24.42, -6.65), (26.88, -6.65), c: crimson, dash: "dashed", w: 1.3pt)
  lbl((25.65, -6.22), [shared vol], c: crimson, bg: paper)

  arrow((24.42, -8.7), (26.88, -8.7), c: amber, dash: "dashed")
  lbl((25.65, -8.28), [next read], c: amber, bg: paper)

  // Bottom takeaways
  callout((0, -10.5), (15.7, -11.7), emerald, "Why callers are safe", "evictStale() only drops keys where expiresAt < now, confirmed by running a repro script against cache.ts.", icon: "lu-shield-check")
  callout((16.4, -10.5), (32.8, -11.7), crimson, "Fix before merging", "Version cache.json and write via atomic rename (stops hops 2 and 3), and test Ctrl-C mid-write.", icon: "lu-triangle-alert")
}))
