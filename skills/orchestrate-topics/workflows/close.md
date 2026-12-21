# Workflow: Accept a topic and close agents

<required_reading>
1. `references/herdr-recipes.md` (section 8)
</required_reading>

<process>
## Step 1: Accept, only on the user's words

1. A topic is accepted only when the user says so in your session. Quote the words in DECISIONS.md.
2. Set the status to "accepted". Send `[ACCEPTED]`, with the closing tasks if there are any (for example: put the last answers into the document, then stay idle).

## Step 2: Close each agent that is no longer necessary

Close an agent when its topic is accepted and its closing tasks are done, or when the user says so.
1. Stop its watcher (TaskStop).
2. Run the input check. Then send `/exit` with `herdr agent prompt`.
3. Close its tab with `herdr tab close <tab>`, when the user agrees.

## Step 3: Archive a worktree before you remove it

Remove a worktree only when the user agrees. If it holds work, archive the work first:

```bash
R=$(git rev-parse --show-toplevel)       # absolute paths: the commands below run inside the worktree
W="$R/.worktrees/<agent>"; A="$R/<lab>/archive/<agent>"; B=<the base of the worktree, for example origin/main>
mkdir -p "$A"
(cd "$W" && git format-patch -o "$A/commits" "$B"..HEAD)                     # its commits
(cd "$W" && git diff --binary HEAD) > "$A/uncommitted.patch"                 # its uncommitted changes
(cd "$W" && git ls-files --others --exclude-standard) | grep -v '\.env' > "$A/untracked.txt"
[ -s "$A/untracked.txt" ] && tar -czf "$A/untracked.tar.gz" -C "$W" -T "$A/untracked.txt"
ls -la "$A"                                                                  # look at the archive before you remove
git worktree remove --force "$W" && git worktree prune
```

- Never archive `.env` files, dependency folders or caches.
- Delete a branch only when a patch holds its commits, and only a branch that the program created.

## Step 4: Update the record

- README.md (the status), the playbook (sections 3 and 9) and DECISIONS.md (the close).
- If your session has a memory: update the program state. Save each new lesson about how the user wants to work as a feedback memory.
</process>

<success_criteria>
- [ ] The acceptance quotes the user's words.
- [ ] Each closed agent exited, and no watcher is left on it.
- [ ] No work was lost: each removed worktree has an archive.
- [ ] The board, the playbook and the memory show the new state.
</success_criteria>
