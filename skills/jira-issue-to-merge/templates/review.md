You review an uncommitted change in this repo, read-only: `git diff {{base}}` on branch `{{branch}}`. Use `/ponytail-review`, and read the code around the diff, not only the diff.

GOAL OF THE CHANGE
{{what the change must do, in a few lines}}. The owner wants the smallest clean change.

LOOK FOR
1. Logic faults: {{the cases that matter for this change}}.
2. Over-engineering, and custom code where the repo, the stdlib or a dependency already has one.
3. Pollution: `#` comments that docstrings should hold, Jira keys or PR numbers, dead code, noise.
4. Tests that do not prove the behaviour, or that are bloated.
5. Rule, README or AGENTS lines that are no longer true.

RULES
- Do not edit any file. Do not commit, push, or write to GitHub, Jira or Slack.
- Check every finding against the code before you report it. No guesses, no style nits.

REPORT
Reply in 12 lines or fewer, most severe first: `file:line` - the defect - the fix. If nothing survives your check, reply "No findings".
