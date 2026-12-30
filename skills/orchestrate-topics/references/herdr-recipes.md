# herdr recipes for the orchestrator

Invoke the `herdr` skill once per session, before the first herdr command. It is the authority for the CLI. Run `herdr <group>` (for example `herdr agent`) to see the syntax of the installed version. These recipes were tested with herdr 0.9.0 and Claude Code agents.

<contents>
1. Before the first command · 2. Launch a topic agent · 3. Watchers · 4. Read an agent · 5. The plan dialog · 6. Prompts and messages · 7. Effort and context · 8. Stop and close · 9. Errors

`<orch>` is your session name, `<lab>` is the lab folder, `$A` is the agent name.
</contents>

<before_first_command>
## 1. Before the first command

```bash
test "${HERDR_ENV:-}" = 1 || echo "STOP: not inside herdr"
echo "$HERDR_WORKSPACE_ID $HERDR_TAB_ID $HERDR_PANE_ID"    # where you are
herdr agent list                                            # the live agents and their names
```

- Run ListAgents to get your own session name. Agents send their messages to this name.
- Give `--workspace "$HERDR_WORKSPACE_ID"` and `--no-focus` to each `tab create`. Without them, herdr can use the workspace that the user looks at, and it moves the focus of the user.
- Read the ids from the JSON output. Do not guess them from the sidebar.
</before_first_command>

<launch>
## 2. Launch a topic agent

One agent = one tab = one Claude Code session. The herdr name, the session name (`-n`) and the tab label are the same.

```bash
R=$(git rev-parse --show-toplevel)     # the repo root: the write guard lives here
A=t1-auth                               # [a-z][a-z0-9_-]{0,31}, unique among the live agents
OUT=$(herdr tab create --workspace "$HERDR_WORKSPACE_ID" --label "$A" --cwd "$R" --no-focus)
TAB=$(printf '%s' "$OUT" | python3 -c "import sys,json;print(json.load(sys.stdin)['result']['tab']['tab_id'])")
PANE=$(printf '%s' "$OUT" | python3 -c "import sys,json;print(json.load(sys.stdin)['result']['root_pane']['pane_id'])")
herdr agent start "$A" --kind claude --pane "$PANE" --timeout 60000 -- -n "$A" --permission-mode plan --effort max --settings '{"showClearContextOnPlanAccept":false}'
herdr agent prompt "$A" "You are topic agent $A. The orchestrator is <orch>. Read <lab>/RULES.md, then <lab>/topics/01-auth/BRIEF.md. Plan first. Report only with SendMessage to <orch>."
echo "tab=$TAB pane=$PANE"
```

- Run the block in one Bash call. Shell variables do not survive between Bash calls.
- Start each agent in the repo root, never in its worktree. Git ignores the lab, so the lab exists only in the main tree. The agent edits its worktree by path. (The deny rules of the repo apply in its worktrees too. That was tested.)
- `--effort max` is the default for a topic agent, and `--effort xhigh` for an agent that a topic agent starts in a pane of its tab. Use another level only when the user asks for it.
- `--settings` hides the option "Yes, clear context …" in the plan dialog. The agent needs its brief and `RULES.md` after the approval, so its context must stay.
- The kickoff prompt only points to files. The brief holds the user's words and the task.
- Record `$TAB` and `$PANE` in the playbook (section 3).
- If `agent start` returns `agent_not_ready`, a dialog opened at startup. Read the screen (section 4), and ask the user before you answer it.
</launch>

<watchers>
## 3. Watchers

A watcher wakes you when an agent needs you. A plan dialog sends no message, so each agent that can reach a plan dialog needs a watcher.

```bash
herdr agent wait "$A" --until blocked     # with the Bash tool and run_in_background: true
```

- Start the watcher again after you handle each event.
- Stop the watcher (TaskStop) before the agent exits. A watcher on an exited agent fails and wakes you.
- `done` can show for a short time while the agent waits for its own subagents. Read the screen before you act. If the status line of the agent shows running agents or tasks (for example `← 2 agents`), the agent is not finished.
- A message from an agent (SendMessage) wakes you without a watcher.
</watchers>

<read>
## 4. Read an agent

```bash
herdr agent get "$A"                                          # agent_status: idle, working, blocked, done or unknown
herdr agent read "$A" --source visible                        # the screen now: the only source that works while blocked
herdr agent read "$A" --source recent-unwrapped --lines 200   # the recent output, when the agent is idle
```

If a long answer scrolled away, ask the agent to write it to a file and to send you the path.
</read>

<plan_dialog>
## 5. The plan dialog

When an agent exits plan mode, its status becomes `blocked`. Other dialogs also make it `blocked`, for example a permission prompt. Read the screen. Ask the user about a dialog that is not the plan dialog. The plan dialog shows the plan file (`~/.claude/plans/<slug>.md`). Read that file.

The options of the plan dialog were these. Read the screen each time, and pick the option by its text, because the options can change between versions:
1. Yes, and use auto mode
2. Yes, manually approve edits
3. Tell Claude what to change

| You want | Do |
|---|---|
| To approve | `herdr agent send-keys "$A" <the key of "Yes, and use auto mode">`. Then run the input check, and queue your notes: `herdr agent prompt "$A" "[APPROVED] <notes>"`. Claude Code holds the prompt until the current step ends, so the agent starts before it reads the notes. Send a change to the plan as `[FIX]` instead. |
| Changes | `herdr agent send-keys "$A" esc`. The agent stays in plan mode. Then run the input check, and send `[FIX] <the changes>`. |
| The answer of the user first | Leave the dialog open, and ask the user. A blocked agent rejects `agent prompt`. |

To get a new plan from an agent in auto mode, tell it: "Call EnterPlanMode, write the plan, then call ExitPlanMode." The dialog then opens.
</plan_dialog>

<prompts>
## 6. Prompts and messages

Agents send their messages with SendMessage. You answer with `herdr agent prompt`, with the tag first (`references/messages.md`). Before you type into an agent, run the input check:

```bash
python3 ~/.claude/skills/orchestrate-topics/scripts/input_clear.py "$A"
# 0: clear, you can type. 1: someone typed text: do not type, tell the user. 2: a dialog or an unknown screen: read it.
```

- The input line must be empty or show only a dim suggestion. The user can type into the tab of an agent at any time. A prompt from you then adds to their text and sends it.
- `herdr agent prompt "$A" "<text>"` types the text and Enter. If the agent is working, Claude Code queues the prompt.
- `--wait --timeout <ms>` returns at the first settled state (idle, done or blocked).
- A timeout does not prove that the prompt was lost. Read the screen before you send it again.
- Put long content in a file, and send the path.
</prompts>

<effort_and_context>
## 7. Effort and context

| Need | Do | Why |
|---|---|---|
| Another effort level for a task | Launch a fresh session with `--effort <level>`. | A live `/effort` opens a confirmation dialog, reads the full history again, and saves the level as the default of the user for new sessions. |
| Reuse an agent for a new round | Run the input check. Send `/clear`. Then send a prompt that points to the new brief. | `/clear` keeps the name, the effort and the permission mode. |
| Your own subagents (readers, research) | Give the effort that the brief or the user names, for example `effort: "xhigh"`. | A reader check must be as careful as the work that it checks. |
</effort_and_context>

<stop_and_close>
## 8. Stop and close

Close an agent only when the user accepted its topic, or when the user says that the agent is no longer necessary.

1. Stop its watcher (TaskStop).
2. Run the input check.
3. `herdr agent prompt "$A" "/exit"`. Two Ctrl+C presses did not stop a Claude Code session in herdr, so use `/exit`.
4. `herdr tab close "$TAB"`, when the user agrees. Close only the tabs that you created.
5. Update README.md and the playbook (section 3).
</stop_and_close>

<errors>
## 9. Errors

| Error | Cause | Do |
|---|---|---|
| `agent_blocked` | A dialog is open. | Read the screen with `--source visible`. |
| `agent_prompt_stalled` | No activity after the prompt. | Read the screen before you send again. |
| `agent_not_ready` at start | A dialog opened at startup. | Read the screen. Ask the user. |
| `agent_not_found` | The agent exited, or its name changed. | Run `herdr agent list`. |
| A watcher fails | Its agent exited. | Stop the watcher before `/exit`. |
</errors>
