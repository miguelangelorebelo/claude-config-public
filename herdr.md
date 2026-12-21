# herdr

This session runs inside herdr (HERDR_ENV=1). Use herdr without being asked. Load the `herdr` skill before your first herdr command: it is the authority for the CLI.

## One level per job

| Job | Where | How |
|---|---|---|
| You | your tab | — |
| Sub-agent (writes files, runs commands, or runs more than a few minutes) | its own tab `└ <name>` | `~/.claude/scripts/herdr-agent start <name> <brief-file>` with the Bash tool's `run_in_background: true`. The task notification fires when it is done or blocked. Read its report with `herdr-agent read <name>`. |
| Terminal: port-forward, dev server, watcher, long test or build, container logs | one `└ terminals` tab per session | First terminal: `herdr tab create --workspace "$HERDR_WORKSPACE_ID" --cwd "$PWD" --label "└ terminals" --no-focus`. Its pane is `.result.root_pane.pane_id`. Later terminals: `herdr pane split <a pane of that tab> --direction down --cwd "$PWD" --no-focus`. Run with `herdr pane run <pane> "<cmd>"`. |
| Read-only lookup that ends in a minute or two (search, docs, web) | built-in Agent tool | — |

The `└ terminals` tab overrides the herdr skill's default of a sibling pane in the current tab. The skill stays the authority for CLI syntax.

A sub-agent that starts its own agents gets them as panes in its tab: herdr-agent does that by itself. Brief files go in your scratchpad.

## Review

Your edits to a repo open its `review` tab (reviewr) in this workspace by themselves. To show a diff, point the user to that tab (`ctrl+b d`). Never open VS Code or `code --diff` for a review.

## Tidy

- Close what you created when its work is done: `herdr-agent close <name>`, `herdr pane close <pane>`, and the `└ terminals` tab with `herdr tab close <tab>`. Never touch tabs or panes you did not create.
- Never answer a sub-agent's permission or question dialog yourself: read its screen and ask the user.
