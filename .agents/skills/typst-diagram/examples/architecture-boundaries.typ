#import "diagram.typ": *
#show: setup.with(title: "Architecture across trust boundaries with sharded workers", width: 41cm)

#let loc = slate   // developer laptop / untrusted agent
#let gw  = indigo  // tunnel & policy gateway
#let cl  = teal    // sharded cluster workers
#let ext = amber   // third-party APIs holding secrets

#page-title[Agent tunnel and tool gateway across trust boundaries]

#align(center, canvas(length: 1cm, {
  import draw: *

  // Zones separated by radiant boundary lines
  region((0, 0), (8.2, -10.8), loc, dash: "dashed")
  region-title((0.4, -0.25), loc, "lu-terminal", "Local Machine")

  boundary-line((9.5, 0), (9.5, -10.8), indigo, title: "Boundary: Public Edge")

  region((10.8, 0), (26.2, -10.8), gw)
  region-title((11.2, -0.25), gw, "lu-shield-check", "Tunnel, Policy & Cluster")

  boundary-line((27.5, 0), (27.5, -10.8), crimson, title: "Boundary: Credentials")

  region((28.8, 0), (37.8, -10.8), ext)
  region-title((29.2, -0.25), ext, "lu-lock", "External Systems")

  // Local machine cards
  card(
    (0.6, -1.5), (7.6, -3.7), loc, "Coding Agent TUI",
    icon: "lu-terminal",
    note: "Untrusted model loop; holds zero API keys",
    tag: ("untrusted", slate),
  )
  card(
    (0.6, -5.0), (7.6, -7.2), loc, "Local Dev Server",
    icon: "lu-server",
    note: "App running on localhost during live dev",
  )
  card(
    (0.6, -8.3), (7.6, -10.1), loc, "Live Status Feed",
    icon: "lu-activity",
    note: "Receives streamed run events",
  )

  // Gateway & Sharded Cluster
  card(
    (11.5, -1.5), (18.4, -3.7), gw, "Policy Gateway",
    icon: "lu-shield-check",
    note: "Checks scope, rate limits, and tool allowlist",
    pad: 0.56,
  )
  card(
    (11.5, -5.0), (18.4, -7.2), gw, "SSH / TLS Tunnel",
    icon: "lu-globe",
    note: "Terminates HTTPS and forwards webhooks to laptop",
  )
  card(
    (11.5, -8.3), (18.4, -10.1), gw, "Credential Vault",
    icon: "lu-lock",
    note: "Injects scoped OAuth tokens at outbound edge",
  )

  // Sharded entities (stack-shadow + SHARDED BY entityId)
  stack-shadow((19.7, -1.7), (25.4, -4.3), cl, n: 2, d: 0.14)
  card(
    (19.7, -1.7), (25.4, -4.3), cl, "Session Actor",
    icon: "lu-cpu",
    note: "One durable mailbox per session; restarts on crash",
    tag: ("sharded by sessionId", cl),
  )

  stack-shadow((19.7, -5.8), (25.4, -8.4), cl, n: 2, d: 0.14)
  card(
    (19.7, -5.8), (25.4, -8.4), cl, "Tool Runner",
    icon: "lu-hammer",
    note: "Isolated sandbox workers (1..N auto-scaled)",
    tag: ("1..N workers", cl),
  )

  // External systems
  card(
    (29.5, -1.6), (37.2, -3.8), ext, "GitHub API",
    icon: "lu-git-branch",
    note: "Receives signed PR and issue calls",
  )
  card(
    (29.5, -4.9), (37.2, -7.1), ext, "Stripe Webhooks",
    icon: "lu-credit-card",
    note: "Posts signed events to public tunnel URL",
  )
  card(
    (29.5, -8.2), (37.2, -10.1), ext, "Postgres + S3",
    icon: "lu-database",
    note: "Durable session log and artifacts",
  )

  // Arrows across boundaries
  to-port((7.6, -2.6), (11.5, -2.6), t: ":443", c: gw)
  edge-lbl((9.5, -2.05), "MCP over", code: "HTTPS", c: gw)

  // Tunnel to local dev server
  to-port((11.5, -6.1), (7.6, -6.1), t: ":3000", c: gw, dash: "dashed")
  edge-lbl((9.5, -5.55), "forwards via", code: "SSH", c: gw)

  // Streamed status push back to local TUI (routed cleanly below tunnel, never through Vault)
  arrow((22.5, -4.3), (22.5, -5.8), c: cl)
  arrow((19.7, -3.3), (19.05, -3.3), (19.05, -7.75), (9.5, -7.75), (9.5, -9.2), (7.6, -9.2), c: cl, stream: true)
  edge-lbl((9.5, -9.2), "pushes", code: "SSE", c: cl)

  // Internal cluster routing & credential vault injection
  arrow((18.4, -2.6), (19.7, -2.6), c: gw)
  arrow((18.4, -9.2), (26.2, -9.2), (26.2, -2.7), (29.5, -2.7), c: crimson, dash: "dashed", head: false)

  // Outbound across Credentials boundary
  arrow((25.4, -2.7), (29.5, -2.7), c: ext)
  junction((26.2, -2.7), crimson)
  edge-lbl((27.5, -2.15), "attaches", code: "OAuth", c: crimson)

  bridged((29.5, -6.1), (27.5, -6.1), (27.5, -5.2), (18.4, -5.2), c: ext, bg: tint(gw))
  edge-lbl((27.5, -6.1), "posts", code: "webhook", c: ext)

  bridged((25.4, -7.1), (26.8, -7.1), (26.8, -9.15), (29.5, -9.15), c: cl, bg: tint(gw))
}))
