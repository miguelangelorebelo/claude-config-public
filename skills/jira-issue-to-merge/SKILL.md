---
name: jira-issue-to-merge
description: Work a Jira issue end to end the way Miguel does — intake, plan, fresh herdr agents on Opus 5.6 max that implement, review and fix, a herdr review-tab diff gate before any commit, type-atomic commits, PRs linked to the ticket, review rounds through an evaluator agent with short replies, merge with a release check, Jira transitions. Use when the user says "let's do this issue", pastes a Jira URL or key (e.g. PROJ-726), or asks to work, stack, review or merge a ticket.
---

<objective>
Take a Jira issue from "To do" to merged on `main`: a plan Miguel approved, code that fresh agents wrote and reviewed and that Miguel saw in the herdr review tab before the first commit, commits that read as one change each, PRs linked to the ticket, an answer on every review thread, a checked release, and a ticket that moves In Progress → Review → Done. This session plans, orchestrates and checks. It does not write the code.
</objective>

<standing_rules>
| Area | Rule |
|---|---|
| Code | The smallest clean change that does the job: no extra code, abstractions, comments or files, nothing that pollutes the codebase. Reuse the repo's own mechanism, never a parallel one, and never guard a case the structure already rules out. One rule everywhere: a special case only when the uniform rule breaks correctness. Behaviour visible at the call site, not in a hook in an unrelated tier. Plain-word names (`_percent`, not `_pct`). |
| Comments | Explanations in docstrings. An inline `#` only for a non-obvious outside fact. No `ADR-NNNN` / `PROJ-NNN` / PR numbers in code, tests, docstrings, Makefiles, READMEs or rules: drop one when you touch its line. |
| Descriptions | A `Field(description=…)` is prompt content and the clinician label: a short hint. No citations, no worked examples, no second sentence that restates the first. |
| Gate | Nothing committed, pushed, posted or transitioned before Miguel's go on the diffs (review tab) and on the drafts (replies, PR body). Plan approval is not diff approval. |
| Commits | Type-atomic: `type(scope): lowercase imperative`, single line, no footer. No Claude mention anywhere. |
| Writing | Simple English. Answer first. Tables over prose, each fact once, a recommendation, exact commands with real names (no placeholders). A rewrite that grows has failed. |
| PR body | The repo template. What happened · what we observed · the solution, as tables, diagrams and input → output examples, not long sentences. |
| Replies | A fixed thread gets the commit URL only. A declined thread gets one short sentence. |
| Tickets | Create one only when Miguel asks. "Minimal" is about clean code, never "move the rest to a follow-up ticket". |
| Jira | In Progress before work, Review when the PR opens, Done after merge. Never comment on Jira. |
| Inputs | Ticket materials (`materials/`, PDFs, drafts) stay uncommitted: `.git/info/exclude`, and never `git add -A` without pathspecs. |
| Speed | Read only what the step needs. Agents run in the background; prepare the gate while they work; ping Miguel with `herdr notification show "<title>" --body "<what>" --sound request`. |
| Progress | From the approval until the last step, a pane beside this session shows `$S/progress.md` (`$S` is this session's scratchpad). Mark a step when it starts, ends or waits for Miguel: ✅ done · 🔄 in progress · ⬜ to do · 👤 needs Miguel, with one short line under each step that says what it means. |
</standing_rules>

<agents>
Each agent is a fresh Claude Code session in its own herdr tab, on **Opus 5.6 at max effort**. Start it with `scripts/run_agent.sh <name> <brief-file>`, through the Bash tool with `run_in_background: true`. The script opens the tab, pins `--model claude-opus-5-6 --effort max --permission-mode auto`, checks the model in the status line (an alias can resolve to an older model), sends the brief and waits. The task notification says when the agent is done; read its report with `herdr agent read <name> --source recent-unwrapped --lines 30`.

| Role | Brief (fill the `{{…}}`) | Writes | Then you |
|---|---|---|---|
| implement | `templates/implement.md` | the working tree | read the diff, run the checks |
| review | `templates/review.md` | nothing | verify each finding; keep only the true ones |
| fix | `templates/fix.md`, with the kept findings only | the working tree | run the checks |
| evaluate | `templates/evaluate.md`, with the unresolved threads | `evaluation.md` and one patch per fixed thread | verify the claims that decide each verdict |

- A brief holds the decided design, the files, the commands and the report format. It never asks the agent to read AGENTS.md or the rules files: CLAUDE.md imports AGENTS.md, and the rules load by path.
- No agent commits, pushes, posts or transitions. After each agent, `git status --short` and `git log -1 --format=%h` show only what you expect.
- A report is a claim. Check it before you pass it on. A finding that changes the approach goes to Miguel first.
- Close the tabs you created (`herdr tab close <tab>`) after the merge.
</agents>

<flow>

## 0. Intake (read only)
1. `getJiraIssue` (Atlassian plugin) for the description, parent and links. Line numbers in tickets are usually stale: check the file.
2. `scripts/preflight.sh`: it prints only problems.
3. `git fetch origin`. If `main` is behind, read the files from `origin/main`.
4. Read the files the ticket names and the ADR sections it cites. Use one `Explore` agent only when the code path is unknown.

## 1. Plan (plan mode, in this session)
- Climb the ponytail ladder: does it need to exist; is it already in the repo; the stdlib; one line; only then new code.
- Decide and state defaults. Ask only when the answers mean different work (`AskUserQuestion`, at most 4 questions, recommended option first).
- The plan file becomes the implementer's brief: decisions table, the change per file, tests, docs, checks, commit list, PR plan. Keep it short. A rejection carries a rule: list it in the plan, to save to memory in step 2.
- Miguel's approval clears this context, so the plan is the whole handoff. Its first line: "Load the `jira-issue-to-merge` skill and start at step 2. Ticket: <KEY>. This plan: <full path>." Point to this skill, do not copy its rules.

## 2. Implement → review → fix (agents)
First, right after the approval:
1. Save the rules from rejected plans to memory.
2. Jira → In Progress (`transitionJiraIssue`; the transition ids are in `references/repo.md`).
3. Fast-forward `main`, and create the branch `<KEY>-<n>-<kebab>` now. Renaming it later closes its PR.
4. Copy `templates/progress.md` to `$S/progress.md`. Fill in the ticket and add the steps it needs (for example a staging run and a prod run). Then open it: `~/.claude/scripts/progress-pane open $S/progress.md "<KEY> progress"`. The pane reloads the file when it changes and keeps Miguel's scroll position.

Then the agents:
- implement → review → verify the findings → fix (kept findings only).
- Then run the checks yourself: the full suite, `ty`, ruff on `apps/<app>` only, and a real run of what changed (evals when eval code changed, against the vLLM that already runs; never start or download a model). Grep the diff for `ADR-[0-9]{4}|<KEY>-[0-9]+`.

## 3. Gate
- The diffs are in this workspace's `review` tab (reviewr): the agents' edits opened it, and `ctrl+b d` goes there. Show each draft in a pane of your tab: `bat --paging=always <file>`. Ping Miguel.
- Report: the files changed, the check results in a table, the decisions, open flags. Stop until "go ahead".

## 4. Commits and PR
- Snapshot the approved tree: `GIT_INDEX_FILE=$S/idx git add -A . && GIT_INDEX_FILE=$S/idx git write-tree`. At the end, `git diff --stat <tree> HEAD` must be empty.
- Commit from a script with `set -euo pipefail`; the rtk wrapper hides git failures:
  ```bash
  commit() { local b a; b=$(git rev-parse HEAD); git commit -q -m "$1"; a=$(git rev-parse HEAD); [ "$b" != "$a" ] || { echo "COMMIT FAILED: $1"; exit 1; }; }
  ```
- One commit per type of change, each green on its own: `scripts/check_ref.sh HEAD` after each code commit. Order: `refactor` → `feat`/`fix` → `chore` → `test` → `docs(<app>)` → `docs:`.
- Push. Open the PR (draft unless Miguel says ready), titled and linked as in `references/repo.md`. Stacks: same file. Jira → Review.

## 5. Review rounds
- Get the unresolved threads with GraphQL (`reviewThreads { isResolved comments(first: 1) { nodes { databaseId body } } }`), at the start of each round and again at each gate. A late comment is easy to miss.
- evaluate → verify → implement (apply the patches) → review → fix → gate: the diffs plus `replies.md` (thread · verdict fix or decline · draft reply; a decline adds two lines of why and an option / pros / cons table of at most 3 rows).
- After the go: one commit per fixed thread (apply its patch, commit, `check_ref.sh`), push, post the replies (`gh api -X POST repos/O/R/pulls/N/comments/<id>/replies -F body=@<file>`), and update the PR body (`gh pr edit N --body-file <file>`). Leave resolving to the reviewer unless Miguel says otherwise.

## 6. Merge
- Get the unresolved threads again: `main` needs all of them resolved.
- `gh pr checks N --required --watch`.
- Rebase only when behind (`git rev-list --count HEAD..origin/main`): then run the suite, `push --force-with-lease`, and wait for the checks again.
- `gh pr merge N --rebase --match-head-commit <approved sha>`. Stacks: `references/repo.md`.
- Watch the release run of the merge commit (`gh run watch <id> --exit-status`). Report the new tag (`gh release list -L 3`) and what else ships since the deployed version.
- `git switch main && git pull --ff-only`, Jira → Done, close your tabs, and save anything new about how Miguel works to memory.
- When the last step is done, close the progress pane: `~/.claude/scripts/progress-pane close $S/progress.md`.
</flow>

<checklist>
- [ ] Ticket read and preflight clean before the plan
- [ ] Plan approved; then rejection rules saved, In Progress, branch named before any PR
- [ ] Progress pane open from the approval, each step marked when it changes, closed at the end
- [ ] implement → review → fix by fresh Opus 5.6 max agents; findings verified; suite, ty and ruff green
- [ ] Gate: diffs in the review tab and drafts shown; "go ahead" received
- [ ] Commits scripted, each code commit green, snapshot diff empty
- [ ] PR linked, Jira Review, every thread answered (commit URL or one sentence)
- [ ] Threads resolved, required checks green, merged at the approved head, release tag reported, Jira Done, tabs closed
</checklist>

<references>
- `references/repo.md`: repo facts to fill in per repo (Jira ids, main's rules, commands, evals, stacks, releases). Open the section the step needs.
- `templates/`: the four briefs and `progress.md`. `scripts/`: `run_agent.sh`, `preflight.sh`, `check_ref.sh`.
- `~/.claude/scripts/progress-pane open|close <file>`: the progress pane, shared with `orchestrate-topics`.
</references>
