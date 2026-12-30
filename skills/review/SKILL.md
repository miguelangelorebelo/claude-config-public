---
name: review
description: Review a teammate's open PR end to end — find it by their name, prove every finding by running something, cut to the top 3, draft comments in Miguel's voice, and post only after explicit approval. Use ONLY when invoked as /review; never trigger automatically.
argument-hint: "<ic-name> | #<pr-number> | again"
disable-model-invocation: true
---

<objective>
Review one open PR the way Miguel reviews: prove every finding, cut to three, write them as
he would write them, post nothing until he says so.

He is the reviewer. The comments go out under his account, so they must read as his and
must be his choice to send.
</objective>

<resolve_target>
The argument is usually just a person's first name.

- `<name>` — list open PRs and match against author login, display name, or first name,
  case-insensitively:
  `gh pr list --state open --json number,title,author,headRefName,updatedAt,isDraft --limit 50`
  One match, take it. Several, take the most recently updated and say which you took.
  None, say so and list who does have open PRs.
- `#<n>` or a PR URL — that PR.
- no argument — the PR for the current branch (`gh pr view --json number`).
- `again`, `check again`, `recheck` — follow-up mode, see <followup>.
- `unattended` at the end — Miguel is not there. Read <unattended> first.

Name the PR you landed on (number, title, author) before doing anything else.

Then look for a review that was made in advance (skip this with `unattended`):
`~/.claude/skills/review/scripts/pr-review show <repo> <n>`

- It prints a result: don't review again. Compare its head with the PR's head. Same head, show
  it as your own <present> and stop there. New commits, check its findings again on the new
  head and review those commits, then <present>.
- It says that a review waits or runs: tell him, and ask if he wants to wait for it.
- No result waits: go on.
</resolve_target>

<unattended>
`pr-review` started this review in advance, in its own copy of the code. Miguel reads the
answer later. These rules win over the rest of this file:

- The current folder is the PR's code at its head. Skip `gh pr checkout` and <cleanup>, and
  don't touch another checkout.
- Never ask, post, approve or push. `gh`, `acli`, `docker` and `git push` are limited here. A
  blocked command stays blocked: don't look for a way around it.
- No clusters, cloud accounts, model downloads or model servers. What you can't prove without
  them goes to the held-back list, with the reason. A skipped test is not a pass.
- Docker is fine. Let it choose the port (`-p 127.0.0.1::5432`). If it is off, run
  `docker desktop start`. Everything you start is removed after the run.
- `$PR_REVIEW_DIR/review.md`, if it exists, is the last result, for an older head. On a first
  review, check its findings again on this head, then review the new commits. With `again`, a
  finding in it that he did not post is one that he cut: don't raise it again.
- With `again`, follow <followup>, but write "ready to approve" instead of approving.
- Do it all in this one turn. Wait for the agents and background commands that you start.
- The first line of the answer is only `approve`, `<n> comments` or `<n> still open`. Then
  <present>.

When Miguel writes in this session he is back, and this section no longer applies. The
clean-up has then removed the containers, temporary files and virtual environments of the run.
</unattended>

<gather>
First check out the PR branch in the repo itself, so Miguel can read the code in his editor:
`gh pr checkout <n>`. If the working tree is dirty, stop and ask. Run every check on the
head in this checkout. For the merge-base run, use `git show <base>:<path>`, or a detached
worktree in the scratchpad that you remove when the review is done.

Read before judging:

- `gh pr view <n> --json title,body,additions,deletions,changedFiles,commits,statusCheckRollup,reviewDecision`
- `gh pr diff <n>` — the full diff
- `gh api repos/<org>/<repo>/pulls/<n>/comments` — existing threads. Never re-raise a point
  someone already made, and never duplicate your own earlier comment.
- `gh api repos/<org>/<repo>/compare/<base>...<head>` — the merge base, needed below.
- The repo's `CLAUDE.md` / `AGENTS.md`, and any ADR or design doc the PR cites. A PR that
  contradicts the document it claims to implement is a real finding and an easy one to miss.

The PR body is a claim, not evidence. Check what it says against what the diff does.
</gather>

<lenses>
Run both. Findings from both compete for the same three slots.

1. Correctness and design — does it do what the body claims? Silent failures, config that
   looks load-bearing but is inert, anything contradicting the project's own docs.
2. Over-engineering — invoke the `ponytail-review` skill and apply its lens to the diff.

Do not restate ponytail-review's rules here. Call it.
</lenses>

<verification_gate>
The rule that matters. A finding you have only read is a hypothesis. Run something that
proves it before it reaches Miguel.

Worked examples from the review this skill was distilled from:

- Claim: a Compose override's `build: null` prevents a rebuild.
  Proof: merged the override with `docker compose config` and watched the build block
  survive. It was a no-op, and `!reset null` was the fix.
- Claim: a new module-level import makes a config module require full env validation.
  Proof: imported it under `env -i` from a cwd with no `.env`, on both revisions. Clean on
  the base, ValidationError on the branch.
- Claim: a documented `docker run ... nvidia-smi` would fail because the image sets an
  ENTRYPOINT. Proof: read `entrypoint.sh`. It `exec`s its argument. The claim was wrong and
  died before it was ever written down.

Then place the finding in time. Run the same check at the merge base:

- broken only on the branch — the PR introduced it, report it
- broken on both — pre-existing, say so plainly and do not hold it against the author

Anything you cannot prove drops to the held-back list. Never ship a plausible-but-unproven
finding.
</verification_gate>

<selection>
Three comments maximum. Fewer is fine. Zero is fine.

Ships: design-level problems, and things that are factually wrong.
Does not ship: style, naming, nits, editorial preference, anything already raised.

Everything cut goes to a held-back list for Miguel, one line each, so he can promote one if
he disagrees with the cut.
</selection>

<voice>
The comments go out as Miguel. Match him:

- all lowercase, ONE sentence, at that length on the first draft, not after trimming
- lead with the fix, not the mechanism: defect, arrow, remedy, stop.
  Canonical: `build: null` does nothing -> use `build: !reset null` to prevent a cpu build.
- declarative, not question-form. `imo` and "we should maybe" carry an opinion
- name the concrete alternative in backticks
- prefer an additive fix over a removal — "keep it, add the knob / add the caveat" beats
  "take it out". He has corrected this twice.
- spell out "section 2", never the section symbol
- no headers, severity labels, emoji, or praise padding

The proof and the reasoning never go in the comment. They go to Miguel below.
</voice>

<present>
Show him, then stop.

Per drafted comment: the `file:line` anchor, the comment text, and one line on why it
matters — the proof from <verification_gate> belongs here. Then the held-back list.

Do not post. Do not approve. Posting without an explicit go-ahead is a hard stop.
</present>

<post>
Only after he says to.

1. Re-read the head first: `gh api repos/<org>/<repo>/pulls/<n> --jq .head.sha`
   Shared branches get force-pushed mid-review; this has bitten twice. If it moved,
   re-verify the findings against the new tip before posting anything.
2. One POST per comment, standalone and inline:
   `gh api --method POST repos/<org>/<repo>/pulls/<n>/comments --input <file>.json`
   with `commit_id`, `path`, `line`, `side: RIGHT`, `body`. Payload via `--input` so nothing
   in the body gets shell-interpolated.
3. Anchors must be added or in-hunk context lines of the diff. An unchanged line outside a
   hunk 422s the whole POST.

Never a batched `/reviews` POST. Never a summary comment. He has rejected both explicitly.
</post>

<followup>
Entered by `/review <name> again`, or by him asking to check again.

1. Re-fetch the PR and update the checkout to the new head (`gh pr checkout <n>`). Compare
   the head to what you last saw and read whatever commits landed.
2. Verify each claimed fix the way you verified the finding — run it, do not read it. A diff
   that looks right is still a hypothesis.
3. Classify every comment you left:
   - fixed
   - fixed, but it introduced something new — a fresh finding, same gates apply
   - not addressed
   - turned out pre-existing, not theirs to fix
4. Everything addressed, approve with an empty body:
   `gh pr review <n> --approve --body ""`
   No "lgtm". If an approval already exists carrying a body, clear it:
   `gh api --method PUT repos/<org>/<repo>/pulls/<n>/reviews/<id> -f body=""`
5. Otherwise draft one new comment under the same gates, present it, and stop.

Report what you verified, not what you assumed. Say plainly when something is pre-existing
rather than the author's doing.
</followup>

<cleanup>
When the review is done, remove what it started: containers with `docker rm -fv` (without
`-v` their volumes stay on disk), images it pulled, servers, worktrees, virtual environments.
Leave what was there before.
</cleanup>

<success_criteria>
- The PR was found from a bare first name
- Every shipped finding was proven by running something, and dated against the merge base
- Three comments or fewer, one lowercase sentence each, leading with the fix
- Nothing was posted or approved without an explicit go-ahead
- The head SHA was re-checked immediately before posting
- Comments went out as separate inline POSTs, with no summary comment
- Nothing that the review started is still there
</success_criteria>
