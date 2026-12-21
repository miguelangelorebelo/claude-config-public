#!/usr/bin/env bash
# Creates the git worktree of one agent: <repo>/.worktrees/<agent>, on the new branch {{lab}}/<agent>.
# usage: new-worktree.sh <agent> [base]    (the base is the default branch of origin, else HEAD)
set -euo pipefail
agent=${1:?usage: new-worktree.sh <agent> [base]}
root=$(cd "$(dirname "$0")/../.." && pwd)
cd "$root"
git fetch --quiet origin 2>/dev/null || echo "no fetch from origin: the base can be old" >&2
base=${2:-$(git symbolic-ref --quiet --short refs/remotes/origin/HEAD || echo HEAD)}
git worktree add "$root/.worktrees/$agent" -b "{{lab}}/$agent" "$base"
# Link each local env file that the code needs. Link it, never copy it. For example:
# ln -s "$root/.env" "$root/.worktrees/$agent/.env"
echo "$root/.worktrees/$agent"
