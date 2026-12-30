# claude-config-public

My Claude Code user setup (`~/.claude`), shared as an example. Take what you like.

Company-specific files and my auto-memory are not in this repo.

## Contents

| Path | What |
|---|---|
| `CLAUDE.md` | Global instructions: coding, git, pull requests |
| `RTK.md` | How to use `rtk`, a CLI proxy that makes tool output shorter |
| `herdr.md` | How agents use `herdr` tabs and panes. A SessionStart hook loads it |
| `settings.json` | Hooks (rtk, herdr, macOS notifications), status line, plugins, model and effort, permissions |
| `statusline.sh` | Status line script (needs `jq`, `bc`, `git`) |
| `hooks/` | herdr hooks: agent state and session context |
| `scripts/` | `herdr-agent` starts Claude agents in herdr tabs · `progress-pane` shows a live markdown file in a pane |
| `skills/` | My skills: commit, create-pr, herdr, jira-issue-to-merge, orchestrate-topics, review, simple-english, sync-main |
| `skills-archive/` | Skills I no longer use |

## Use

Copy what you want into `~/.claude`.

- Read `settings.json` before you copy it. It sets auto mode, skips the auto-mode prompt, adds a "clear context" option to the plan menu, and runs hooks that need `rtk` and `herdr`.
- Some parts need `gh`, `uv`, `jq`, `bc`, `rtk` or `herdr`. Skills that use Jira, Notion or Slack need those plugins.
- `skills/jira-issue-to-merge/references/repo.md` is an empty template. Fill it in for your repo.
