---
name: checks
description: The one checklist built from recurring issues. Authors run their area's lines before a pull request, and review runs them on every pull request.
---
# Checks from recurring issues

Run the lines for your kind of work: `python3 -I library/_tools/vault.py checks <area>`. **fail** means review writes CHANGES NEEDED on a miss, and **should** means it is a should-fix. **note** is not a check: it says what not to ask for. Each line links the page with its why.

A line that ends with **Scripted** is caught by the script it names. Still read the rest of such a line: a script catches only the part it says.

Each section heading names the areas that run it, as `(areas: a, b)` or `(areas: all)`.

## Every change (areas: all)
- [ ] **fail** Merge the newest main right before you ask for review, and the board shows no conflict. Touching a file many threads share: look at the open pull requests that touch it first. [merge-conflicts-hot-files](recurring/merge-conflicts-hot-files.md) **Scripted** in part: `tools/prepush.sh` merges main and stops on a conflict. The look at open pull requests is yours.
- [ ] **fail** The list of changed files against the merge base holds no scratch file, no file of another area and no file cut off mid line. [stray-or-cut-files](recurring/stray-or-cut-files.md)
- [ ] **fail** Nothing in the change goes against a dated call on the [preferences](README.md#preferences) pages for its area. A call that no longer fits is the owner's to change, not the pull request's. [talking-and-process](preferences/talking-and-process.md)
- [ ] **fail** No secret, person's name or id, or private number in the diff, the pull request body, an issue comment or a log the change prints. [private-data-leaks](recurring/private-data-leaks.md)
- [ ] **should** A thread that ends with work left says what it waits for and what wakes it. [threads-stop-early](recurring/threads-stop-early.md)

## A fix or a change users can notice (areas: all)
- [ ] **should** The pull request body has its three Proof lines (Way in, Seen, Not proven), and nothing is called working that Seen does not cover. [fix-did-not-hold](recurring/fix-did-not-hold.md)
- [ ] **should** A bug fix names the test that failed before the fix and passes with it, both runs done. When no test can show the bug, the pull request says so and how it was checked instead. [fix-did-not-hold](recurring/fix-did-not-hold.md)
- [ ] **should** A repeat ask names the earlier issue and pull request, says why that fix did not show in the real thing, and its test starts from the owner's report. [fix-did-not-hold](recurring/fix-did-not-hold.md)
- [ ] **fail** A fix for a thing that exists more than once is made in every copy, and the pull request lists the copies it searched for. [fix-did-not-hold](recurring/fix-did-not-hold.md)
