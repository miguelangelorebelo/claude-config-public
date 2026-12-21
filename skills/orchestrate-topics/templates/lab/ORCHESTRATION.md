# Orchestration playbook: read this first after /clear

Repo: `{{repo absolute path}}` (branch `{{branch}}`). Then read `README.md` (the status) and `DECISIONS.md`.

## 1. Mission

- Topic agents {{T1…Tn}}: Claude Code sessions at **{{max}}** effort, one herdr tab each. Each one delivers `{{lab}}/topics/<folder>/{{DELIVERABLE}}.md`.
- Me (the orchestrator): I launch the agents, approve the plans that fit (doubts go to the user), relay questions, review drafts for coherence between topics, and keep `README.md` and `DECISIONS.md` current. I do not do the research or the outside writes of a topic myself.
- A topic closes only when the user says that it is accepted.

## 2. The user's preferences

| Area | Rule |
|---|---|
| Reports to the user | {{for example: short tables, no paragraphs}} |
| Git and outside systems | {{for example: nothing is committed or pushed. No tracker or chat writes (deny rules)}} |
| Code | {{the conventions of the repo}} |
| Data and models | {{the data that can reach a hosted model}} |
| Deliverables | {{for example: an illustrated version next to each proposal, a word budget for pages}} |
| Questions | Agents → me → the user. Batches of at most 4, the header is the topic, the recommended option is first |

## 3. State ({{YYYY-MM-DD}})

| Item | State |
|---|---|
| Agents | none yet (each launch adds `name`: tab id, pane id, effort, status) |
| Worktrees | none yet (each one adds `.worktrees/<agent>`: branch, base, live or archived) |
| Write guard | {{n}} deny rules. Lift active: no |
| Shared services | {{the tab and the health command, or "none"}} |

## 4. Kickoff checklist (after /clear)

1. Read this file, then `README.md`, then `DECISIONS.md`.
2. Show the board beside me: `~/.claude/scripts/progress-pane open {{repo absolute path}}/{{lab}}/README.md "{{lab}} board"`. It uses the open pane again when there is one.
3. Run ListAgents. My current name is `{{orch}}`. Names can change, and agents must use the name exactly as listed.
4. Run `herdr agent list`. Start a watcher for each agent that waits for a plan review.
5. Check the shared services: {{the health commands, or "none"}}.
6. Read section 9, and continue.

## 5. Agent control

The recipes are in the skill (`references/herdr-recipes.md`). Note here only what is special in this program: {{for example a special start command, or "nothing"}}.

## 6. Review checks

The checklists are in the skill (`references/review-checks.md`). Add the checks of this program: {{for example: "each design must fit <constraint>"}}.

## 7. Coherence watchlist

| Tension | Topics | Watch for | Status |
|---|---|---|---|
| {{two topics that can contradict each other}} | {{T1 T2}} | {{the sign of a conflict}} | open |

## 8. Stack operations

{{The commands and ports, see `_shared/STACK.md`. Delete this section if there is no shared stack.}}

## 9. Open items

- {{the next action for each topic, and for me}}
