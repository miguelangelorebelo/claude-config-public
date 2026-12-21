#!/usr/bin/env bash
# Cheap checks before a ticket. Prints only problems, or "preflight ok".
# Usage: preflight.sh (from anywhere in the repo)
set -uo pipefail
cd "$(git rev-parse --show-toplevel)" || exit 1
n=0
problem() { echo "PROBLEM: $*"; n=$((n + 1)); }

git config user.email >/dev/null || problem "no git identity: every commit fails. Set it repo-locally from git log --format='%an <%ae>'"
[ -x "$(git rev-parse --git-path hooks/pre-commit)" ] || [ -n "$(git config core.hooksPath)" ] || problem "no pre-commit hook: lint by hand"
gh auth status >/dev/null 2>&1 || problem "gh is not logged in"
[ "${HERDR_ENV:-}" = 1 ] || problem "not inside herdr: the agents need it"
[ -x .venv/bin/python ] || problem "no .venv: uv sync --package <app> --extra test --inexact"
[ -z "$(git status --porcelain --untracked-files=no)" ] || problem "tracked files are modified: keep them out of every commit"
gh stack --help >/dev/null 2>&1 || echo "note: no gh stack (needed only for stacked PRs: gh extension install github/gh-stack)"
[ "$n" -eq 0 ] && echo "preflight ok"
