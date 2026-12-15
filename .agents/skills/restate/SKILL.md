---
name: restate
description: Use when the user wants to refine or deepen a prompt before acting on it.
disable-model-invocation: true
---

The user wants a deeper version of the task, not a bigger one, and wants to build vocabulary and mental models from the rewrite. Before rewriting the prompt, answer five questions:

1. What would a top professional in this field do here that the user isn't asking for?
2. What raw material would they start from, instead of what has already been summarized?
3. Which specific methods and tools would they use?
4. Which real technical terms, concepts, or mental models name what the user described loosely?
5. What, other than you or the user, would show the result is right?

Then write two parts:

1. **Rewritten prompt.** Ask for what you found above using the field's exact terminology. Pick concrete domain terms that narrow the meaning, not buzzwords or fancy synonyms. Leave the user's own choices open instead of deciding them.
2. **Vocabulary and mental models.** For each non-obvious term or concept you introduced, list the term, the loose phrase or gap from the original prompt it replaces, and a plain definition using words simpler than the term. If a concept builds on a prerequisite idea the user didn't mention, name and explain that too. Skip words the user already used.
