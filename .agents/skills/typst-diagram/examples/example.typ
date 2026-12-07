// Example: a small web service, drawn with diagram.typ.
// Build: typst compile example.typ

#import "diagram.typ": *

#show: setup.with(title: "Shop architecture", width: 30cm)

#let edge = indigo // request path
#let app = teal    // application
#let data = amber  // state
#let obs = purple  // observability
#let ext = slate   // outside

// ═════════════════════════ PAGE 1 — SYSTEM OVERVIEW ═════════════════════════
#page-title[System overview]

#align(center, canvas(length: 1cm, {
  import draw: *

  // ── outside ──────────────────────────────────────────────
  card((0, 0), (6, -1.25), ext, "Shoppers", icon: "lu-user", note: "browser · mobile")
  card((7, 0), (13, -1.25), ext, "Admins", icon: "lu-user", note: "back office")
  for (x, l) in ((3, "HTTPS"), (10, "HTTPS + SSO")) {
    line((x, -1.25), (x, -2.05), stroke: 1.05pt + ext)
    lbl((x + 0.12, -1.65), l, c: ext, at: "west", bg: paper)
  }
  line((3, -2.05), (10, -2.05), stroke: 1.05pt + ext)
  junction((6.5, -2.05), ext)

  // ── cluster ──────────────────────────────────────────────
  region((0, -2.6), (17.6, -12.4), app)
  region-title((0.6, -2.78), app, "kubernetes", "Cluster")

  card((0.6, -3.5), (17, -4.4), edge, "Ingress", icon: "envoy", note: "Envoy · TLS termination")
  to-port((6.5, -2.05), (6.5, -3.5), t: ":443", c: ext)

  stack-shadow((0.6, -5.5), (8, -7.1), app)
  card((0.6, -5.5), (8, -7.1), app, "web", icon: "lu-globe", note: "SSR frontend · 3 replicas")
  card((9.6, -5.5), (17, -7.1), app, "api", icon: "lu-server", note: "REST · JWT authn")
  to-port((4.3, -4.4), (4.3, -5.5), t: ":3000", c: edge)
  to-port((13.3, -4.4), (13.3, -5.5), t: ":8080", c: edge)
  lbl((13.45, -4.95), text(font: mono, size: 6.1pt)[/api/\*], c: edge, at: "west", bg: tint(app))
  arrow((8, -6.3), (9.6, -6.3), c: app)
  lbl((8.8, -5.98), [REST], c: app, bg: tint(app))

  card((9.6, -8.2), (17, -9.6), app, "worker", icon: "lu-cog", note: "emails · invoices", opt: true)
  arrow((13.3, -7.1), (13.3, -8.2), c: app, dash: "dashed")
  lbl((13.45, -7.65), [enqueue], c: app, at: "west", bg: tint(app))

  // resources in the namespace
  rect((0.6, -8.2), (8, -11.4), radius: 0.16, fill: white, stroke: 0.9pt + app)
  content((0.85, -8.6), anchor: "west", text(size: 9pt, weight: "bold", fill: app.darken(35%))[Namespace `shop`])
  for (x, i, cap) in ((1.9, "k8s-deploy", "Deployment"), (4.3, "k8s-svc", "Service"), (6.7, "k8s-secret", "Secret")) {
    content((x, -10.05), ic-cap(i, cap, h: 20pt))
  }

  // ── data ─────────────────────────────────────────────────
  region((18.4, -2.6), (28, -12.4), data)
  region-title((19, -2.78), data, "lu-database", "Data")
  card((19, -5.5), (27.4, -7.1), data, "PostgreSQL", icon: "si-postgresql", note: "orders · users")
  card((19, -8.2), (27.4, -9.6), data, "Redis", icon: "si-redis", note: "sessions · job queue")
  to-port((17, -6.6), (19, -6.6), t: ":5432", c: data)
  to-port((17, -9.1), (19, -9.1), t: ":6379", c: data)
  // the api also reaches redis: route around the worker, hop the postgres line
  arrow((17, -5.85), (17.8, -5.85), (17.8, -8.6), (19, -8.6), c: data, w: 0.9pt)
  junction((17.8, -6.6), data)

  // ── observability ────────────────────────────────────────
  card((19, -10.5), (27.4, -11.9), obs, "Prometheus", icon: "prometheus", note: "scrapes /metrics")
  let tel = (paint: obs, thickness: 1.4pt, dash: "dotted")
  line((4.3, -11.4), (4.3, -12.9), (23.2, -12.9), stroke: tel)
  arrow((23.2, -12.9), (23.2, -11.9), c: obs, dash: "dotted", w: 1.4pt)
  lbl((13.5, -12.9), text(weight: "semibold")[metrics · traces], c: obs, bg: paper)
}))

// ═════════════════════════ PAGE 2 — PIPELINE + REQUEST PATH ═════════════════
#pagebreak()
#page-title[From commit to checkout]

#align(center, canvas(length: 1cm, {
  import draw: *
  // chevrons are 5.3 wide with 0.12 gaps: each bracket spans whole chevrons
  bracket(0.1, 16.2, 0.4, "CI", sky)
  bracket(16.4, 26.9, 0.4, "CD", teal)
  chevrons(0, 27, 0, (
    (sky, "lu-git-branch", "Commit"),
    (amber, "lu-hammer", "Build"),
    (pink, "lu-upload", "Push image"),
    (lime, "lu-lock", "Release"),
    (teal, "kubernetes", "Deploy"),
  ))
}))

#v(14pt)
#panel(edge, "A shopper places an order", seq(
  (
    ("browser", "lu-globe", ext),
    ("ingress", "envoy", edge),
    ("api", "lu-server", app),
    ("PostgreSQL", "si-postgresql", data),
    ("Redis", "si-redis", data),
  ),
  (
    (from: 0, to: 1, c: ext, label: [`POST /api/orders`]),
    (from: 1, to: 2, c: edge, label: [forward + JWT]),
    (note: true, span: (2, 2), c: app, label: [verify JWT · validate cart]),
    (from: 2, to: 3, c: app, label: [`INSERT` order]),
    (from: 3, to: 2, c: data, resp: true, label: [order id]),
    (from: 2, to: 4, c: app, label: [enqueue email]),
    (from: 2, to: 0, c: app, resp: true, label: [`201 Created`]),
  ),
  w: 25,
))
