You evaluate the unresolved review threads on PR #{{n}} ({{url}}), read-only: no edits in the repo, no git writes, no GitHub, Jira or Slack writes. Branch `{{branch}}` is checked out.

THE PR
{{what it does, in three lines}}

THE THREADS
{{per thread: id, file:line, the comment verbatim}}

DO
- Check every claim against the code and, where it is cheap, by a run on a scratch copy. Check the premises too: read the code they cite.
- Give each thread a verdict: fix or decline. The owner wants the smallest clean change. Do not propose follow-up tickets.
- A fix: the minimal change (files, code, tests, docs) as one patch per thread in `{{scratch}}` that `git apply --check` accepts, and its commit message `type(scope): description` (single line, lowercase verb, no period, under 80 characters).
- A decline: two lines on why, and an option / pros / cons table of at most 3 rows.
- Draft each reply: a fix is `<commit url: the commit message>`; a decline is one short sentence.

OUTPUT
Write everything to `{{scratch}}/evaluation.md`: a verdict table first, then one short section per thread. Reply with the path and a 4-line summary.
