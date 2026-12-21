# Write guard

<purpose>
The guard stops each session of the repo from writes to outside systems: commits, pushes, PRs, issues, tracker changes, chat posts and doc pages. Agents write drafts instead. For each write that the user asks for, only the rules that the write needs are lifted. The agent that drafted the write makes it. Then the rules are restored.

Claude Code deny rules do the work. They live in `<repo>/.claude/settings.local.json`, which git must ignore (`.git/info/exclude`). Below, `<S>` is the absolute path of this file. Two facts were tested:
- The rules apply to each session of the repo, also to a session that starts in one of its git worktrees.
- Claude Code reloads the file in running sessions. In practice, an agent pushed after a lift without a restart.
</purpose>

<who_runs_it>
By default, the user runs `init`, `lift` and `restore` with a `!` line in your session. When the user allows it, you run `lift` and `restore` yourself. Record that permission in DECISIONS.md, with the user's words. `init` stays with the user.

In both cases, you prepare and test each line, and you run `status` after each step. Never edit the settings file by hand: the auto-mode check can block a settings edit. If a prompt or the check stops your command, give the user the `!` line. Topic agents never run the guard: a session that can lift its own guard has no guard. You never make the write: the agent that drafted it makes it after `[GO]`.
</who_runs_it>

<the_rules>
`<lab>/_shared/deny-rules.txt` holds one rule per line. The template has the git and GitHub rules. Add each tool of your session that writes outside the machine:
- Read your tool list, the deferred tools included. Find each MCP tool that creates, edits, deletes, moves, sends, posts, comments, transitions or runs a write. Also find the built-in tools that publish or schedule (for example a tool that publishes a page or creates a remote routine).
- Use the exact tool names. For example (the names change with each install): `mcp__<tracker>__createIssue`, `mcp__<tracker>__transitionIssue`, `mcp__<docs>__update_page`, `mcp__<chat>__send_message`.
- If a hook rewrites commands with a prefix (for example `rtk git commit`), deny the rewritten form too.
</the_rules>

<limits>
Deny rules match the start of a command. These results were tested:

| Rule | Command | Result |
|---|---|---|
| `Bash(git status:*)` | `git -C <worktree> status` | runs: an option before the subcommand passes the rule |
| `Bash(git status:*)` | `cd <worktree> && git status` | denied: Claude Code checks each part of a compound command |
| `Bash(git -C:*)` | `git -C <worktree> log` | denied |

So:
- The template denies the options that come before a subcommand: `git -C`, `git -c`, `gh -R` and `gh --repo`. Run git in a worktree as `cd <worktree> && git …`. Put `-R` after the `gh` subcommand (`gh pr view 12 -R owner/repo`).
- `gh api` is a gap. `gh api <path> -X POST` and `gh api <path> -f key=value` (an implicit POST) pass the `gh api -X` rule. RULES.md allows `gh api` only for reads. For a strict guard, deny `Bash(gh api:*)`.
- `curl` and other HTTP clients can write to an outside API. The guard does not see them. RULES.md forbids them for writes.
- The guard backs up the agent rules in RULES.md. It does not replace them.
- A lift applies to each session of the repo, not to one agent. Keep the lift short, and send `[GO]` only to the agent that has the task.
- Agree the scope with the user at setup. For example, some programs allow local commits and block only pushes, PRs and posts.
</limits>

<script>
`scripts/guard.py` changes only `permissions.deny` of the settings file. It prints the deny count before and after each change.

| Command | Who | What it does |
|---|---|---|
| `guard.py <S> status` | you | Prints the count, and the lifted rules when a lift is active. Exits 1 if `<S>` does not exist. |
| `guard.py <S> init <rules-file>` | the user | Adds each rule of the file that is not in the list yet. It stops while a lift is active. |
| `guard.py <S> lift '<rule>' ...` | the user, or you when the user allows it | Removes these exact rules. If one name is not in the list, nothing changes. |
| `guard.py <S> restore` | the user, or you when the user allows it | Writes the full deny list back, checks it, and removes the backup. |

How the backup stays correct:
- The first lift saves the full deny list in `<S>.guard-backup`. A second lift keeps that backup, so the backup always holds the full list.
- Restore writes the list back from the backup. The other keys of the file stay as they are, for example the allow rules that the user added during the lift.
- Use absolute paths in each line, because the shell of your session can be in another folder.
- Test each line on a scratch copy first: `cp <S> <scratch>/settings.json`, then run the same command on the copy.
- `python3 ~/.claude/skills/orchestrate-topics/scripts/guard.py --selftest` tests the script on temporary files.
</script>
