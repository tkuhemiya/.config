---
name: architect
description: Use when asked to "architect this" or "design this", or before non-trivial coding work where jumping straight to code would lock in the wrong shape.
disable-model-invocation: true
---

# Architect

Before writing code, trace every system the change touches, then sketch two different shapes for it (types, signatures, module boundaries) and pick the one where each piece of state has one owner, each task has one way to do it, and callers need to know least. Redesign instead of patching if workarounds repeat.
