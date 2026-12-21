# {{program}}

{{One line: what the program is for.}} Nothing in `{{lab}}/` is committed.

## Status board

| T | Topic | Agent (tab = session name) | Status | Folder |
|---|---|---|---|---|
| T1 | {{topic}} | `{{t1-slug}}` | not started | [01-{{slug}}](topics/01-{{slug}}/) |

Statuses: not started → planning → plan-review → executing → draft-review → user-review → **accepted** (only the user). Also: on hold, merged into another topic, dropped, closed. Keep each cell short. The history goes in `DECISIONS.md`.

## Files

| Path | What |
|---|---|
| `ORCHESTRATION.md` | The playbook of the orchestrator |
| `RULES.md` | The rules for each topic agent |
| `DECISIONS.md` | Facts, user decisions, contracts between topics |
| `_shared/CONTEXT.md` | The shared facts, with evidence |
| `_shared/STACK.md` | The shared services and ports (optional) |
| `_shared/deny-rules.txt` | The rules of the write guard |
| `_shared/new-worktree.sh` | Creates the worktree of an agent |
| `_templates/` | Templates for the deliverables |
| `review.code-workspace` | VS Code roots for the worktrees under review |
