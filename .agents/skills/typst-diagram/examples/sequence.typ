// Example: sequence diagram showing retries, success path, declined failure path,
// and an uncaught assertion crash.
// Build: typst compile sequence.typ

#import "diagram.typ": *

#show: setup.with(title: "Checkout charge sequence", width: 35cm)

#page-title[Checkout charge: retry, success, declined card, and bug crash]

#panel(indigo, "Complete request lifecycle across HTTP handler, service, and Stripe", seq(
  (
    ("HTTP Handler", "lu-globe", indigo, "outer edge"),
    ("OrderService", "lu-cpu", teal, "core logic"),
    ("PaymentClient", "lu-credit-card", amber, "Stripe adapter"),
    ("Stripe API", "lu-server", slate, "external"),
  ),
  (
    (from: 0, to: 1, c: indigo, label: [`placeOrder(validCmd)`]),
    (from: 1, to: 2, c: teal, label: [`charge(orderId, amount)`]),
    // Retry group (2..4)
    (from: 2, to: 3, c: amber, label: [`POST /v1/charges` with `Idempotency-Key`]),
    (from: 3, to: 2, err: true, label: [`503 Timeout`], tag: ("transient timeout", amber)),
    (note: true, span: (2, 2), c: amber, label: [wait with backoff and retry]),
    // Success path (5..7)
    (from: 3, to: 2, c: emerald, resp: true, label: [`200 OK { receiptId, paidAt }`]),
    (from: 2, to: 1, c: emerald, resp: true, label: [`Ok(Receipt)`], tag: ("saves Paid order", emerald)),
    (from: 1, to: 0, c: emerald, resp: true, label: [`Ok(PaidOrder)`], tag: ("returns HTTP 200", emerald)),
    // Failure path (8..10)
    (from: 3, to: 2, err: true, label: [`402 card_declined`], tag: ("maps to CardDeclined", amber)),
    (from: 2, to: 1, err: true, label: [`Err(CardDeclined)`], tag: ("passes error up unchanged", slate)),
    (from: 1, to: 0, err: true, label: [`Err(CardDeclined)`], tag: ("logs once, returns HTTP 402", emerald)),
    // Bug path (11..12)
    (note: true, span: (1, 1), c: crimson, label: [`assert(amount >= 0)` fails]),
    (from: 1, to: 0, die: true, label: [throws `AssertionError`], tag: ("uncaught crash, HTTP 500", crimson)),
  ),
  groups: (
    (from: 2, to: 4, span: (2, 3), label: "Retry up to 3x (safe to repeat)", c: amber),
    (from: 5, to: 7, span: (0, 3), label: "Success path: Stripe approves the charge", c: emerald),
    (from: 8, to: 10, span: (0, 3), label: "Failure path: Stripe declines the card", c: crimson),
    (from: 11, to: 12, span: (0, 1), label: "Bug path: broken invariant crashes request", c: crimson, dash: none),
  ),
  w: 31.6,
  dy: 1.1,
))
