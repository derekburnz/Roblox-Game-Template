---
name: vault
description: Home of the owner's preferences and the recurring issues with their checks. Start here before work and before a review.
---
# Vault: the owner's preferences and the issues that keep coming back

The owner says a thing once and it holds. A mistake made twice becomes a check. This folder is where both live. It is plain linked markdown, so every thread reads it like any library page, and a person can open it as a vault in a notes app to browse it.

## Read this first
- **Building:** before you open a pull request, run every check line for your area: `python3 -I library/_tools/vault.py checks <area>` prints them from [checks.md](checks.md). Name a second area when your change touches its files.
- **Reviewing:** run the same lines for the pull request's kind. A miss on a line marked **fail** is CHANGES NEEDED.
- **Preferences:** read the pages your area always reads and the pages your issue names. Each line is the owner's own call with its date.
- **History** (`history/`): the owner's exact words behind a call, one page per preferences page. Open one only to settle what a call means. No thread reads it by default.

## Preferences
Every thread reads `talking-and-process` and the pages that name its area under "Always read for". Every other page is read by subject: the issue's Read first names it, or your work turns out to touch it.

| Page | What it holds | Always read for | Read by subject when the work is about |
|---|---|---|---|
| [talking-and-process](preferences/talking-and-process.md) | how threads run and how the owner is told | all | |

An area always reads at most three pages besides `talking-and-process`. `python3 -I library/_tools/vault.py selftest` holds that.

## Recurring issues
| Page | Area | Seen |
|---|---|---|
| [fix-did-not-hold](recurring/fix-did-not-hold.md) | all | carried over with the kit |
| [merge-conflicts-hot-files](recurring/merge-conflicts-hot-files.md) | all | carried over with the kit |
| [stray-or-cut-files](recurring/stray-or-cut-files.md) | all | carried over with the kit |
| [private-data-leaks](recurring/private-data-leaks.md) | all | carried over with the kit |
| [threads-stop-early](recurring/threads-stop-early.md) | all | carried over with the kit |

These five came with the kit, from the project it was made in. Count your own cases from here, and remove a page that never fires.

## Keeping it current
- **The owner states a preference,** new or said again: the thread that hears it adds one line to the matching preferences page in its pull request, in the shape **the rule**, then what to do, then (date, issue). Their exact words go in the page of the same name in `history/`. A newer call replaces the old line and says what it replaced. If they had to say it twice, it also gets a check line in [checks.md](checks.md).
- **A review writes CHANGES NEEDED** for a reason that has a page here: add the pull request number to that page's Seen line. A reason seen twice with no page gets a new page and a check line.
- **Script first.** A correction seen twice gets a script when a script can catch it, with a failure message that names the fix, and its check line is then marked Scripted. It stays a check line alone only when no script can catch it. Why: a reader forgets and a script does not.
- **What fits no page yet** goes in [inbox.md](inbox.md), and the next repeat pass sorts it.
- **A page whose check has not failed for a while,** or that a script now enforces in full, is removed in a small pull request.
- **Page properties.** The scripts find a page by the properties at its top: `areas` (the area folders it covers, or `all`; on a preferences page the areas that always read it) and `match` (lower-case words from verdicts and issues). A new page needs `name`, `description` and `areas`, and a recurring page needs a check line that links it. `python3 -I library/_tools/vault.py selftest` fails without them.
- One page per problem, under 4 KB, with relative markdown links.
- Where this vault and the host's memory disagree, the owner's newest dated words win.
