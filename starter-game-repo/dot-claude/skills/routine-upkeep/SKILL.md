---
name: routine-upkeep
description: "Use when a check on main is red, or for the tidy pass, the weekly repeat pass, the vault inbox, the setup audit, the weekly clear-out of old switches or the report after the owner was away: the steps to clear each one directly, with no new issue and no sign-off from the owner. Not for feature work or bugs the owner reports (those start as issues)."
---

# Routine upkeep: clear it, no new issue

The jobs below are the **standing exception** to "every piece of work starts as an issue" (`CLAUDE.md` rule 15). Nobody files an issue for them and nobody waits for the owner. Why: in the first game these jobs came back every few days, and filing, triaging and signing off an issue each time cost more than the job. Every other rule still holds: one PR, Review-QA for anything that is not plain documents, the gate passes, switches for new features.

**Who starts it.** The coordinator starts one task thread for each routine job it sees on its sweep, with the brief "Routine upkeep: <job>, skill routine-upkeep". Any thread that runs into one with nothing else to do may take it. Before starting, search open PRs for the job's title: never two threads on one job.

**Report.** Only the thread's normal end report. Nothing goes to the owner unless it is theirs (`library/_shared/owner.md`).

## 1. A check on main is red
Signal: a red `check` run on main (a merge that crossed another one, a tool that moved, a flaky download).
1. Newest runs on main: `gh api "repos/<owner>/<game-repo>/actions/workflows/check.yml/runs?branch=main&per_page=10" --jq '.workflow_runs[] | [.id,.event,.head_sha[0:8],.status,.conclusion] | @tsv'`. If a newer run on main is green, there is nothing to do.
2. Read the log of every red job. A download or Roblox answering 5xx: rerun once (`gh api -X POST repos/<owner>/<game-repo>/actions/runs/<id>/rerun-failed-jobs`).
3. A real fault: open PRs that already touch those files get it; else fix the cause in one small PR. Never refresh a UI gate baseline to hide a fault; a baseline refresh is only for a look change someone asked for, named in the PR.

## 2. Tidy pass, every few days
The checklist in `library/coordinator/CONTEXT.md` section 6, as one small PR titled "Tidy pass <date>".

## 3. Repeat pass, every 7 days
The steps in skill `repeat-pass`, as one PR titled "Repeat pass <date>" with its write up in `docs/reviews/`. The follow-up issues it files are normal issues. Due when the newest `docs/reviews/*-repeat-pass.md` is over a week old.

## 4. The vault inbox
Signal: `library/vault/inbox.md` holds lines. Review-QA does it in its next status PR; any idle thread may.
1. For each of the owner's lines, search `library/vault/preferences/` for the subject first: most calls already have a line. A lasting call not there gets one dated line on its page, and their exact words go in the page of the same name in `history/`.
2. A verdict reason seen twice gets a recurring page and a `checks.md` line; a one-off is dropped.
3. Empty the inbox, `python3 -I library/_tools/vault.py selftest`, one documents PR. Plain vault pages merge by themselves on green.

## 5. Setup audit, every few days
Asks whether the text every thread is given still fits the model that reads it and still agrees with itself. The tidy pass covers size, dead paths and unused skills: leave those to it.
1. Newest main. Note what changed since the last audit: `git log --since=<its date> --stat -- CLAUDE.md AGENTS.md .claude library/_shared 'library/areas/*/CONTEXT.md' library/coordinator`. Same model as last time: read the changed files whole and scan the rest. New model: read all of it.
2. Read for: two lines that disagree, a rule with no reason, pressure words with no reason, a stale name, a line said twice, a step no thread can do. Outside skills (`.claude/skills/THIRD_PARTY.md`) are read, never edited.
3. By hand: `.claude/settings.json` and `.claude/hooks/`. Does each hook file exist and pass `bash -n`, does it still stop what it says, does each `skillOverrides` name still have a folder? Do the project instructions in your own context disagree with the repo?
4. Judge each hit: file and line, why it no longer fits, how sure. A rule with a reason, a safety stop or a check a script runs stays. Never drop or soften a call of the owner's; when two disagree the newer one wins and both places say so.
5. Fix only what is small and sure, in one PR titled "Setup audit <date>" with the findings as a table. Never loosen a hook, a permission or a hard rule in this pass. Project instructions and memory go in the report with your pick.

## 6. Old switches out, every 7 days
A switch that has long been on for everybody leaves the code, so there are fewer paths to test and less dead code to read. Nothing a player sees changes. One thread, one batch of 6 to 10, one PR titled "Old switches out <date>".
1. Oldest first: `git log --diff-filter=A --format=%as -- games/<game-slug>/src/shared/LiveFlagSwitches/<key>.luau` gives a switch's age; `flags.yml` with action `show` says which are on in live. Take switches that sit together, so one look covers them. Leave out a file an open PR changes.
2. For each: search the whole repo for the name. Keep the "on" path, then take out the check, the "off" path and what only that path used, the switch file, its go-live file, the "off" spec cases, and its name in the gate scenes.
3. Read each removed helper's callers: an argument or a constant left behind fails late. Run every spec that names a file you changed.
4. Prepush, PR, Review-QA, then a look on dev after the merge, since the gate does not see motion or sound.
5. Leave the stored values in live and dev alone, for good. Servers read only the names in the code, so a leftover does nothing, while a revert finds its switch still on. So never give a new switch a retired one's name: it would start on.

## 7. The report after the owner was away
Signal: the owner said goodnight or was away (`library/coordinator/CONTEXT.md` section 8). No issue, no PR.
1. List what merged, what went to dev and to live, and which issues closed since their last message: the merged PRs (`gh api -X GET search/issues -f q='repo:<owner>/<game-repo> is:pr is:merged merged:>=<time>'`), the `publish.yml` runs, the closed issues.
2. List every open issue whose last "Where it stands" comment is older than its newest commit or has no running thread: those look cut off.
3. The end report is the counts, the changes a player can see, and what looks cut off by issue number. The coordinator makes the post from that and starts a fresh thread for each cut off issue. Never fill a gap from memory.

## Adding a job here
A job is routine when it recurs on a schedule or from a bot, its steps are the same each time and it needs no call from the owner. Add it as a section in a small PR and say so in the end report. Anything the owner reports is never routine: it starts as an issue.
