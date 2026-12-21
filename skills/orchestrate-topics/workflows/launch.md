# Workflow: Launch a topic agent

<required_reading>
1. `templates/BRIEF.md`
2. `references/herdr-recipes.md` (sections 2 and 3)
</required_reading>

<process>
## Step 1: Write the brief

Copy `templates/BRIEF.md` to `<lab>/topics/<NN-slug>/BRIEF.md`. A later round gets `BRIEF-R<n>.md`. A separate task gets `<TASK>-BRIEF.md` (for example `PR-BRIEF.md`). Fill it with these rules:

| Rule | Why |
|---|---|
| Paste the user's words verbatim, at the top, in a quote block. | The agent sees the intent, not your summary of it. |
| One brief for each agent. If one user message covers several agents, split it: copy the shared words into each brief, then the part for that agent. | Each agent gets its part and the context around it. Nothing gets lost between agents. |
| Give the goal in one or two sentences. | The agent can test each step against it. |
| Give the deliverables as a table: what, where, job. | Exact paths keep the files in the right place. |
| List what is out. | Agents add scope. A list of out items stops it. |
| Fence the files: where the agent writes, and what it must never touch. | Parallel agents edit the same files otherwise. |
| Name the inputs to read, and the inputs not to read. | A document for outside readers must not depend on lab files. |
| Ask for a plan first, with a line budget and its contents. | You can review a short plan quickly. |
| Name the check before `[DRAFT-READY]`, the payload, and "then stay idle". | The agent checks its own work first, and it does not drift after it. |

Variants:

| Brief for | Add |
|---|---|
| A new round | "The last round stays for reference. Read its report first. This brief wins where they differ." What to keep, what to drop. |
| An outside write (PRs, issues) | The exact scope. The conventions of the target (commit format, PR template, tracker link). One change table when the write has more than one change. "Prepare now. Run nothing until `[GO]`." The `[DONE]` payload. |
| A rewrite for outside readers | Who reads it and what they know. The banned words (topic ids, decision ids, round numbers, lab paths). "Do not read <the internal proposal>." A fresh-eye check. |
| A page for managers | The word budget. Diagrams first. Examples in toggles. Reader personas. "Fixes are cuts." |
| A cleanup | A "never touch" list first. An inventory before any action. Archive before you remove. Remove only what the approved plan lists. |

Then read the brief once as the agent. If the agent cannot start without a question to you, add the answer.

## Step 2: Choose the session

| Case | Do |
|---|---|
| A new topic | Launch a new agent (step 3). |
| A new round at the same effort, with a context that still helps | Run the input check. Send `/clear`. Then send a prompt that points to the new brief. `/clear` keeps the name, the effort and the permission mode. |
| A different effort level, or a clean start | Launch a fresh agent (step 3). Close the old one with `workflows/close.md`. |

## Step 3: Launch

Run the launch recipe in `references/herdr-recipes.md` (section 2):
1. Create a tab in the repo root, with `--no-focus`.
2. Start the agent in plan mode, at the agreed effort (`max` by default).
3. Send one kickoff prompt that points to `<lab>/RULES.md` and to the brief.

If the topic writes code, the brief tells the agent to create its worktree: `<lab>/_shared/new-worktree.sh <agent>`.

## Step 4: Watch and record

- Start a background watcher on `blocked` (section 3 of the recipes). The plan dialog sends no message. Other dialogs also fire the watcher, for example a permission prompt.
- README.md: the status "planning".
- The playbook, section 3: the tab id, the pane id, the effort, the worktree.
- DECISIONS.md: one line for the launch (the agent, the brief, the effort, the user's words that asked for it).
</process>

<success_criteria>
- [ ] The brief holds the user's words verbatim, the fences, the plan budget and the `[DRAFT-READY]` payload.
- [ ] The agent runs in its own tab, from the repo root, in plan mode, at the agreed effort.
- [ ] A watcher runs. The board, the playbook and the decision log show the launch.
</success_criteria>
