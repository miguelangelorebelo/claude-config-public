#!/usr/bin/env bash
# Start a fresh Claude Code agent in its own herdr tab, send it a brief, and wait until it settles.
# Usage: run_agent.sh <name> <brief-file> [claude args...]
# Env:   AGENT_MODEL (default claude-opus-5-5)  AGENT_EFFORT (default max)
# Run it with the Bash tool's run_in_background: the task ends when the agent is done or blocked.
# The global launcher does the work (tab, model check, brief, wait); this skill only pins max effort.
AGENT_EFFORT=${AGENT_EFFORT:-max} exec "$HOME/.claude/scripts/herdr-agent" start "$@"
