# Source this file in ~/.zshrc.

# Claude Code: start at max effort. settings.json only accepts up to xhigh, and the env var
# CLAUDE_CODE_EFFORT_LEVEL would override /effort and the --effort that herdr-agent passes.
claude() {
  local effort=()
  [[ $# -eq 0 || $1 == -* || $1 == *' '* ]] && [[ "$*" != *--effort* ]] && effort=(--effort max)
  command claude $effort "$@"
}
