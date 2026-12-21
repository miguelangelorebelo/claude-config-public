You apply review findings to an uncommitted change in this repo, on the checked-out branch `{{branch}}` (`git diff {{base}}`). Apply exactly these, and nothing else:

{{numbered findings: file:line, the defect, the fix}}

Then run {{the checks: ruff on apps/<app>, the tests of the touched files, ty}}.

Do not commit, push, or write to GitHub, Jira or Slack. Leave the changes uncommitted. Reply in 6 lines or fewer: what you changed and the results.
