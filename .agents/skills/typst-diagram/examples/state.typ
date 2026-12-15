// Example: state diagram showing per-state payloads, plain-English transitions
// (`on`, `if`, `calls`, `adds`), external triggers, final states, and impossible transitions.
// Build: typst compile state.typ

#import "diagram.typ": *

#show: setup.with(title: "Order state diagram", width: 36cm)

#page-title[Order state diagram with external triggers and function I/O]

#align(center, canvas(length: 1cm, {
  import draw: *

  // Optional top band when transitions depend on external services or webhooks.
  region((0, 0), (32.8, -3.0), slate, dash: "dashed")
  region-title((0.4, -0.22), slate, "lu-globe", "External triggers and services (where events and new fields come from)")

  card((7.0, -1.0), (14.2, -2.65), indigo, "Checkout API + Inventory", icon: "lu-server", note: "POST /orders; Inventory reserves stock; Stripe creates intent")
  card((16.8, -1.0), (25.0, -2.65), teal, "Stripe Webhook + Charges API", icon: "lu-credit-card", note: "POST /webhooks/stripe; HMAC check; captureCharge returns receipt")
  card((26.4, -1.0), (32.4, -2.65), emerald, "Carrier Webhook", icon: "lu-globe", note: "carrier.shipped sends trackingNo")

  // Start dot -> Draft
  state-start((0.55, -6.8), c: indigo)
  arrow((0.73, -6.8), (1.6, -6.8), c: indigo)

  code-card(
    (1.6, -5.2), (7.4, -8.4), slate, "Draft",
    "orderId: OrderId\nitems: NonEmpty<Item>\n// no payment or receipt yet",
    tag: ("start", indigo),
  )

  code-card(
    (13.8, -5.2), (19.6, -8.4), amber, "PendingPayment",
    "orderId: OrderId\nintentId: IntentId\nexpiresAt: Instant\nattempts: 1 | 2 | 3",
  )

  code-card(
    (26.1, -5.2), (31.9, -8.4), teal, "Paid",
    "orderId: OrderId\nreceiptId: ReceiptId\npaidAt: Instant",
  )

  // Dotted lines linking external triggers down to the transitions they drive
  arrow((10.6, -2.65), (10.6, -4.45), c: indigo, dash: "dotted", w: 1.15pt)
  arrow((22.85, -2.65), (22.85, -4.45), c: teal, dash: "dotted", w: 1.15pt)
  arrow((32.4, -1.85), (32.7, -1.85), (32.7, -9.8), (32.15, -9.8), c: emerald, dash: "dotted", w: 1.15pt)

  // Draft -> PendingPayment
  arrow((7.4, -6.8), (13.8, -6.8), c: indigo)
  step-lbl(
    (10.6, -5.45),
    on: "POST /orders",
    when: "items.length > 0",
    calls: ("reserveStock(items)", "createIntent(orderId)"),
    returns: "{ intentId, expiresAt }",
    c: indigo,
    bg: paper,
  )

  // PendingPayment -> Paid
  arrow((19.6, -6.8), (26.1, -6.8), c: teal)
  step-lbl(
    (22.85, -5.55),
    on: "POST /webhooks/stripe",
    when: "verifySig(body, sig) == true",
    calls: "captureCharge(intentId)",
    returns: "{ receiptId, paidAt }",
    c: teal,
    bg: paper,
  )

  // Row 2: Refunded (final), Failed, Fulfilled (final)
  code-card(
    (1.6, -11.5), (7.4, -13.95), purple, "Refunded",
    "receiptId: ReceiptId\nrefundId: RefundId",
    tag: ("final, no exit", purple),
    final: true,
  )

  code-card(
    (13.8, -11.5), (19.6, -14.15), crimson, "Failed",
    "orderId: OrderId\nreason: DeclineReason\nattempts: 1 | 2 | 3",
  )

  code-card(
    (26.1, -11.5), (31.9, -13.95), emerald, "Fulfilled",
    "receiptId: ReceiptId\ntrackingNo: TrackingNo",
    tag: ("final, no exit", emerald),
    final: true,
  )

  // PendingPayment <-> Failed
  arrow((15.2, -8.4), (15.2, -11.5), c: crimson, dash: "dashed")
  step-lbl(
    (15.0, -9.95),
    on: "Stripe webhook.failed",
    calls: "releaseStock(orderId) -> void",
    c: crimson,
    at: "east",
    bg: paper,
  )

  arrow((18.2, -11.5), (18.2, -8.4), c: amber)
  step-lbl(
    (18.4, -9.95),
    on: "user clicks Retry",
    when: "attempts < 3",
    calls: "createIntent(id) -> { intentId }",
    c: amber,
    at: "west",
    bg: paper,
  )

  // Paid -> Fulfilled
  arrow((29.0, -8.4), (29.0, -11.4), c: emerald)
  step-lbl(
    (29.2, -9.85),
    on: "carrier.shipped",
    calls: "emailTracking(receiptId, trackingNo)",
    c: emerald,
    at: "west",
    bg: paper,
  )

  // Paid -> Refunded
  arrow((26.1, -7.8), (24.8, -7.8), (24.8, -15.4), (4.5, -15.4), (4.5, -14.05), c: purple, dash: "dashed")
  step-lbl(
    (14.5, -15.4),
    on: "POST /refund",
    when: "daysSince(paidAt) <= 30",
    calls: "refundCharge(receiptId) -> { refundId }",
    c: purple,
    bg: paper,
  )

  // Impossible transition: Draft -> Refunded
  arrow((4.5, -8.4), (4.5, -11.4), c: crimson, dash: "dotted", head: false)
  forbidden-x((4.5, -9.9), c: crimson, r: 0.16)
  lbl((4.85, -9.9), [
    #text(weight: "semibold")[cannot refund a Draft] \
    #text(size: 6.2pt)[no `receiptId` field exists]
  ], c: crimson, at: "west", bg: paper)
}))
