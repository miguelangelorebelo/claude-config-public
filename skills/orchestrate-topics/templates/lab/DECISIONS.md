# Decisions and shared facts

The orchestrator owns this file. Topic agents read it before they plan, and they cite the ids. Types: **FACT** (checked, also each launch, lift, restore and close) · **DECISION** (the user's) · **CONTRACT** (an interface between topics) · **OPEN** (a conflict to resolve).

One line for each entry. Never delete an entry: mark it **VOID**, or "superseded by D-0NN". Quote the user when the words matter. "User delegated" marks a domain pick that the user left to the orchestrator.

| ID | Type | Statement | Source | Topics |
|---|---|---|---|---|
| D-001 | DECISION | {{The scope of the write guard. For example: nothing is committed, pushed or posted. Drafts stay in `{{lab}}/`.}} | user, {{YYYY-MM-DD}} | all |

<!-- Examples of the format. Delete them.
| D-002 | FACT | `GET /reports` returns all rows of a run, not only the last one | `src/api/reports.py:40-61` | T2 |
| D-003 | CONTRACT | A report row is addressed by `run_id` + `row_id` | T1 and T2 plans | T1 T2 |
| D-004 | DECISION | T2 targets CSV first (user delegated: "your pick") | orchestrator, 2026-01-06 | T2 |
| D-005 | OPEN | T1 wants ids per user. T2 wants ids per run. Ask the user | T1 and T2 drafts | T1 T2 |
-->
