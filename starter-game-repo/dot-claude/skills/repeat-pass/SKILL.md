---
name: repeat-pass
description: Use for the weekly repeat pass, or when the owner asks to go through repeating issues - find what keeps going wrong or what they keep having to say, and put each repeat in the place that stops it (a script, a vault check, a rule, project memory, a new issue). Not for one bug or one preference (those go straight to their issue or vault page).
---

# Repeat pass: find what repeats, stop it where it starts

A small loop of self-improvement: each pass should leave less for the next one. In the first game built this way, the first pass found that the owner had said "go with your recommendations" six times in thirty hours, because posts kept ending in lists that needed a yes. One line in the coordinator's guide ended it.

The vault (`library/vault/`) already catches a repeat when a thread hears it. This pass catches what that misses: things said to the coordinator that never reached a thread, causes that only show across many PRs, and holes in the net itself.

**When.** Every 7 days, as routine upkeep (skill `routine-upkeep`: one thread, no new issue, PR titled "Repeat pass <date>"), and whenever the owner asks. One thread, about an hour.

## 1. Gather (cheap first)

Window: since the date of the last write up in `docs/reviews/*-repeat-pass.md`.

1. **Review verdicts:** `gh api -X GET search/issues -f q='repo:<owner>/<game-repo> is:pr "CHANGES NEEDED" created:>=<date>' -f per_page=100 --jq '.items[] | [.number,.title] | @tsv'`. Read each verdict's reason and note it beside the PR number.
2. **Repeat asks:** issues whose Owner's words say "still", "again", "keeps" or "i said": the same search with `is:issue "still" in:body` (then "again"). For each, find the earlier issue.
3. **The owner's own chat** (what never became an issue: how the project runs, what they had to say twice to the coordinator). Read the coordinator chat for the window and keep only the owner's lines. In the same pages check the coordinator's own posts against `library/vault/preferences/talking-and-process.md`; any miss is a repeat for the coordinator.
4. **Project memory:** two entries on one subject is a repeat, and so is a note that says "again" or "still".
5. **The vault inbox:** `library/vault/inbox.md` holds what fitted no page yet. Sort every line (below) and empty it.

## 2. Decide what is a repeat

A repeat is the same **cause** twice, not the same words: two verdicts for one reason, one ask made twice, one kind of bug in three places. Count it and keep the issue or PR numbers. Skip what a tool already stops (check the date of the last case against the date the tool merged), and one-offs.

Sort each repeat by who can stop it:

| Who causes it | Where the fix goes |
|---|---|
| A build thread, and a script can see it in the diff | A `tools` issue for `vault-checks.sh` or the gate. Never edit that script in this pass. |
| A build thread, only a person can judge it | A page in `library/vault/recurring/` (copy a short one), a line in `checks.md`, a row in the vault README. Needs `areas` and `match`. |
| The owner's taste, said again | The dated line on its `library/vault/preferences/` page gets "said again <date>"; said twice also gets a `checks.md` line. |
| The coordinator | A line in `library/coordinator/CONTEXT.md`, and in project memory when the coordinator cannot read the repo. |
| The way the project works (a missing tool, a slow step) | One issue with the count and the owner's words. |
| The net itself (this skill, a check that misses) | Fix it in this PR. |

One finding, one fix, in one place. If a rule already says it and it still repeats, another rule will not help: find why the rule is not read (wrong page for that area, the coordinator cannot see it, no script) and fix that.

## 3. Write it down

- `docs/reviews/<date>-repeat-pass.md`: a table (repeat, count, cases, where it was saved), what the last pass's fixes did (did each count stop?), what was skipped and why. No money numbers, player names or private facts.
- Vault edits pass `python3 -I library/_tools/vault.py selftest`; pages stay under 4 KB.
- Follow-up issues from the Task form, each with the count and the owner's words. No more than five a pass: pick the ones with the most cases.

## 4. Skills (only when a gap has a name)

For a repeat that a known method would stop and the project has no guide for, run skill `find-skills`: a few searches, read the real `SKILL.md`, one tools issue per real find. "Looked, nothing worth taking" is a fine result; write it in the write up so the next pass does not search again.

## 5. Check the last pass

Before ending, for each fix of the pass before this one: did the count stop? A repeat that kept going after its fix gets a stronger fix (a script where a line failed), not a second line. A vault page with no new case for two weeks, or that a tool now enforces, is removed (vault README, Keeping it current).

## Report

One end report to the coordinator, in the owner's shape: how many repeats found, where each went, the issues filed, and what only the owner or the coordinator can change (each with a pick).
