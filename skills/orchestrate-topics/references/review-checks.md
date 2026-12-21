# Review checks

<plan>
## Plan (the agent waits at the plan dialog)

Approve the plan when all of these are true. If one is false, send `[FIX]`. If the gap is a product call, ask the user first.

- [ ] It does what the brief asks, and it answers the user's words in the brief.
- [ ] It stays inside its fences: code only in its worktree, files only in its folder, no outside writes.
- [ ] It names the deliverable of the brief, and keeps to its length budget.
- [ ] It names its links to other topics, and cites the decision ids that it relies on.
- [ ] Its questions for the user are numbered, each with options and a recommendation.
- [ ] It is within the line budget of the brief.
- [ ] It names the check that it runs before `[DRAFT-READY]`.
</plan>

<draft>
## Draft (`[DRAFT-READY]`)

- [ ] Each section of the brief or the template is there.
- [ ] Each claim has evidence: `file:line`, a link, or a run result. Guesses are in a section for unknowns.
- [ ] It agrees with DECISIONS.md and with the current drafts of the other topics. If not, add an OPEN entry, and send `[CONTEXT]` to each agent that the conflict affects.
- [ ] It keeps to the length budget. It is not longer than the last round without a reason.
- [ ] The check that the brief asks for ran, and the agent fixed its findings.

Then report to the user in a short table, with the link:

| Recommendation | Value | Cost |
|---|---|---|
| {the recommendation in one line} | {what it gives} | {what it costs} |
</draft>

<check_before_report>
## Check before you report

The report of an agent is a claim. Check it yourself before you tell the user that something is done.

| Claim | Check |
|---|---|
| Files changed | `cd <worktree> && git status --short && git diff --stat` |
| Nothing gets committed by mistake | The untracked files, for example a cache or a build folder |
| Tests pass | Run them, or read the output that the agent saved |
| A PR is open | `gh pr view <n> --json state,isDraft,url` and `gh pr checks <n>` |
| An issue or a page exists | Read it back with the read tool of that system |
| The guard is back | `guard.py <S> status` |
</check_before_report>

<fresh_eye>
## Fresh-eye check (a document that must stand alone)

Give a fresh subagent only the document, and nothing about how it was made. Ask it to:
1. List each term or reference that it cannot understand from the document and the repo alone.
2. List each sentence that reads like a plan or a task where the document must state a decision.
3. Say in three lines what the document says, and why.

Fix the findings of 1 and 2. Compare 3 with the intent. Put this check in the brief, so that the agent runs it before `[DRAFT-READY]`.
</fresh_eye>

<outside_readers>
## Pages for readers outside the program

A page for readers outside the program (a manager, a product lead, another team) needs its own writer and its own readers.

- Launch a fresh agent to write it. The page uses no program words: no topic ids, no decision ids, no round numbers, no lab paths.
- Reader subagents get only the page, one persona each (for example "head of product" and "CTO"). Ask each one for: the point in three lines, the unclear words, and the noise.
- Readers make pages longer. Tell the writer: fix an unclear word with a short definition, and fix the rest with cuts. Never add a paragraph.

Options that worked, when the user wants them (examples, not rules):

| Option | Example |
|---|---|
| A word budget | About 600 words in the main read. Long examples go in toggles or an appendix. |
| The big picture for managers | Diagrams first. A short table of the concepts that make it work. The main topics with one example each. The ask ("Do you agree with this vision?") with the next decisions. |
| No prototype language | No scores, run times, test counts, or "measured in the prototype". |
</outside_readers>

<status_for_user>
## Status for the user

When the user wants short reports, give a table and no paragraphs:

| Topic | Agent | Status | Next | Waits for |
|---|---|---|---|---|
| T1 auth | `t1-auth` | draft-review | I check the claims | me |
| T2 export | `t2-export` | executing | `[DRAFT-READY]` | the agent |
</status_for_user>
