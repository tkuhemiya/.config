#import "diagram.typ": *
#show: setup.with(title: "Concurrency and latency timeline", width: 35cm)

#page-title[Concurrent chat turn: fiber race, interruption, and streaming TTFT]

#panel(indigo, "Execution timeline across fibers, parallel tools, and background persistence", {
  timeline(
    (
      (
        title: "HTTP Request",
        role: "main fiber",
        icon: "lu-globe",
        c: indigo,
        segs: (
          (t0: 0, t1: 30, label: "auth", c: indigo),
          (t0: 180, t1: 495, label: "streams SSE tokens to browser", dur: "315ms", c: indigo, kind: "stream", done: true),
        ),
      ),
      (
        title: "Primary LLM Fiber",
        role: "raced provider A",
        icon: "lu-zap",
        c: teal,
        segs: (
          (t0: 30, t1: 180, label: "connect + prompt", dur: "150ms", c: teal),
          (t0: 180, t1: 300, label: "streams tokens", dur: "120ms", c: teal, kind: "stream"),
          (t0: 300, t1: 405, label: "waiting on tools", dur: "105ms", c: teal, kind: "wait"),
          (t0: 405, t1: 485, label: "final tokens", dur: "80ms", c: teal, kind: "stream", done: true),
        ),
      ),
      (
        title: "Fallback LLM Fiber",
        role: "raced provider B",
        icon: "lu-refresh-cw",
        c: amber,
        segs: (
          (t0: 30, t1: 95, label: "stagger", dur: "65ms", c: amber, kind: "wait"),
          (t0: 95, t1: 180, label: "connect", dur: "85ms", c: amber, interrupted: true, has-cleanup: true),
          (t0: 180, t1: 210, label: "finalizer: abort socket", dur: "30ms", c: crimson, kind: "cleanup"),
        ),
      ),
      (
        title: "Tool: read_file",
        role: "parallel child fiber",
        icon: "lu-file-code",
        c: purple,
        segs: (
          (t0: 300, t1: 365, label: "read auth.ts", dur: "65ms", c: purple, done: true),
        ),
      ),
      (
        title: "Tool: grep",
        role: "parallel child fiber",
        icon: "lu-terminal",
        c: purple,
        segs: (
          (t0: 300, t1: 405, label: "search token callers", dur: "105ms", c: purple, done: true),
        ),
      ),
      (
        title: "DB Audit Write",
        role: "off critical path",
        icon: "lu-database",
        c: slate,
        segs: (
          (t0: 485, t1: 545, label: "insert usage", dur: "60ms", c: slate, kind: "wait", done: true),
        ),
      ),
    ),
    560,
    unit: "ms",
    ticks: (0, 100, 200, 300, 400, 500),
    minor-step: 25,
    links: (
      (from: 0, to: (1, 2), t: 30, c: indigo, tick: true),
      (from: 1, to: 0, t: 180, c: emerald, tick: true),
      (from: 1, to: 2, t: 180, c: crimson, dash: "dashed"),
      (from: 1, to: (3, 4), t: 300, c: purple),
      (from: 4, to: 1, t: 405, c: purple, dash: "dashed"),
      (from: 1, to: 5, t: 485, c: slate, dash: "dashed"),
    ),
    markers: (
      (t: 180, label: "180ms TTFT + race winner", c: emerald, pos: "top"),
      (t: 495, label: "495ms browser stream closed", c: indigo, pos: "bottom"),
    ),
    w: 25.0,
    label-w: 5.5,
    lane-h: 1.38,
  )
})
