# Review Log: transcribe — 2026-12-12

File reviewed: [src/cli.ts](/Users/themiya/Documents/Dev/Github/transcribe/src/cli.ts)

Purpose: Capture raw hand-review reactions, sort good instincts from subtle trade-offs, and distill candidate rules for `themiya-mode`.

---

## Comments & Engineering Takeaways

### 1. L40 — Vertical ternaries
- **Input:** "Lets make ternaries stack vertically pls. Add this in themiya-mode as nit picks file."
- **Verdict:** Added [nit-picks.md](/Users/themiya/.config/.agents/skills/themiya-mode/nit-picks.md) and linked it from [SKILL.md](/Users/themiya/.config/.agents/skills/themiya-mode/SKILL.md).
- **Note:** Line 40–41 is a single-line union type (`ParsedArgs`), while inline ternaries appear at L83–85 and L218. Stacking multi-branch ternaries vertically keeps each branch scannable; never nest them.

### 2. L43 — `ArgProblem` tagged union + `describeArgProblem`
- **Input:** "Feel like the problem description could have gone in the data value right? We would not even have the need for this function."
- **Verdict:** Right instinct for this scope; worth refining `errors.md`.
- **Why it happened:** `errors.md` requires tagged unions over message strings. That pays off when callers branch on variants (retry, HTTP status mapping, telemetry). Here, nothing branches on `UnknownOption` vs `BadMaxFrames` except tests and one ugly `MissingUrl` check — every variant only prints a string to `stderr`.
- **Takeaway:** Use a tagged union when callers branch on variants. When errors are only formatted for a human at the edge, a plain message list avoids a 7-variant union + switch.

### 3. L75 — Redundant JSDoc on `parseArgs`
- **Input:** `/** Parse argv. Help and version win; otherwise every problem is collected and returned together. */` — "this can be derived from the code pls remove."
- **Verdict:** 100% right. Already violates `code.md` ("Never describe what the code does"). The signature and body already say this.

### 4. L76 — `parseArgs` is too complex
- **Input:** "This function is way too complex than it needs to be, I'm not even gonna read it. Are we parsing the input down into a data structure we care about at the start and referring to that data structure going forward, or parsing strings again and again?"
- **Verdict:** Spot-on instinct — two real lessons:
  1. **Use the standard library first:** Node/Bun already ship `node:util`'s `parseArgs`. Hand-rolling a 65-line stateful loop with 3 nested closures mutating `i`, `url`, `options`, and `problems` is unnecessary complexity.
  2. **Parse, don't validate:** Split raw tokenization (`argv` → `{ flags, positionals }`) from domain validation (`{ flags, positionals }` → `CliOptions`). Smaller, flatter, and readable in 10 seconds.

### 5. L144 — `readUrlFromStdin` TTY prompt is over-engineered
- **Input:** "Again way too complex for what it actually does. Imagine the URL comes in wrapped in `""`. No need to react to a TTY or an input box after `tx`."
- **Verdict:** 100% right — classic YAGNI / over-engineering. Adding `node:readline/promises` + TTY branching + `try/catch/finally` solved a prompt flow nobody asked for. Quote the URL (or use `alias tx='noglob tx'` in `~/.zshrc`), or at most read non-TTY piped stdin in 2 lines.

### 6. L162 — `if (!parsed.ok && parsed.error.length === 1 && parsed.error[0].kind === "MissingUrl")`
- **Input:** "Can it ever be ok and err len > 0? Wtf kinda state is this?"
- **Verdict:** Two separate things here:
  - **Type nuance:** It *cannot* be `ok: true` with an error. `Result<T, E>` is `{ ok: true; value: T } | { ok: false; error: E }`, so `!parsed.ok` narrows the type so `.error` exists.
  - **Code smell (your gut was right):** Peeking inside an error array (`error.length === 1 && error[0].kind === "MissingUrl"`) to trigger fallback control flow in `main()` is a leaky abstraction.

### 7. L163, L165, L169, L170 — Parsing logic leaking into `main()`
- **Input:**
  - L163 (`readUrlFromStdin`): "Someone would think `parseArgs` does this."
  - L165 (`cleaned = entered.replace(...)`): "Someone would think `readURL` would give a proper URL for us to work with. This whole thing is a mess."
  - L169 (`if (!parsed.ok)` a second time): "We checked this at the top so why would this fail again? We need to expose a very thin interface and hide complexity behind that interface."
  - L170 (`parsed.error.map(...)`): "So many lines dedicated to parsing in `main`."
- **Verdict:** 10/10 senior-level architectural instinct.
  - `main()` parsed `argv`, inspected errors, fetched stdin, cleaned quotes with an inline regex, and called `parseArgs` a *second time*.
  - **Core principle (Deep Modules / Single Boundary Parse):** Parse once behind one thin interface (`parseCli(argv)` → final `Result`), never return half-cleaned strings that force the caller to strip quotes and re-parse.

### 8. L176 — Put handler functions inside `ParsedArgs` vs `switch (parsed.value.kind)`
- **Input:** "We're creating a data structure. Is putting which function needs to run inside the data structure worth it?"
- **Verdict:** Here, keeping `ParsedArgs` as **plain data** + `switch` in `main()` is better.
- **Why:**
  1. **Purity & testability (`code.md`):** `parseArgs(["-h"])` returns inspectable data `{ kind: "help" }` — testable with `toEqual` and zero I/O mocks. Embedding `run: () => process.stdout.write(...)` couples parsing to I/O.
  2. **Scale threshold:** Putting handlers in a command registry/table pays off at 10–15+ subcommands (like `git` or `cf`). For 3 cases (`help`, `version`, `run`), a tagged union + 10-line `switch` is simpler and clearer.

### 9. L191 — `if (!config.ok)` vs checking error array length earlier
- **Input:** "Here we are not checking the length of the error array, so why did we do it before?"
- **Verdict:** Good eye for inconsistency.
  - `parseArgs` returned `NonEmpty<ArgProblem>` (array) to collect every human input error at once (`errors.md`).
  - `loadConfig` returned a single `ConfigUnreadable` error (not an array).
  - The only reason L162 checked `.length === 1` was the leaky stdin fallback hack.

### 10. L199 — `const onSignal = ...` defined inline inside `main()`
- **Input:** "Feels like a library-level function. Why define it ad hoc inside `main`?"
- **Verdict:** Right assessment — extract it.
  - `code.md` currently says to inline single-caller helpers, which pushed Opus to dump `AbortController` + `SIGINT` (130) + `SIGTERM` (143) + double-Ctrl-C plumbing directly into `main()`. That OS plumbing adds noise to `main()` and has a self-contained, library-level contract (`abortOnInterrupt(): AbortSignal`).
  - **Rule refinement for `code.md`:** Inline single-caller helpers that merely shuffle domain steps, **not** self-contained OS/runtime plumbing that hides low-level setup behind a clean 1-line contract.

### 11. L214 — `progress.stop()`
- **Input:** "When does this resume after a stop? How does `stop` work? First time seeing progress used."
- **Verdict:** Legitimate naming & lifecycle-ownership smell.
  - `progress.stop()` never resumes — it tears down the spinner timer and clears the stderr line if `runPipeline` exited early on an error before calling `progress.done()`.
  - Calling a one-way teardown `stop()` implies pause/resume. Better: rename to `cleanup()` / `dispose()`, and own creation + cleanup in one scope (`try { ... } finally { progress.dispose(); }` or `using` via `Symbol.dispose`).

### 12. L220 — `if (!options.output)`
- **Input:** "How can there be no output and it be ok? This should be an impossible state."
- **Verdict:** Huge naming bug (not an impossible state — the code misled the reader).
  - `options.output` means the optional `-o <filepath>` flag, NOT the transcript text (`result.value.rendered`). When `options.output` is `undefined`, `tx` writes to `stdout`.
  - **Fix:** Name it `outputPath` or model it explicitly as `destination: { kind: "stdout" } | { kind: "file"; path: string }`. If a reader misreads a boolean/optional check as an impossible state, the name or type failed the reader test (`code.md`).

---

## Candidate Rules to Consider for `themiya-mode`

1. **Already added ([nit-picks.md](/Users/themiya/.config/.agents/skills/themiya-mode/nit-picks.md)):** Stack ternaries vertically; avoid nested ternaries.
2. **Candidate for `errors.md`:** Use a tagged error union when callers branch on variants. When validation errors are only displayed to a human and never branched on, a plain message is simpler than a multi-variant union + switch.
3. **Candidate for `code.md` (Boundaries):** Parse once at the boundary behind a thin interface. Never peek into a parse error to patch input and parse a second time, and never return half-cleaned values that force the caller to strip/re-validate.
4. **Candidate for `code.md` (Standard library):** Reach for the platform/runtime standard library (e.g. `node:util` `parseArgs`) before hand-rolling a parser loop.
5. **Candidate for `code.md` (Single-caller helpers):** Inline helpers that merely shuffle domain steps, **not** self-contained OS/runtime plumbing (e.g. `abortOnInterrupt(): AbortSignal`) that hides low-level setup behind a clean contract.
6. **Candidate for `code.md` (Naming & lifecycle):** Name one-way teardown `dispose`/`cleanup`, not `stop` (which implies resume). Name optional flags after what they hold (`outputPath` or `destination: { kind: "stdout" } | { kind: "file"; path: string }`), never after a concept that collides with the domain output (`output`). Don't invent synonyms (`problems`, `issues`) when the repo already uses one term (`errors`).

---

## Follow-up Discussion: Locality of Reasoning, TypeScript Immutability & Performance

### Freezing Data in TypeScript (vs. Python)
- In [lang/python.md](/Users/themiya/.config/.agents/skills/themiya-mode/lang/python.md#L31), immutability is enforced at **runtime** (`@dataclass(frozen=True, slots=True)`, `tuple`, `frozenset`).
- In TypeScript, immutability is enforced at **compile time** with **`readonly`** fields, **`readonly T[]`** parameters, and **`const`** — **zero runtime overhead**. Almost never use runtime `Object.freeze()` in TS (it is shallow and adds runtime cost that `readonly` solves at compile time).
- **Candidate for `lang/typescript.md`:** Mark record fields and array parameters `readonly` (`readonly T[]`) so callers and functions cannot mutate shared data.

### Locality of Reasoning & Avoiding Scattered `let`s
- Handle early-exit variants (`help`, `version`) **before** declaring any state for the main path (`run`).
- Prefer deriving each field once as a `const` (or inside a single object combinator) over mutating 7 `let`s across a 60-line loop.
- Partition a mixed union once at the top (e.g., separate `options` and `positionals`, or read `values.help` directly) instead of re-narrowing `t.kind === "option"` repeatedly.
- Keep `readonly T[]` instead of `NonEmpty<T>` whenever every consumer is already total (like `.map()`). Forcing `NonEmpty<T>` unnecessarily creates ugly narrowing dances like `const [first, ...rest] = errors; if (first) return err([first, ...rest]);` (already covered by [lang/typescript.md](/Users/themiya/.config/.agents/skills/themiya-mode/lang/typescript.md#L10)).

### Performance & Memory Rule of Thumb
- **Small boundary data** (`argv`, config, API responses, ~25 video frames): optimize 100% for the human reader. Multiple small pure passes over 5–10 items cost microseconds.
- **Hot paths / large data** (100k+ items, 60fps render loops, large byte buffers/streams): use single-pass local mutation contained inside one small function, and return `readonly` data at the boundary.
- **Avoid the #1 JS/TS FP footgun:** never spread-copy an array inside a loop (`acc = [...acc, x]` in `.reduce()`), which is **O(N²)** time and memory.

---

## Follow-up Review: Parse, Don't Validate & Schema Boundaries (`config.ts`, `transcribe.ts`, Zod)

### `config.ts` — Narrowing Optional Keys into `RunAuth`
- **Input:** "In `config.ts` are we violating Parse, Don't Validate?"
- **Verdict:** Yes — `Config` held `deepgramKey?: string` and `openaiKey?: string`, so downstream callers had to re-check `if (!key)` or reach for `!` assertions.
- **Fix:** Added `requireAuth(config, wantVisuals) -> Result<RunAuth, MissingKeys>`, returning a tagged union (`{ mode: "audio-only"; deepgramKey: string } | { mode: "with-visuals"; deepgramKey: string; openaiKey: string }`). Zero downstream optionality or non-null assertions.

### `transcribe.ts` — `parseDeepgramResponse` Mixed `unknown` Probing with Domain Logic
- **Input:** "In `parseDeepgramResponse(json: unknown, model: string)`, I feel like we're violating Parse, Don't Validate — am I right?"
- **Verdict:** Yes. Hand-written `isRecord` / `isString` / `isFiniteNumber` guards interleaved with sentence-merging and fallback logic left the parser half-validating `unknown` deep inside domain code.
- **Fix:** Adopted `zod` (`v4`) across all external JSON boundaries (`types.ts`, `cache.ts`, `transcribe.ts`, `openai.ts`, `visuals.ts`, `media.ts`), deleted hand-rolled `src/parse.ts`, derived domain types via `z.infer`, and generated OpenAI strict JSON Schemas directly from Zod via `z.toJSONSchema()`. Every boundary now splits cleanly into: `Schema.safeParse(raw)` → pure typed transformation.
- **Candidate for `lang/typescript.md`:** Use a schema library (`zod`) at JSON/API/disk boundaries instead of hand-rolled `isRecord`/`isString` guards, and derive TS types + JSON Schemas from the same schema so wire shape and domain types cannot drift.

---

## Codebase Cleanup Pass — Gaps Not Yet Covered in `themiya-mode`

During a full cleanup pass across all 16 files in `src/` (zero test changes), we caught 8 recurring patterns that `themiya-mode` (`code.md`, `types.md`, `lang/typescript.md`, `nit-picks.md`) does **not** currently mention—or where an existing rule pulled in the wrong direction:

1. **Extracting a phase helper to kill nested mutation & boolean flags (`pipeline.ts` `runVisualsPass` / `collectFrames`)** — `code.md:8` says *"Split out a function only when the program reuses it today... If understanding a caller means reading its helper, inline the helper."* Taken literally, that produced a 110-line nested `if` pyramid mutating 4 `let`s (`transcript`, `hasVideo`, `visuals`, `complete`).
   - **Candidate for `code.md`:** Extract a single-caller phase function when it replaces nested branches + mutating `let`s with flat early returns and a clean return value.
2. **Narrow dependency parameters — principle of least privilege (`pipeline.ts` `lookupCache`)** — `lookupCache` took all of `PipelineDeps` when it only needed `Pick<PipelineDeps, "cacheDir" | "progress">`. Passing a full `deps`/`ctx` bag hides what effects a helper can perform and hurts locality of reasoning.
   - **Candidate for `code.md` / `lang/typescript.md`:** Accept only the fields/capabilities a helper uses (`Pick<Deps, ...>`), never a whole dependency bag.
3. **Parse an external payload once, then project (`ytdlp.ts` `fetchVideoMeta`)** — `code.md:26` and `lang/typescript.md:16-17` ban re-checking inside, but don't warn against parsing the same raw blob multiple times (`normalizeMeta(info)` + `parseChapters(info)` + `selectVideoStream(info)` parsed `info` 3× and `formats[]` 2×).
   - **Candidate for `code.md` / `lang/typescript.md`:** Parse each external payload once at the boundary into one typed shape, then derive multiple projections from the parsed object.
4. **Strip wire-only fields at the boundary (`types.ts` `VisualNote.relevant`)** — After filtering `relevant === true`, carrying `relevant: boolean` into the domain/persisted type leaves a permanently constant field.
   - **Candidate for `types.md`:** Separate wire/filter shapes from domain shapes; drop fields that filtering has already made constant.
5. **Carry joined data instead of passing parallel ID-keyed collections (`visuals.ts` `frames` + `windows` → `windowById.get(id)` + `window?.cue`)** — Passing two arrays and re-joining them via a `Map` introduces optional chaining for an impossible `undefined` state.
   - **Candidate for `types.md`:** Attach the related context when creating the item instead of passing a parallel lookup array and doing `map.get(id)?.field`.
6. **Use uniform field names across union variants & don't collide type/local names (`format.ts` `Line` vs `events` vs `lines`, `content` vs `text`)** — Naming the same concept `content` on one variant and `text` on another forced a `kind`-branching `.filter()`.
   - **Candidate for `types.md` / `code.md`:** Give shared concepts the same field name across union variants so shared passes don't branch on `kind`; avoid naming a union type (`Line`) the singular of an unrelated local (`lines: string[]`).
7. **Check cheap fast-path guards before allocating or double-syscalling (`visuals.ts` `buildVisualWindows`, `ffmpeg.ts` `existsSync` + `statSync`)** — Don't build a `Set` when `groups.length <= cap`; prefer one `statSync(path, { throwIfNoEntry: false })` over `existsSync` + `statSync` (2 syscalls + TOCTOU).
   - **Candidate for `code.md`:** Guard the fast path before allocating, and prefer single-syscall checks over `exists` + `stat`/`read`.
8. **Prefer declarative pipelines over nested `for` loops with `let` accumulators (`openai.ts`, `errors.ts`)** — `flatMap` + `filter` and `[...].filter(Boolean).join("\n")` eliminated nested loops and mutable `let` string builders (`text`, `refusal`, `advice`, `hints`).
   - **Candidate for `code.md` / `lang/typescript.md`:** For small collections/strings, prefer `const` + `flatMap`/`filter`/`join` over nested loops mutating `let` accumulators.
