---
name: sync-main
disable-model-invocation: true
description: Switch to the repo's default branch and pull the latest changes so new work starts from a clean, up-to-date base. Use when the user says "sync main", "go to main and pull", "get latest", "update main", "start new work", or any variation of refreshing the default branch.
---

<objective>
Get the local repo onto its default branch (usually `main`) and fast-forward it to the remote, so the user can branch off the latest code. Never silently discard the user's work.
</objective>

<process>
## Step 1: Detect state
Run these together:
- `git rev-parse --abbrev-ref HEAD` — current branch
- `git status --short` — uncommitted changes
- `git symbolic-ref --quiet --short refs/remotes/origin/HEAD` — the default branch (e.g. `origin/main` → `main`). If this fails (HEAD not set), run `git remote set-head origin --auto` once, then retry. Fall back to `main` only if detection still fails.

## Step 2: Guard uncommitted work
- **Untracked files** (`??`): safe — they survive a checkout and pull. Ignore them.
- **Staged or modified tracked files**: STOP. Do not checkout or pull. Show the user the dirty files and ask whether to commit, stash, or discard before proceeding. Losing their work is not acceptable.

## Step 3: Switch and pull
Once the tree is safe:
```
git checkout <default-branch>   # skip if already on it
git fetch --all --prune
git pull --ff-only
```

## Step 4: Handle divergence
If `git pull --ff-only` fails because local and remote diverged, do NOT force or reset. Report that the local default branch has commits not on the remote, show `git log --oneline origin/<branch>..<branch>`, and ask how the user wants to reconcile.
</process>

<output>
Report concisely: which branch you're on, that it's up to date with the remote (or how many commits were pulled), and any untracked files left in place. Don't narrate each command.
</output>
