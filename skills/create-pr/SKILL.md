---
name: create-pr
description: Create or update a GitHub PR with Jira linking and template compliance. Use when the user says "create PR", "open PR", "make PR", "push and create PR", "update PR", or any variation of preparing changes for review.
argument-hint: [PR-number-to-update]
---

<objective>
Create a draft GitHub PR for the current branch. Extracts the Jira ticket from the branch name, fetches ticket context, loads the repo's PR template, and produces a well-structured PR. Also handles updating existing PRs.
</objective>

<quick_start>
If `$ARGUMENTS` contains a PR number, this is an update — skip to the update section.
Otherwise, create a new PR starting from Phase 1.
</quick_start>

<process>
## Phase 1: Prerequisites

Check for uncommitted changes:

```bash
git status --porcelain
```

If there are uncommitted changes, invoke the `/commit` skill first.

## Phase 2: Verify branch state

Detect the default branch:

```bash
gh repo view --json defaultBranchRef --jq '.defaultBranchRef.name'
```

Review what will be included:

```bash
git log <default-branch>..HEAD --oneline
git diff <default-branch>...HEAD --stat
```

If there are no commits beyond the default branch, abort and warn.

Ensure the branch is pushed:

```bash
git push origin $(git rev-parse --abbrev-ref HEAD) 2>/dev/null
```

## Phase 3: Extract context

Get the branch name and extract the Jira ticket key:

```bash
git branch --show-current
```

Extract ticket ID by matching `^([A-Z]+-\d+)` in the branch name (works for any Jira project key).

If a ticket key is found, fetch it:

```bash
acli jira workitem view <KEY>
```

Or via Atlassian MCP plugin: `mcp__plugin_atlassian_atlassian__getJiraIssue` with the key.

Extract: summary (title), description, acceptance criteria, status, labels.

If no ticket key is found in the branch name, skip Jira context and note "no Jira ticket linked" in the PR body.

## Phase 4: Load PR template

Search for the project's PR template in standard locations:

```bash
cat .github/PULL_REQUEST_TEMPLATE.md 2>/dev/null || \
cat .github/pull_request_template.md 2>/dev/null || \
cat docs/pull_request_template.md 2>/dev/null || \
cat PULL_REQUEST_TEMPLATE.md 2>/dev/null || \
echo "NO_TEMPLATE_FOUND"
```

**If a template is found:**
- Use it as the exact structure for the PR description
- Read HTML comments (`<!-- ... -->`) inside the template — they are instructions for what to write
- Fill every section from the diff, commit history, and Jira context
- File lists must match `git diff <default-branch>...HEAD --stat` exactly
- Keep the template's formatting — do not add, remove, or reorder sections
- Check applicable boxes in checkbox sections
- Strip the comment instructions from the final output

**If no template is found**, use this fallback:

```markdown
## Summary
Why this change exists — the motivation, not a file list.

## Key Changes
- Area A: what changed
- Area B: what changed

## Test Plan
- [ ] Unit tests pass
- [ ] Manually verified X

Jira: [KEY](https://<your-site>.atlassian.net/browse/KEY) — ticket title
```

## Phase 5: Write the PR

**Title**: `JIRA-KEY [scope]: title`
- Use the ticket ID from Phase 3
- Scope is optional — use when it adds clarity
- Max 72 characters
- No AI attribution

**Body**: Follow the template from Phase 4. Lead with WHY, not WHAT.

## Phase 6: Create the PR

```bash
gh pr create --draft --base <default-branch> --title "JIRA-KEY [scope]: title" --body "$(cat <<'EOF'
[PR body here]
EOF
)"
```

PRs are created as **draft** by default.

## Phase 7: Verify

```bash
gh pr view --json number,url,title,isDraft
```

Confirm the PR was created and share the URL.
</process>

<update_existing_pr>
## Updating an Existing PR

If `$ARGUMENTS` contains a PR number:

```bash
gh repo view --json owner,name --jq '"\(.owner.login)/\(.name)"'
gh pr view <number> --json body,title
```

Re-read the current PR body first to preserve content you are not changing.

```bash
gh api -X PATCH repos/{owner}/{repo}/pulls/<number> \
  -f title='JIRA-KEY [scope]: updated title' \
  -f body="$(cat <<'EOF'
Updated description here
EOF
)"
```
</update_existing_pr>

<success_criteria>
- PR created as draft targeting the default branch
- Title follows `JIRA-KEY [scope]: title` format
- Jira ticket linked in the body
- PR template followed exactly (if one exists)
- No AI attribution anywhere
- URL shared with the user
</success_criteria>
