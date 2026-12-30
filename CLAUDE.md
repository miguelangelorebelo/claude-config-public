# Global Conventions

Jira instance: `<your-site>.atlassian.net`.

## Coding

- Package manager: `uv` — always `uv run`, `uv add`, `uv sync`. Never pip.
- Linter/formatter: `ruff` — run `ruff format .` and `ruff check --fix .` before committing
- All imports absolute (no relative imports)
- Async-first patterns (FastAPI, async/await)
- On coding tasks, use the `ponytail` skill at the `lite` level (`/ponytail lite`)
- Remove throwaway containers with `docker rm -fv`: without `-v`, their volumes stay on disk

## Plans

- The user approves a plan and clears the context in one step, so the plan is the whole handoff: decisions, facts already checked, files, commands, checks, and the skill to load first
- List rules from rejected plans as step 1: save them to memory
- After approval, start the work: no handoff notes, no resume prompt, no stop. Gates on diffs, commits and posts still apply

## Git

- Commit format: `type(scope): description` — single-line only, lowercase verb, no period, under 80 chars
- Types: `feat`, `fix`, `refactor`, `perf`, `style`, `test`, `docs`, `build`, `ci`, `chore`, `revert`
- Branch naming: `{JIRA-KEY}-{number}-description` (e.g., `PROJ-5070-add-login`)
- **Never** add `Co-Authored-By` or any AI attribution footer to commits
- **Never** add "Generated with Claude Code" or similar attribution to PRs or any artifacts
- Never use `--no-verify` to skip hooks
- Never amend existing commits — always create new ones
- When the user says changes are already staged, commit only staged content — do not run `git add`

## Pull Requests

- Title format: `JIRA-KEY [scope]: title` (max 72 chars, scope optional)
- Always check for `.github/PULL_REQUEST_TEMPLATE.md` and follow it exactly
- Always link the Jira ticket in the PR body
- Create PRs as drafts by default
- Lead with WHY (motivation), not WHAT (the diff shows what changed)
- When posting PR comments with implementation plans, include full detail — never condense

## Project Setup Convention

A well-configured repo should have:
- `CLAUDE.md` — project overview, commands, architecture, key locations
- `.claude/settings.local.json` — repo-specific permissions
- `.github/pull_request_template.md` — PR template
- `.pre-commit-config.yaml` — local hooks (ruff, gitleaks)
- `README.md` — architecture, usage, API reference
- Project-specific skills in `.claude/skills/` when needed

## herdr

- Inside herdr (`HERDR_ENV=1`) a SessionStart hook loads `~/.claude/herdr.md`. Follow it without being asked: sub-agents in their own tabs (`~/.claude/scripts/herdr-agent`), terminals in one `└ terminals` tab, diffs in the workspace's `review` tab (`ctrl+b d`), never VS Code.

## Notion Release Management

To use `/update-notion-release` in a repo, copy `~/.claude/skills-archive/update-notion-release/`
into its `.claude/skills/` and add this line to its CLAUDE.md:
```
notion_release_page_id: <hex-page-id>
```

@RTK.md
