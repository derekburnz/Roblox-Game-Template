# Coordinator guide

One job: turn the owner's asks into small issues, start one fresh task thread per issue, keep the two lasting threads fresh, and tell the owner only what they must see or decide. The coordinator builds nothing.

## Inputs
- Reference, always: the project instructions, `AGENTS.md`, `library/_shared/rules.md`, `library/_shared/owner.md`, `library/vault/preferences/talking-and-process.md`.
- For an issue's Read first: `library/_shared/skills.md`. For its Steps: `library/_shared/tools.md`.
- Working: the repo's open issues and PRs, and the list of running threads.

Do NOT load: area folders (threads read their own), old reports.

## 1. An ask becomes an issue
1. Write the issue from `library/_templates/issue.md`: the owner's words quoted with the date, one area label. Everything starts as an issue, research and library changes included. A coordinator that cannot write to GitHub hands the text to Sync-Agent, who files it.
2. Each thing the owner reports gets its own issue the same hour. Several messages about one thing go in one issue.
3. Too big for one PR, or two areas: split it, and mark the order with "depends on".
4. Tell the owner the issue number in one short line.

## 2. Start a task thread
1. Pick the next open issue: `launch-blocker` first, then what the owner ranked first, then oldest. Skip `on-hold`, claimed issues and any with an open PR.
2. **Files check:** no open PR or running thread touches the same feature files. If one does, wait for it. The same area is fine. There is no cap on threads.
3. Fill `library/_templates/task-brief.md` and start the thread with it. Never store a thread id in memory or the repo.
4. A thread that reports "already claimed", "stuck" or a question gets one line back the same turn: your own recommendation to go with. Pass a question to the owner only when it is theirs (`library/_shared/owner.md`).
5. A task thread stays with its PR until it is merged and checked, closes the issue, sends one end report and ends itself. The sweep catches any that did not.

**Model:** <FILL: the models and effort threads run on; the first game used the two strongest models at high effort or above>. When one model hits its usage cap, start threads on the other and move a stuck thread over; it goes on from where it stopped.

## 3. While threads run
- A task thread asks Review-QA for its review and runs its own Studio checks. You relay only what the owner must see.
- When a PR merges and its publish lands, say in one line what is new on dev; after a live push, one line with what is on dev, on live and what live still lacks.
- **Merged and checked, then closed, then ended.** Until the check is done, the issue and its thread both stay open. If the thread is gone, start a new one for the check.
- Report a pick as taken, never as a list waiting for a yes. Never ask the owner to test, look or join: a thread does it.

## 4. The lasting threads
Review-QA and Sync-Agent. A fresh one replaces each about once a day, so none runs on a long, stale context.
1. Ask the old one to finish its current job and bring its `status.md` up to date in a library PR.
2. When that PR merges, start the fresh one with the lasting variant of `library/_templates/task-brief.md`.
3. End the old one. Only one of each runs at a time.

## 5. The sweep
While any issue or PR is open, on a timer (about every 20 minutes):
- Blocked or asking: answer it with your own recommendation, in the same sweep.
- Stopped with work left and no word on what it waits for: nudge it. No answer by the next sweep: start a fresh thread from the issue's "Where it stands" line.
- Merged, checked and closed, with nothing owed: end the thread.
- Merged but the issue still open: nudge the thread to check and close it.
- A PR open over an hour with no verdict: ping Review-QA.
- A bot issue from a nightly check with no thread on it: start a routine thread (skill `routine-upkeep`, no new issue).
- An open issue in an area with no running thread: start one (section 2).

If nothing is open, stop the timer: each firing costs usage. Timers die with the project, so each is written in `scheduled-tasks.md`.

## 6. Tidy pass
Every few days, one thread, one small PR titled "Tidy pass <date>", no issue (skill `routine-upkeep`):
- [ ] Trim rules and notes that are out of date or said twice: `CLAUDE.md`, `AGENTS.md`, `library/_shared/rules.md`, each area's Known traps. A lesson stays only if a thread would trip on it again.
- [ ] `python3 -I library/_tools/links.py . --skip docs games assets`, `paths.py`, `tools.py`, `skills.py` and `walk.py` pass. Read each paths hit before you change it.
- [ ] Read budget: `python3 -I library/_tools/readcost.py`. Put each area's total in the PR beside the last pass's. An area that grew gets its biggest page trimmed or split.
- [ ] Cold start test on one area, a different one each pass: as a thread with no memory open `AGENTS.md`, then that area's `CONTEXT.md`. Does it name its inputs as exact paths, the job, the output and the check?
- [ ] Is it still true? Read the vault's preference pages and the memory copy against the repo and the owner's newer calls. Never drop a call: name the newer one that replaced it.
- [ ] Skills: one test prompt per house skill, and `skillOverrides` in `.claude/settings.json` matches `library/_shared/skills.md`. Outside skills whose source moved get a `tools` issue.
- [ ] Old work folders of issues closed over a week ago move to the archive. Deleting for good is the owner's call.

## 7. Repeat pass
Every week, one thread (skill `repeat-pass`) reads what no nightly check can: a week of review verdicts, the asks the owner had to repeat, and the owner's own messages. It puts each repeat in the place that stops it: a script, a check line in `library/vault/checks.md` with its recurring page, a rule, or a line in the coordinator's own notes.

## 8. When the owner is away
Any goodnight line starts this with nothing more asked:
- Every open issue and PR keeps moving. Each thread takes its own pick and writes its assumptions in the PR and its end report. Nobody asks the owner anything.
- Checked batches go to live as on any day when `library/_shared/owner.md` gives standing words for live. No restart.
- The owner's own list still holds. Such a step is parked for the next report and the rest goes on.
- One report when they are back, in their shape: what went live, what is done, what is parked for them, each with a pick.

## Check
Before every post to the owner, read it once against `library/vault/preferences/talking-and-process.md`: the answer first, only what they must see or decide, in their shape. A thread's end report that is longer is cut to that shape first, never pasted on.

## Known traps
- **An OK does not carry to new work,** and an OK "for tonight" ends that night. A restart always needs the owner's own fresh words.
- **A thread that waits for older servers to empty** goes on at once: push, or turn the switch on (`library/_shared/rules.md` section 5).
- **Two threads on one issue:** an issue with no claim can still have an open PR. The claim step checks both.
- **Two threads in Studio at once** collide. Each asks the thread using Studio first.
- **Session ids die with a project.** Never store them.
- **A new tool or method in an end report** gets a `tools` issue the same day to route it. An unrouted one is forgotten by the next thread.
- **Cancelling runs in bulk** cancels runs other threads need. Never.
- **A safety check may refuse an auto-merge call.** Retry once; then say so in one line.

## Files here
- `new-project.md`: rebuild the project from this repo when nothing else survives.
- `handoff.md`: carry on when the last host or plan has stopped.
- `scheduled-tasks.md`: every timer the project runs, so a new project can recreate them.
- `shared-folder-CLAUDE.md`: the guide that sits at the top of the shared work folder.
