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
| `herdr/` | herdr config: agents that need you come first, a jump key, and a review tab that opens when Claude edits a repo |
| `shell.zsh` | Starts `claude` at max effort |
| `skills/` | My skills: commit, create-pr, herdr, jira-issue-to-merge, orchestrate-topics, review, simple-english, sync-main |
| `skills-archive/` | Skills I no longer use |

## Use

Copy what you want into `~/.claude`.

- Read `settings.json` before you copy it. It sets auto mode, skips the auto-mode prompt, adds a "clear context" option to the plan menu, and runs hooks that need `rtk` and `herdr`.
- `settings.json` and `herdr/config.toml` call scripts in `~/.config/herdr/scripts/`. Copy `herdr/` to `~/.config/herdr/`, move `reviewr.toml` to the place that its first lines name, and run `herdr plugin install persiyanov/herdr-reviewr`.
- `CLAUDE.md` uses the `ponytail` skill: `npx skills add DietrichGebert/ponytail --global`.
- Some parts need `gh`, `uv`, `jq`, `bc`, `rtk` or `herdr`. Skills that use Jira, Notion or Slack need those plugins.
- `skills/jira-issue-to-merge/references/repo.md` is an empty template. Fill it in for your repo.

## Reviews in advance

`skills/review/scripts/pr-review` is an hourly macOS job. It asks GitHub which PRs of your colleagues are ready: open, not approved, nothing pushed for an hour. It runs the `review` skill on each, one at a time, in a herdr tab. You read the result, press Enter to open the session, and decide what to post. The job itself never posts, approves or pushes, and it removes the containers, images and processes that a review leaves behind.

1. Copy `skills/review/` and `scripts/progress-pane` to the same places in `~/.claude`. Check the full paths at the top of the three wrappers in `bin/`, and the model in `scripts/pr-review`.
2. Create `~/.claude/skills/review/repos.txt`. One repo per line: its name on GitHub, then the folder of your checkout.

   ```
   your-org/your-repo   ~/code/your-repo
   ```

3. Test it with `scripts/pr-review --selftest`, then `scripts/pr-review tick --dry-run`.
4. Switch it on:

   ```bash
   cp ~/.claude/skills/review/pr-review.plist ~/Library/LaunchAgents/local.pr-review.plist
   launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/local.pr-review.plist
   ```

- Pause: `touch ~/.local/state/pr-review/paused`. Delete the file to go on.
- Remove: `launchctl bootout gui/$(id -u)/local.pr-review`, then delete that plist and `~/.local/state/pr-review`.
- The wrappers stop mistakes. They are not a sandbox: only use this on repos whose authors you trust.
