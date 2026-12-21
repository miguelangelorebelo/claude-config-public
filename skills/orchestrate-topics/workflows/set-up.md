# Workflow: Set up a program on a repo

<required_reading>
1. `references/write-guard.md`
2. `references/herdr-recipes.md` (section 1)
</required_reading>

<process>
## Step 1: Check the prerequisites

```bash
test "${HERDR_ENV:-}" = 1 && echo "inside herdr" || echo "STOP: not inside herdr"
R=$(git rev-parse --show-toplevel) && [ "$PWD" = "$R" ] && echo "repo root: $R" || echo "STOP: not in a repo root"
herdr agent list
```

- If a STOP shows, or `$R` is not the repo that the user named, stop. Ask the user to start the orchestrator there: a herdr tab in the repo root, then `claude -n <name>`.
- Load ListAgents and SendMessage with ToolSearch if they are deferred. If one of them is missing, stop and tell the user: agents cannot report without them.
- Run ListAgents and note your own session name. The templates call it `{{orch}}`.

## Step 2: Agree the program with the user

Propose a split into topics: one agent for each question that can move on its own. Then ask in AskUserQuestion: 4 questions per call at most, 4 options per question at most, the recommended option first. Use a second call if you need it.
- The topics: your split, or a change to it.
- The lab folder name. The default is `lab`.
- The scope of the write guard. The default blocks all outside writes. Some programs allow local commits.
- How the user wants reports and deliverables: a multi-select of up to 4 options from `<user_preferences>` in SKILL.md.

If you do not ask about an item, use its default and record it in the playbook:

| Item | Default |
|---|---|
| Deliverable of a topic | `PROPOSAL.md` from `_templates/` |
| Code | POC code only in the agent's worktree |
| Data | No secrets. Only test or synthetic data reaches a hosted model |
| Ask-first items | The ones in the repo's `AGENTS.md` or `CLAUDE.md` |
| Base of the worktrees | The default branch of `origin` |

## Step 3: Create the lab

Shell variables do not survive between Bash calls, so each block sets its own.

```bash
R=$(git rev-parse --show-toplevel); LAB=lab       # use the name that the user chose
[ -e "$R/$LAB" ] && { echo "STOP: $R/$LAB exists already"; exit 1; }
cp -R ~/.claude/skills/orchestrate-topics/templates/lab "$R/$LAB"
mkdir -p "$R/$LAB/topics"
printf '%s\n' "$LAB/" ".worktrees/" ".claude/settings.local.json*" \
  >> "$(git rev-parse --path-format=absolute --git-common-dir)/info/exclude"
grep -rl '{{lab}}' "$R/$LAB" | xargs perl -pi -e "s/\{\{lab\}\}/$LAB/g"
git symbolic-ref --short refs/remotes/origin/HEAD             # the default base of the worktrees
grep -rn '{{' "$R/$LAB" --exclude-dir=_templates              # the placeholders that you must still fill
```

- Fill each placeholder that is left. Delete a template row that does not apply.
- Delete `_shared/STACK.md` if the topics share no running services.
- Make one folder for each topic: `topics/<NN-slug>/` (for example `topics/01-auth/`).
- If a test runner or a linter of the repo scans all folders, tell the user to exclude `.worktrees/` (for example `pytest --ignore=.worktrees`). Git ignores the folder, but some tools do not read the git exclude file.

## Step 4: Write the shared context

Fill `_shared/CONTEXT.md` with the facts that every topic needs. Delegate the reading to Explore subagents, one for each area of the repo. Ask each subagent for facts with evidence (`file:line` or a link), not for file dumps. Put a fact in the file only with its evidence and the date of the check.

## Step 5: Set up the write guard

1. Complete `_shared/deny-rules.txt`. Add each tool of your session that writes outside the machine (`references/write-guard.md`, `<the_rules>`).
2. Test the rules on a scratch copy:
   ```bash
   R=$(git rev-parse --show-toplevel); LAB=lab; G=~/.claude/skills/orchestrate-topics/scripts/guard.py
   S="$R/.claude/settings.local.json"; T=<your scratch folder>/settings.json
   rm -f "$T"; [ -e "$S" ] && cp "$S" "$T"; python3 "$G" "$T" init "$R/$LAB/_shared/deny-rules.txt"
   ```
3. Give the user one line to run, with absolute paths: `! python3 <G> <S> init <R>/<LAB>/_shared/deny-rules.txt`.
4. Run `python3 <G> <S> status`. The count must equal the count of the scratch test. Running sessions pick up the change, this session too.

## Step 6: Record and remember

- DECISIONS.md: D-001 = the scope of the guard. Then one line for the topics, and one for the user's preferences and the defaults.
- README.md: one row for each topic, with the status "not started". Then show the board in a pane beside your session: `~/.claude/scripts/progress-pane open <R>/<LAB>/README.md "<LAB> board"`.
- ORCHESTRATION.md: sections 1 (mission), 2 (preferences), 3 (state: the guard count) and 9 (open items).
- If your session has a memory, save a project memory: "A program runs in `<lab>/`. Read `<lab>/ORCHESTRATION.md` first."

## Step 7: Launch the topics

For each topic, follow `workflows/launch.md`.
</process>

<success_criteria>
- [ ] This session runs in the repo root, inside herdr, with ListAgents and SendMessage.
- [ ] The lab exists, git ignores it, and `grep -rn '{{' <lab> --exclude-dir=_templates` finds nothing.
- [ ] Each fact in CONTEXT.md has its evidence and a date.
- [ ] `guard.py <S> status` shows the full deny count, and no lift is active.
- [ ] DECISIONS.md, README.md, the playbook and the memory show the program.
</success_criteria>
