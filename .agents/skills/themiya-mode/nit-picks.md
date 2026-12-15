# Nit-picks

Small formatting and readability preferences that apply whenever writing or changing code.

- Stack multi-branch union types vertically, one variant per line:
  ```ts
  export type ParsedArgs =
    | { kind: "help" }
    | { kind: "version" }
    | { kind: "run"; options: CliOptions };
  ```
- Stack ternaries vertically so each branch is easy to scan:
  ```ts
  const label = condition
    ? "yes"
    : "no";
  ```
- Avoid nested ternaries. Use an `if` / `switch` or a small lookup instead.
