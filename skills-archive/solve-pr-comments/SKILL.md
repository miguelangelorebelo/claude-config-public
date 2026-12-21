---
name: solve-pr-comments
description: Resolve PR review comments end-to-end — assess, fix, commit, and reply. Use when the user has received code review feedback, wants to address reviewer comments, fix review issues, handle PR review threads, resolve review threads, or respond to PR discussions. Triggers on "fix review comments", "address PR feedback", "handle reviewer comments", "resolve PR threads".
argument-hint: [PR-number]
---

<essential_principles>
Follow project commit conventions from CLAUDE.md (global and project-level) — especially single-line commit format with no attribution footers.

This skill has distinct phases with user confirmation gates. Never skip an assessment or proceed to fixes without user approval.
</essential_principles>

<objective>
Help the PR author resolve code review comments: assess each thread critically, implement fixes via fixup commits, draft human-sounding replies, push, and resolve threads.
</objective>

<quick_start>
If `$ARGUMENTS` is provided, use it as the PR number. Otherwise detect from current branch:

```bash
gh pr view --json number,headRefName,baseRefName,url
```

Save the base branch for rebase later.
</quick_start>

<process>
## Step 1: Fetch all comments and threads

Use `--paginate` on every `gh api` call. Pipe through `jq` immediately to keep context small:

```bash
gh api --paginate /repos/{owner}/{repo}/issues/{number}/comments \
  | jq '[.[] | {id, body, user: .user.login, created_at}]'

gh api --paginate /repos/{owner}/{repo}/pulls/{number}/comments \
  | jq '[.[] | {id, body, path, line, original_line, position, in_reply_to_id, diff_hunk: (.diff_hunk | .[0:500]), user: .user.login, created_at}]'

gh api --paginate /repos/{owner}/{repo}/pulls/{number}/reviews \
  | jq '[.[] | {id, body, state, user: .user.login}]'
```

Reconstruct threads:
1. Find root inline comments (no `in_reply_to_id`)
2. Attach replies by matching `in_reply_to_id` to `id`
3. Sort replies chronologically
4. Treat review bodies with non-empty `body` as standalone threads
5. Treat PR-level comments from `/issues/comments` as their own threads

## Step 2: Filter and classify

Present a summary:

```
**PR #94 — 7 review threads total**
- 6 resolved (already handled)
- 1 unresolved — needs action
```

**Bot comments** (login ending in `[bot]`): group separately, ask user whether to address or skip.

For each thread, determine status:
- **Unresolved, no author reply** — needs action
- **Unresolved, has back-and-forth** — read full thread, last message determines what is needed
- **Outdated** (position is null or diff hunk no longer matches) — still assess, the feedback may still apply
- **Resolved** — skip unless user asks to revisit

If no unresolved threads exist, report "No unresolved comments to address" and stop.

## Step 3: Critically assess each thread

**Do not skip or abbreviate this step.**

For each unresolved thread:
1. Read the full conversation, file context, and diff hunk
2. Assess critically — is the reviewer right? Has the conversation evolved?
3. Identify the original commit: `git log --oneline -- <file>` or `git blame -L <line>,<line> <file>`
4. Categorize with a recommended action:
   - `fix-needed` — reviewer is correct, code must change
   - `already-addressed` — resolved in a prior commit
   - `disagree` — reviewer is wrong or approach is intentional
   - `clarification` — no code change needed, just explanation
   - `acknowledge` — non-actionable observation or converged agreement

For multi-message threads, base assessment on the **latest state**.

Present every thread in this format:

```
### Thread: {file}:{line} — {one-line summary}
**Reviewer**: {username}
**Conversation**: {summary of full back-and-forth}
**Verdict**: `{category}`
**Reasoning**: {why}
**Action**: {what will be done}
**Target commit**: {SHA} (only for fix-needed)
```

**Ask**: "Does this assessment look right? Any comments you want to handle differently?"

**Do not proceed until the user confirms.**

## Step 4: Implement fixes

Evaluate commit history:

```bash
git log --oneline $(git merge-base HEAD origin/<base-branch>)..HEAD
```

**Clean history** (logical commits): use fixup workflow.
**Messy history** (WIP commits, reverts): ask user whether to squash first.

For each `fix-needed` comment, one at a time:
1. Read the relevant file(s)
2. Propose the specific change
3. Wait for confirmation
4. Apply the change
5. Stage and create a fixup commit: `git commit --fixup=<original-SHA>`

After all fixes, squash fixups:

```bash
GIT_SEQUENCE_EDITOR=true git rebase --interactive --autosquash $(git merge-base HEAD origin/<base-branch>)
```

If rebase has conflicts: resolve them, `git add`, `git rebase --continue`. If unrecoverable: `git rebase --abort` and suggest normal commits instead.

Verify:

```bash
git log --oneline $(git merge-base HEAD origin/<base-branch>)..HEAD
```

## Step 5: Draft replies

**Re-fetch commit log now** — SHAs change after rebase:

```bash
git log --oneline $(git merge-base HEAD origin/<base-branch>)..HEAD
```

Read references/reply-tone-guide.md for tone rules and reply templates.

Present all drafted replies grouped by thread. **Do not post or push yet.**

**Ask**: "Ready to push and post these replies?"

## Step 6: Push and post (only after confirmation)

```bash
git push --force-with-lease
```

Post inline replies:

```bash
gh api --method POST /repos/{owner}/{repo}/pulls/{number}/comments/{comment_id}/replies \
  -f body="reply text"
```

Post PR-level replies:

```bash
gh api --method POST /repos/{owner}/{repo}/issues/{number}/comments \
  -f body="reply text"
```

Resolve addressed threads via GraphQL:

```bash
gh api graphql -f query='
  query {
    repository(owner: "{owner}", name: "{repo}") {
      pullRequest(number: {number}) {
        reviewThreads(first: 100) {
          nodes {
            id
            isResolved
            comments(first: 1) {
              nodes { databaseId }
            }
          }
        }
      }
    }
  }
'

gh api graphql -f query='
  mutation {
    resolveReviewThread(input: {threadId: "<node_id>"}) {
      thread { isResolved }
    }
  }
'
```
</process>

<success_criteria>
- All unresolved threads assessed and categorized
- User confirmed assessment before any code changes
- Fixes applied via fixup + autosquash rebase
- Replies drafted in natural, human tone
- User confirmed before posting
- Branch force-pushed with --force-with-lease
- Replies posted and threads resolved
</success_criteria>
