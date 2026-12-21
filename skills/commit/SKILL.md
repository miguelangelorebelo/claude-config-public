---
name: commit
description: Format, lint, and commit changes following conventional commits, then push. Use when committing code, staging changes, or the user says "commit", "push", or "/commit".
argument-hint: [message or --fixup=SHA]
---

<objective>
Auto-format, lint-fix, stage, and commit changes with a conventional commit message, then push to the current branch. Handles pre-commit hook flows, MM status files, and fixup commits.
</objective>

<quick_start>
Parse `$ARGUMENTS`:
- If a message is provided, use it as the commit description
- If `--fixup=SHA` is provided, create a fixup commit targeting that SHA
- If empty, infer everything from the diff
</quick_start>

<process>
## Step 1: Check staged state

```bash
git diff --cached --name-only
```

- **If files are staged**: respect them — do not run `git add`. The user staged intentionally.
- **If nothing is staged**: proceed to Step 2 to lint then stage everything.

Check for `MM` status (staged + unstaged changes in the same file):

```bash
git status --short
```

If any file shows `MM`, re-stage those files before committing:

```bash
git add <MM-files>
```

## Step 2: Lint and format (only when nothing was pre-staged)

```bash
ruff format . 2>/dev/null; ruff check --fix . 2>/dev/null
```

If ruff is not available (non-Python repo or not installed), skip silently.

Stage all changes, excluding secrets:

```bash
git add -A
git reset HEAD -- .env .env.* credentials.json *.pem 2>/dev/null
```

## Step 3: Read the diff

```bash
git diff --staged
```

If the diff is empty, report "Nothing to commit" and stop.

## Step 4: Infer type and scope

**Type** — infer from changes:
- New files in tools/, services/, routes/, endpoints/ → `feat`
- Bug fix patterns (null checks, error handling, off-by-one) → `fix`
- Restructuring without behavior change → `refactor`
- `.md` files only → `docs`
- Test files only → `test`
- CI/CD files (.github/, Dockerfile, Makefile) → `ci`
- Config files (pyproject.toml, ruff.toml, .pre-commit-config.yaml) → `chore`
- Performance improvements → `perf`

**Scope** — infer from file paths:
- Workspace monorepo (multiple `pyproject.toml` or `apps/` + `packages/` dirs): derive scope from the top-level workspace directory name (e.g., `apps/explore-api/` → `explore-api`)
- Flat repo: derive from the primary changed directory (e.g., `src/deployment/` → `deployment`, `src/client/` → `sdk`)
- Changes spanning many areas: omit scope entirely

## Step 5: Commit

If `$ARGUMENTS` contains `--fixup=SHA`:

```bash
git commit --fixup=<SHA>
```

Otherwise, generate a conventional commit message:

```bash
git commit -m "type(scope): description"
```

Rules:
- Single-line only — no body, no footer, no heredoc
- Start description with lowercase verb, no period, under 80 chars total
- No `Co-Authored-By`, no attribution tags of any kind
- If user provided a message in `$ARGUMENTS`, use it as the description verbatim

## Step 6: Handle pre-commit hooks

Hooks (ruff, commitizen, gitleaks) run before git records the commit. A hook that fixes files exits non-zero, so the commit does not happen.

If the hook output says it modified files: re-stage only the files staged in Step 1 or Step 2 and run the same `git commit` again. Never `--amend`: the failed commit does not exist, so an amend rewrites the previous commit.

If a hook fails for any other reason: report the error and stop. Do not use `--no-verify`.

## Step 7: Push

```bash
git push origin $(git rev-parse --abbrev-ref HEAD)
```

If push fails due to upstream divergence, report the error — do not force-push.
</process>

<success_criteria>
- Changes are formatted and lint-clean
- Commit message follows `type(scope): description` format
- No attribution footers in the commit
- Branch is pushed to remote
</success_criteria>
