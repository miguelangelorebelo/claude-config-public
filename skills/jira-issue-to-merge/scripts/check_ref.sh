#!/usr/bin/env bash
# Lint and test one git ref in a clean, throwaway worktree.
# Usage: check_ref.sh <ref>
# Env:   APP_DIR (default: the repo root)  PY (default <repo>/.venv/bin/python)  RUFF (default: version pinned in uv.lock)
set -euo pipefail
REF=${1:?usage: check_ref.sh <ref>}
REPO=$(git rev-parse --show-toplevel)
APP_DIR=${APP_DIR:-.}
PY=${PY:-$REPO/.venv/bin/python}
RUFF=${RUFF:-$(grep -A1 '^name = "ruff"' "$REPO/uv.lock" | grep version | sed -E 's/.*"(.*)".*/\1/')}
WT=$(mktemp -d)/wt

git -C "$REPO" worktree add -q --detach "$WT" "$REF"
trap 'git -C "$REPO" worktree remove --force "$WT"' EXIT

echo "== $REF ($(git -C "$REPO" rev-parse --short "$REF")) =="
uvx -q "ruff@$RUFF" check -q "$WT" && uvx -q "ruff@$RUFF" format --check -q "$WT" && echo "ruff ok"
(cd "$WT/$APP_DIR" && "$PY" -m pytest -q -p no:cacheprovider 2>&1 | tail -1)
