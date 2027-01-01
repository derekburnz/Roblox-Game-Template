---
name: checks
description: The one checklist built from recurring issues. Authors run their area's lines before a pull request, and review runs them on every pull request.
---
# Checks from recurring issues

Run the lines for your kind of work: `python3 -I library/_tools/vault.py checks <area>`. **fail** means review writes CHANGES NEEDED on a miss, and **should** means it is a should-fix. **note** is not a check: it says what not to ask for. Each line links the page with its why.

A line that ends with **Scripted** is caught by the script it names. Still read the rest of such a line: a script catches only the part it says.

Each section heading names the areas that run it, as `(areas: a, b)` or `(areas: all)`.

## Every change (areas: all)
- [ ] **fail** Merge the newest main right before you ask for review, and the board shows no conflict. Touching a file many threads share: look at the open pull requests that touch it first. [merge-conflicts-hot-files](recurring/merge-conflicts-hot-files.md) **Scripted** in part: `prepush.sh` merges main and stops on a conflict. The look at open pull requests is yours.
- [ ] **fail** The list of changed files against the merge base holds no scratch file, no file of another area and no file cut off mid line. [stray-or-cut-files](recurring/stray-or-cut-files.md) **Scripted** in part: `vault-checks.sh` catches scratch names, vendored files and cut files.
- [ ] **fail** Nothing in the change goes against a dated call on the [preferences](README.md#preferences) pages for its area. A call that no longer fits is the owner's to change, not the pull request's. [talking-and-process](preferences/talking-and-process.md)
- [ ] **fail** No secret, person's name or id, or private number in the diff, the pull request body, an issue comment or a log the change prints. [private-data-leaks](recurring/private-data-leaks.md) **Scripted** in part: `vault-checks.sh` catches the shapes of keys, ids and email addresses in added lines. Names and numbers are yours.
- [ ] **should** A thread that ends with work left says what it waits for and what wakes it. [threads-stop-early](recurring/threads-stop-early.md)

## A fix or a change users can notice (areas: all)
- [ ] **should** The pull request body has its three Proof lines (Way in, Seen, Not proven), and nothing is called working that Seen does not cover. [fix-did-not-hold](recurring/fix-did-not-hold.md)
- [ ] **should** A bug fix names the test that failed before the fix and passes with it, both runs done. When no test can show the bug, the pull request says so and how it was checked instead. [fix-did-not-hold](recurring/fix-did-not-hold.md)
- [ ] **should** A repeat ask names the earlier issue and pull request, says why that fix did not show in the real thing, and its test starts from the owner's report. [fix-did-not-hold](recurring/fix-did-not-hold.md)
- [ ] **fail** A fix for a thing that exists more than once is made in every copy, and the pull request lists the copies it searched for. [fix-did-not-hold](recurring/fix-did-not-hold.md)

## Code in the game (areas: gameplay, ui, motion-fx)
- [ ] **fail** Every new feature sits behind a switch that is its own new file, off by default and fully off when off, with its go-live file and its code-map line. A tutorial or first-session change has one without exception. [switch-rules-missed](recurring/switch-rules-missed.md) **Scripted** in part: `vault-checks.sh` and the `LiveFlags` spec. Fully off is yours.
- [ ] **fail** A new state field is searched at every hop from the save to the screen, and a new function has a caller. [state-not-carried](recurring/state-not-carried.md) **Scripted** in part: `vault-checks.sh` catches a function nobody calls and a remote one side never names.
- [ ] **should** After the merge, the publish run made after it shows its upload job, and the new switch is on in dev, before anything is called "on dev". [fix-did-not-hold](recurring/fix-did-not-hold.md)
- [ ] **note** Never ask a thread to wait for older servers to empty, or to restart servers, before a push or a switch. A publish reaches new servers only, and that is fine. [switch-rules-missed](recurring/switch-rules-missed.md)

## Remotes and saves (areas: gameplay)
- [ ] **fail** Every remote handler checks type, range, ownership and state, is rate-limited, and does not yield between the check and the spend. [remote-trusts-the-client](recurring/remote-trusts-the-client.md)
- [ ] **fail** A save change says in the PR what a server one build older does with the save, and has a spec for both directions. [save-change-on-mixed-servers](recurring/save-change-on-mixed-servers.md) **Scripted** in part: `vault-checks.sh` catches a key added to a `clean` function.

## Screens (areas: ui, design)
- [ ] **fail** The UI gate is clean at every size, every new window has its own scene file, and an overlap fix brings a scene that warned before it. [phone-overlap-and-clipping](recurring/phone-overlap-and-clipping.md) **Scripted**: the UI gate, and `vault-checks.sh` for a new UI file with no scene.
- [ ] **fail** No menu, offer or pop-up opens without the player's own tap, and nothing sits over a full-screen menu except a warning or a purchase confirmation. [menu-opens-by-itself](recurring/menu-opens-by-itself.md)
- [ ] **should** Every bonus, reward and action has a picture, and touch targets keep an offset height of 44 px. [phone-overlap-and-clipping](recurring/phone-overlap-and-clipping.md)

## Pictures, models and sounds (areas: model, motion-fx, ui)
- [ ] **fail** Every picture passed the image gate before upload, the upload ran through the workflow under the game's owner, and each new id was seen loading on dev. [upload-does-not-load](recurring/upload-does-not-load.md) **Scripted** in part: `upload-asset.yml` refuses a file that is not on the allow list.
