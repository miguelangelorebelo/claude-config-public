---
name: update-notion-release
description: Append a dated release entry to a project's Notion release management page based on PR and git context. Use when the user says "update notion release", "notion release", "sync release", or wants to log a release update to Notion.
---

<objective>
Gather git and PR context from the current repo, then append a dated release management entry to the project's Notion page. The Notion page ID is read from the project's CLAUDE.md.
</objective>

<quick_start>
Look for `notion_release_page_id:` in the project's CLAUDE.md. If not found, ask the user for the page ID.
</quick_start>

<process>
## Step 1: Discover Notion page ID

Read the project's CLAUDE.md and search for:

```
notion_release_page_id: <hex>
```

If not found, ask the user: "What is the Notion release management page ID for this project?"

## Step 2: Gather context (run in parallel)

```bash
git log --oneline -20
git branch --show-current
git log main..HEAD --oneline 2>/dev/null || git log --oneline -10
```

Check for an open PR on the current branch:

```bash
gh pr view --json title,body,number,url,state,commits 2>/dev/null
```

Read `README.md` for current project state context.

## Step 3: Fetch current Notion page

Use `mcp__plugin_Notion_notion__notion-fetch` with the page ID from Step 1.

Read the page to find the date of the most recent entry (look for the topmost `## YYYY-MM-DD` heading).

## Step 4: Check if update is needed

```bash
git log --oneline --since="<last-entry-date>"
```

If there are no new commits since the last entry, report "Release management is up to date" and stop.

If today's date already has an entry at the top of the page, skip — already up to date for today.

## Step 5: Synthesize release entry

Draft a concise dated section covering:

- **Date**: today's date (from `currentDate` in system context)
- **Branch / Active work**: current branch name and what it targets
- **PR** (if open): `PR #N: title` with URL
- **Recent commits**: summary of what changed since last entry, grouped by theme
- **Implementation status**: what is complete vs in progress (inferred from code state)
- **Next steps**: inferred from open TODOs, branch name, or commit direction

Keep it factual and brief — this is a release log entry, not an essay.

## Step 6: Append to Notion

Use `mcp__plugin_Notion_notion__notion-update-page` with the page ID to **prepend** the new dated section to the page.

Structure: a heading (the date) followed by bullet points for each category above.

**Never overwrite existing content — always prepend so the page preserves history.**
</process>

<success_criteria>
- Notion page ID found (from CLAUDE.md or user)
- Release entry reflects current git/PR state accurately
- Entry prepended to Notion page (existing content preserved)
- Entry is dated and factual
</success_criteria>
