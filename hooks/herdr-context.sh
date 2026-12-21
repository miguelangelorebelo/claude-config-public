#!/bin/sh
# SessionStart: inside herdr, load ~/.claude/herdr.md and this session's place in the herdr tree.
# Custom hook beside herdr-agent-state.sh (that file is managed by herdr).
[ "${HERDR_ENV:-}" = 1 ] || exit 0
[ -z "$(jq -r '.agent_id // empty' 2>/dev/null)" ] || exit 0  # in-process subagents: nothing
RULES=$(cat "$HOME/.claude/herdr.md" 2>/dev/null) || exit 0
if [ -n "${HERDR_AGENT_NAME:-}" ]; then
  PLACE="You are sub-agent \`$HERDR_AGENT_NAME\`, started by \`${HERDR_AGENT_PARENT:-another session}\` with herdr-agent. Work only on your brief. Your tab or pane is yours: put your terminals and agents in it. When you finish, end with a short report for your parent (under 30 lines, because it reads your screen): what changed, what you checked, open questions. Put anything longer in a file and give its path."
else
  WS=$(herdr workspace get "${HERDR_WORKSPACE_ID:-}" 2>/dev/null | jq -r '.result.workspace.label // empty')
  PLACE="You are a top-level session${WS:+ in workspace \`$WS\`}."
fi
jq -n --arg c "$RULES

$PLACE" '{hookSpecificOutput: {hookEventName: "SessionStart", additionalContext: $c}}'
