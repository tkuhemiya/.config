#import "diagram.typ": *
#show: setup.with(title: "Reactive invalidation blast radius", width: 41cm)

#let src  = indigo  // mutation source
#let mid  = amber   // re-run / invalidated
#let hit  = emerald // stayed cached
#let bail = crimson // bails out / over-invalidates

#page-title[Reactive invalidation: what re-runs when orders.status updates]

#align(center, canvas(length: 1cm, {
  import draw: *

  // 4 hop columns left to right
  region((0, 0), (8.2, -10.8), src)
  region-title((0.4, -0.25), src, "lu-database", "1. The Write")

  region((9.1, 0), (18.4, -10.8), slate)
  region-title((9.5, -0.25), slate, "lu-layers", "2. Indexes (1 hop)")

  region((19.3, 0), (28.8, -10.8), slate)
  region-title((19.7, -0.25), slate, "lu-activity", "3. Live Queries (2 hops)")

  region((29.7, 0), (39.0, -10.8), slate)
  region-title((30.1, -0.25), slate, "lu-eye", "4. UI Components (3 hops)")

  // Column 1: Mutation
  code-card(
    (0.55, -2.5), (7.65, -7.2), src, "markOrderPaid()",
    "db.patch(orderId, {\n  status: \"paid\",\n  paidAt: Date.now()\n})",
    tag: ("mutation", src),
  )

  // Column 2: Indexes (1 hop)
  card(
    (9.65, -1.4), (17.85, -3.5), mid, "by_tenant_status",
    icon: "lu-database",
    note: "Key includes status; index range invalidated",
    tag: ("invalidated", mid),
  )
  card(
    (9.65, -4.5), (17.85, -6.6), hit, "by_customer_email",
    icon: "lu-circle-check",
    note: "Only indexes email; untouched by status patch",
    tag: ("cached", hit),
  )
  card(
    (9.65, -7.6), (17.85, -9.9), bail, "Full table scan",
    icon: "lu-triangle-alert",
    note: "No index on admin search; watches every row",
    tag: ("bails out", bail),
  )

  // Column 3: Live Queries (2 hops)
  card(
    (19.85, -1.4), (28.25, -3.5), mid, "useOpenOrders(tenant)",
    icon: "lu-refresh-cw",
    note: "Subscribed to by_tenant_status; pushes new list",
    tag: ("re-runs", mid),
  )
  card(
    (19.85, -4.5), (28.25, -6.6), hit, "useCustomerProfile()",
    icon: "lu-circle-check",
    note: "Reads by_customer_email; zero DB work",
    tag: ("cached", hit),
  )
  card(
    (19.85, -7.6), (28.25, -9.9), bail, "useAdminSearch()",
    icon: "lu-flame",
    note: "Re-runs on every order patch across all tenants",
    tag: ("re-runs all", bail),
  )

  // Column 4: UI Components (3 hops)
  card(
    (30.25, -1.4), (38.45, -3.5), mid, "<OrderQueue />",
    icon: "lu-eye",
    note: "Re-renders only changed row; sibling rows stay cached",
    tag: ("re-runs", mid),
  )
  card(
    (30.25, -4.5), (38.45, -6.6), hit, "<SidebarNav />",
    icon: "lu-circle-check",
    note: "Compiler memo slot $[0] hits; skipped completely",
    tag: ("cached", hit),
  )
  card(
    (30.25, -7.6), (38.45, -9.9), bail, "<AdminTable />",
    icon: "lu-ban",
    note: "New array ref + inline sort() defeats memoization",
    tag: ("bails out", bail),
  )

  // Arrows hop 1 -> 2
  arrow((7.65, -4.1), (8.6, -4.1), (8.6, -2.45), (9.65, -2.45), c: mid)
  arrow((7.65, -5.5), (9.65, -5.5), c: hit, dash: "dashed")
  arrow((7.65, -6.2), (8.6, -6.2), (8.6, -8.75), (9.65, -8.75), c: bail)

  // Arrows hop 2 -> 3
  arrow((17.85, -2.45), (19.85, -2.45), c: mid, stream: true)
  arrow((17.85, -5.55), (19.85, -5.55), c: hit, dash: "dashed")
  arrow((17.85, -8.75), (19.85, -8.75), c: bail, stream: true)

  // Arrows hop 3 -> 4
  arrow((28.25, -2.45), (30.25, -2.45), c: mid, stream: true)
  arrow((28.25, -5.55), (30.25, -5.55), c: hit, dash: "dashed")
  arrow((28.25, -8.75), (30.25, -8.75), c: bail, stream: true)

  // Bottom callouts
  callout(
    (0, -11.4), (18.4, -12.65), hit, "Why middle path stays cached",
    "Profile reads by_customer_email, and <SidebarNav /> memo slot $[0] sees unchanged props.",
    icon: "lu-circle-check",
  )
  callout(
    (19.3, -11.4), (39.0, -12.65), bail, "Fix before shipping",
    "Add an index on admin search (by_tenant_updatedAt) and move sort() out of render.",
    icon: "lu-triangle-alert",
  )
}))
