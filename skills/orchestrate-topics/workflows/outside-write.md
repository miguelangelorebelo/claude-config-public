# Workflow: Write to an outside system

<required_reading>
1. `references/write-guard.md`
</required_reading>

<process>
You only supervise. The agent that drafted the write makes it. You never make the write yourself, even while the guard is lifted.

## Step 1: Get the draft and the go

1. The agent sends `[WRITE-DRAFT] <path>`. Review the draft against the conventions of the target (for example the commit format, the PR template, the issue template). If no draft exists yet, ask the topic agent for one, or brief an agent (`launch.md`, the outside-write variant).
2. When the write has more than one change (for example the issues of a plan), the draft holds one change table. One row is one change:
   ```markdown
   | # | Action | Item | Change | Reason | Draft | Applied |
   |---|---|---|---|---|---|---|
   | 1 | create, update, close or move | the item (for a new item: its parent) | the exact change | why | `drafts/<file>.md` | after the write: the id or link |
   ```
3. Do a write only when the user asked for it. Show the user the table (or the one change), and tell the user in one line what the lift opens, and for how long. The user approves the table before the lift.

## Step 2: Prepare the lift

1. Read the deny list of `<S>` (the settings file). Pick the exact rules that this write needs, and no others.
2. Test the lift on a scratch copy:
   ```bash
   G=~/.claude/skills/orchestrate-topics/scripts/guard.py
   cp <S> <scratch>/settings.json && python3 "$G" <scratch>/settings.json lift '<rule>' '<rule>'
   ```
3. Write two lines, with absolute paths:
   - lift: `python3 <G> <S> lift '<rule>' '<rule>'`
   - restore: `python3 <G> <S> restore`

   If DECISIONS.md records that the user allows you to run the guard, you run them. If not, give them to the user with a `!` prefix.

## Step 3: Lift, go, check

1. Run the lift line, or ask the user to run it. Run `python3 <G> <S> status`. Record the lift in DECISIONS.md. Running sessions pick up the lift, so no agent needs a restart.
2. Send `[GO]` to the agent that drafted the write: its name, the exact write, and the rows of the table. Nothing more. If that agent is closed, start an agent for the write, or reuse a live agent and give it the draft.
3. Wait for `[DONE]`: the ids or links, each row of the table marked applied, and the checks that the agent ran. Check the result yourself in the outside system: the PR and its checks (`gh pr view`, `gh pr checks`), each issue, or the page.

## Step 4: Restore

1. Run the restore line, or ask the user to run it. Do it right after the check.
2. Run `python3 <G> <S> status`. It must show the full count and "Lift active: no".
3. Record the restore and the result (links, ids) in DECISIONS.md.
</process>

<success_criteria>
- [ ] The user asked for this write, approved its change table, and knew what the lift opened.
- [ ] Only the rules that the write needed were lifted, for the shortest time.
- [ ] A topic agent made the write, after `[GO]`: the agent that drafted it, or the agent that you gave the draft to. You did not make it.
- [ ] You checked the result yourself, and the guard is back at its full count.
- [ ] DECISIONS.md has the lift, the result and the restore.
</success_criteria>
