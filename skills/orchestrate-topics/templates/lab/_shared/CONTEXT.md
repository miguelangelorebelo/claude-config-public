# Shared context: read this before you plan

Facts checked on {{YYYY-MM-DD}} against `{{branch or commit}}`. Paths are relative to the repo root. Cite `file:line` when you rely on a fact.

## System map

```mermaid
flowchart LR
  A[{{component}}] -->|{{call}}| B[{{component}}]
```

| Component | Owns | Key code |
|---|---|---|
| {{component}} | {{what it does}} | `{{path}}` |

## Facts that each topic needs

- {{A fact, in one line}}: `{{file:line}}`

## Standards and earlier decisions (ADRs, specs)

| # | Title | Status | Why it matters |
|---|---|---|---|
| {{id}} | {{title}} | {{accepted, proposed}} | {{the constraint that it puts on the topics}} |

## Earlier thinking (build on it, do not start again)

| Doc | Position | Topics |
|---|---|---|
| `{{path or link}}` | {{what it proposes}} | {{T1}} |

## Other repos (read-only)

| Repo | Use |
|---|---|
| `{{path}}` | {{what the topics can learn from it}} |
