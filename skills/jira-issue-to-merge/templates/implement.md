You implement {{ticket}} in this repo, on the checked-out branch `{{branch}}`. Use `/ponytail lite`.

GOAL
{{one or two sentences: the problem and the outcome}}

DESIGN (decided; do not redesign)
{{the decisions and the change per file, or "the approved plan: <plan file path>"}}

RULES
- The smallest clean change that does the job: no extra code, abstractions, comments or files. Reuse what the repo already has.
- Explanations in docstrings, not `#` comments. No Jira keys or PR numbers in code or docs.
- Tests for the new behaviour, in the style of the test file next to them. Update any rule, README or AGENTS line that the change makes untrue.
- Do not touch {{off-limits: prompts, clinical models, agent_configs.py, Docker, …}}.
- Do not commit, push, or write to GitHub, Jira or Slack. Leave the changes uncommitted.

CHECKS
{{ruff on apps/<app>, the full suite, ty, the real run}}

REPORT
Reply in 10 lines or fewer: each file you changed with one line on what changed, the results of the checks, and any risk.
