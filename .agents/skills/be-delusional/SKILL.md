---
name: be-delusional
description: Turn a goal into one copy-paste prompt that pushes it an order of magnitude further, with an invariant and a falsifiable proof bar. Use for /be-delusional.
disable-model-invocation: true
---

# Be delusional

Rewrite the task as a prompt that asks for an order-of-magnitude result, not an incremental one. The task is whatever follows `/be-delusional`, or the user's latest request if nothing follows. If there is no task, ask for one in a line and stop.

Do not do the task. Output only the prompt.

## How to write it

- **Escalate one axis, not scope.** Pick the axis the task is about (speed, size, coverage, reliability, cost, or rigor). Push it 10x–100x, delete 50% or more, sweep every instance, or prove or refute every invariant. Never add features.
- **Pair the target with an invariant.** State what must stay true, such as "no existing behavior changes" or "the test suite stays green". Without it, the push cheats.
- **Make it falsifiable.** Use numbers, `every` or `all`, or a formal criterion. Avoid vague words like "world-class", "dramatically", or "clean up".
- **Name the baseline.** If the task is in a codebase, look briefly at the relevant code, benchmark, or tests, so the prompt starts from a real number.
- **Add an honest floor.** If the target hits a real wall, the prompt asks for evidence of the true ceiling and a stop, not a faked win.

## Output

One fenced block, in the user's voice, containing the target, the baseline, the invariant, and the proof bar with the honest floor. Add nothing before it, and after it only one line offering to run it. Don't start the work unless the user says so.
