# Workflow: Run the loop

<required_reading>
1. `references/review-checks.md`
2. `references/messages.md`
3. `references/herdr-recipes.md` (sections 4 to 6)
</required_reading>

<process>
Handle each event when it arrives. After each event, start the watcher again, and update README.md and DECISIONS.md. Before you type into an agent, run `scripts/input_clear.py <agent>`.

## A dialog (the watcher fired on `blocked`)

1. Read the screen: `herdr agent read <agent> --source visible`.
2. If it is not the plan dialog (for example a permission prompt or a question): ask the user, unless the user gave you a standing rule for this kind of dialog. Answer with `send-keys`.
3. If it is the plan dialog: it shows the path of the plan file. Read the plan, and review it with the plan checklist (`references/review-checks.md`).
4. If the plan fits: press the key of the option "Yes, and use auto mode". Read the option text each time: the key was `1`, but the options can change. Then queue `[APPROVED] <notes>` with `herdr agent prompt`. Use these notes only for small additions, because the agent starts to work before it reads them.
5. If the plan needs changes: `herdr agent send-keys <agent> esc`. Then send `[FIX] <the changes>`. The agent stays in plan mode and plans again.
6. If the plan raises a product question: leave the dialog open, and ask the user first. Status: plan-review.
7. After the approval, the status is "executing".

## `[QUESTION]`

1. Triage each question:
   - A domain question, when the user delegated such calls to you: answer it, and record it as "user delegated".
   - A product, ownership or fact question: keep it for the user.
2. Collect the open questions of all agents. Ask the user in one AskUserQuestion call: 4 questions at most, the header is the topic, the recommended option is first.
3. Answer each agent with `[DECISION] <the answer> (D-<id>)`. Record one line for each decision.

## `[FYI]` or `[BLOCKED]`

- `[FYI]`: record the finding. If it changes another topic, send `[CONTEXT]` to that agent.
- If two topics conflict, add an OPEN entry to DECISIONS.md and a row to the coherence watchlist of the playbook. Ask the user if the conflict is a product call.
- `[BLOCKED]`: remove the block, or ask the user.

## `[DRAFT-READY]`

1. Read the screen. If the agent still runs subagents, wait.
2. Check the claims yourself ("Check before you report" in `references/review-checks.md`).
3. Review the draft with the draft checklist. Send small changes as `[FIX]`. A conflict with another topic gets an OPEN entry and `[CONTEXT]`.
4. For code: add the worktree to `<lab>/review.code-workspace`, and give the user `code <lab>/review.code-workspace`.
5. Report to the user in a short table, with links. Status: user-review.

## The user's review of a draft

1. If the user says the topic is accepted, follow `workflows/close.md`.
2. Else, copy `templates/FEEDBACK.md` to `<lab>/topics/<NN-slug>/FEEDBACK-R<n>.md`:
   - Paste the user's words verbatim. Do not correct them.
   - Turn the words into numbered items, each with "done when".
   - If the user is wrong on a fact, say so in the item. The agent answers with evidence.
   - Say if the round can add length. A review round usually must not.
3. Record one decision line. Then send `[FEEDBACK] <path>`. Status: executing.
</process>

<success_criteria>
- [ ] Each event got an answer, and each decision got a line in DECISIONS.md.
- [ ] No plan was approved with an open product question.
- [ ] Each report to the user was checked first, and it fits in a short table.
- [ ] Each agent that can reach a plan dialog has a watcher.
</success_criteria>
