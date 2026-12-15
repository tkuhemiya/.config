#import "diagram.typ": *
#show: setup.with(title: "Agent turn sequence with streaming, loop, parallel tools, and timing", width: 37cm)

#page-title[Coding agent turn: streaming LLM, parallel tools, error recovery, and timing]

#panel(indigo, "Single user prompt across TUI, agent loop, LLM provider, and local tools", {
  seq(
    (
      ("TUI / Client", "lu-terminal", indigo, "user prompt"),
      ("Agent Loop", "lu-cpu", teal, "core orchestrator"),
      ("LLM Provider", "lu-zap", amber, "streaming API"),
      ("Tools", "lu-hammer", purple, "read / grep / bash"),
    ),
    (
      (from: 0, to: 1, label: [submit prompt + active files], c: indigo, time: "+0ms"),
      (from: 1, to: 2, label: [`POST /messages` (system + 4 tool schemas)], c: teal, time: "+18ms"),
      (from: 2, to: 1, label: [streams SSE tokens + 2 tool calls], c: amber, resp: true, stream: true, tag: ("ttft", emerald), time: "+180ms TTFT", time-c: emerald),
      (from: 1, to: 0, label: [streams assistant text to TUI], c: teal, resp: true, stream: true, time: "+185ms"),
      (from: 1, to: 3, label: [`read_file("src/auth.ts")`], c: purple, time: "+260ms"),
      (from: 1, to: 3, label: [`grep("verifyToken", "src/")`], c: purple, time: "+260ms"),
      (from: 3, to: 1, label: [both tool results returned], c: purple, resp: true, tag: ("joined", purple), time: "+355ms"),
      (from: 1, to: 3, label: [`bash("bun test")`], c: purple, time: "+365ms"),
      (from: 3, to: 1, label: [exit 1: `auth.test.ts` failed], c: crimson, err: true, tag: ("fed back to model", amber), time: "+1.1s"),
      (from: 1, to: 2, label: [next turn with tool results + stderr], c: teal, time: "+1.12s"),
      (from: 2, to: 1, label: [streams fix (`stop == "end_turn"`)], c: emerald, resp: true, stream: true, time: "+1.34s"),
      (from: 1, to: 0, label: [streams final reply], c: emerald, resp: true, stream: true, tag: ("turn complete", emerald), time: "+1.68s done", time-c: emerald),
    ),
    groups: (
      (from: 1, to: 10, span: (1, 3), label: "Agent loop: repeat until stop == end_turn", c: indigo, dash: "dashed"),
      (from: 4, to: 6, span: (1, 3), label: "Parallel tool calls (run concurrently)", c: purple, dash: "dashed", inset: 0.28),
    ),
    w: 27.5,
    dy: 1.05,
  )
})
