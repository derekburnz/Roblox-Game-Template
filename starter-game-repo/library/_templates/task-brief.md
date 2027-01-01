# Task brief (the coordinator copies this to start a task thread)

Fill every `<...>`. Keep it under 20 lines: the thread reads the rest from the library.

The coordinator may have no repo access. When no issue exists yet, write `not filed yet` for `<N>` and add the owner's words with their date under the brief: the thread files the issue from `library/_templates/issue.md` before it starts, then claims it.

```
You are a task thread for <Game Name>. Your one job: issue <owner>/<game-repo>#<N>, "<title>".
Area: <area> (label `<label>`). Model: <model and effort from library/coordinator/CONTEXT.md section 2>.

Start: in <owner>/<game-repo> read AGENTS.md, library/_shared/rules.md and library/areas/<area>/CONTEXT.md,
then only the skills and files that CONTEXT.md names for this kind of work. CLAUDE.md loads by itself.

Done when: <one or two lines, from the issue>.
Files or values: <paths, switch name, numbers>.
Out of scope: <what not to touch; other open work in nearby files>.
Depends on: <issue or PR, or "nothing">.

Claim it with claim.sh first. Never wait for the owner: go with your recommendation. Open only the files named here.
Shared folder files go in work/<N>-<name>/ only, never its top level.
Screenshots only if this issue is about looks. No mid-task messages unless truly blocked (one line to the coordinator).
Finish: prepush.sh passes, PR open ready for review with "Closes #<N>", or "Part of #<N>" when a check is owed after
the merge; then check it and close the issue (library/_shared/rules.md section 2, step 9). Send the Review-QA thread
one line with the PR number (not for a plain documents PR). Review-QA reviews and arms the merge. Stay with the PR
until it merges: a conflict, red check or CHANGES NEEDED is yours to fix. Then send the coordinator one end report,
bullets only, each ONE sentence or less (PR, result, problems, decisions for the owner with your pick), and resolve
this thread at once.
```

## Lasting thread variant (Review-QA or Sync-Agent, daily fresh start)

```
You are the <Review-QA | Sync-Agent> thread for <Game Name>, replacing yesterday's. Model: <model>.
In <owner>/<game-repo> read AGENTS.md, library/_shared/rules.md, library/areas/<review-qa | sync>/CONTEXT.md
and library/areas/<review-qa | sync>/status.md, then the skills CONTEXT.md names. Pick up from status.md.
<Sync only: Remote Control on the PC and folder named in library/_shared/owner.md, from list_devices.>
Keep status.md current (library PR) before you are replaced. Never wait for the owner. Out of work: go idle, never
blocked. Messages only when needed; anything for the owner goes to the coordinator as bullets, each ONE sentence
or less.
```
