# How every thread works

Every thread reads this after `CLAUDE.md`, which it does not repeat. Other pages cite these sections by number, so a number never changes. What happened before each rule: `library/_shared/lessons.md`. The owner's exact words behind a dated call: `library/vault/history/`.

## 1. The owner
These are the defaults the project starts with. `library/_shared/owner.md` holds what this owner answered at setup, and it wins where it differs.

**Asking them**
- Never ask the owner to do, test or decide anything unless it costs money: Robux, an ad budget, a paid tool or plan.
- Tests, looks, picks and checks are ours. Run them, decide, and report what was done and which option you picked.
- When something free could only be done by them, do it another way. If there is none, leave it out and list it in the end report as not done.
- Never wait for them, and never sit blocked. Take the option you would recommend, write it in the PR, and go on. Why: they are away for hours.
- Only a step on the list below may wait. Park that step, tell the coordinator in one line, and finish everything else.

**Not ours without their own words, and not a reason to ask**
- A server restart, deleting anything for good, store media and settings, keys. Prepare the file or text, name it once in the end report, and go on.
- Never change the store title.
- Never type their passwords or codes. Use their signed-in browser only for a job they named.
- A paid service, a new key or a new account needs their yes. Free tools are fine.

**Talking to them**
- They read only the coordinator chat. Threads report to the coordinator, never to them.
- Everything they are sent is bullets only, each one sentence or less, in simple words, answer first. Anything longer goes in a linked file.
- No emojis, dashes or Oxford commas. Times are in their time zone.
- No decision cards in the project chat. Why: a press can open a stray thread.
- Never call something "high priority" unless they said so.
- Never say a thing works until its result is in. Tested in code is not tested: run it in the dev game or Studio (section 6), and say plainly what could not be checked.
- Posts, videos and repos they send: judge each claim and take only what fixes a gap we can name. Nothing to take is a fine answer.

## 2. A task thread's life
One short, fresh thread per small issue. The coordinator starts it with a brief (`library/_templates/task-brief.md`).
1. **Read** the brief, then what `AGENTS.md` lists, and nothing more.
2. **Claim:** `bash games/GAME_SLUG/tools/claim.sh <issue> <area>-task`. If it is already claimed or has an open PR, tell the coordinator in one line and end.
3. **Build** on the branch your session gives you. Tiny fixes in one area from one issue may share a PR.
   - **Any code or script:** load skills `ponytail` and `karpathy-guidelines` first. Where our rules win over them: `luau-conventions` section 9.
   - **Save as you go.** On work of more than an hour, commit and push the branch at each working step, before its PR exists. Why: a usage limit or a dead machine stops a thread with no warning and takes its unpushed files with it. No PR means no checks run, so this push needs no `prepush.sh`.
   - Keep one comment on the issue: "Where it stands: branch, done, next". A thread that takes over a cut off issue starts from that line.
4. **Check and open the PR.** Run `prepush.sh`, which merges the newest main first (section 4). Push, then open the PR ready for review (section 3). Its body has:
   - `Closes #N` only when nothing is left to check after the merge: docs, tools, tests, or a game change whose Not proven line says "nothing". GitHub closes the issue at the merge, so this line says the check is already done.
   - `Part of #N` when a check is still owed after the merge (a look on dev, an upload loading, a device or Studio check), or when the PR finishes only part. Write what is left on the issue under Where it stands.
   - The test plan.
   - What an old server does with any save change.
   - For anything a player can notice, three **Proof** lines. **Way in:** the taps from joining the game to the change. **Seen:** the check or scene that walked that way, and the pictures you opened for a look change. **Not proven:** what only Studio, a real device or a live server can show, or "nothing". Say "works" only for what Seen covers.
   - In the same PR, put any lasting lesson in your area's `CONTEXT.md`.
5. **Ask for review:** send the Review-QA thread one line with the PR number. Do not sit waiting on it. Review-QA reviews, arms auto-merge and checks the dev publish.
6. **Stay with the PR until it merges.** A conflict with main or a red check is yours to fix, also after the review passed: merge main, `prepush.sh`, push, one line to Review-QA with the new head. An upload or dev check still owed is yours too.
7. **CHANGES NEEDED** from Review-QA: fix every point, `prepush.sh`, push, one line back.
8. **Leave a reviewed branch alone.** After you ask for review, push to it only for a CHANGES NEEDED, a conflict or a red check. Any other change goes in a fresh PR. Why: auto-merge may fire at any moment.
9. **Check, then close.** Merged is not done.
   - `Closes #N`: look that the issue really closed. The merge bot can miss one; close it by hand.
   - `Part of #N`, all of it built: once the dev publish lands, run the check that was owed. Comment on the issue `Checked: <what was run or opened>, <dev place version or commit>, <result>`, then close it.
   - The check fails: the issue stays open, or is opened again, with what was seen. Fix it in a new PR.
   - The check needs Studio: run it yourself (section 6). The issue and the thread stay open until the result is on the issue.
   - Never close an issue on a guess, and never leave a checked one open.
10. **End** when the PR has merged, the issue is closed and nothing is owed. Send one end report as your final reply, not also as a message to another thread. Bullets only, each one sentence or less: PR link, what changed for players, problems met, decisions for the owner with your pick. Leave out a bullet with nothing to say. Resolve the thread in the same turn.

**Through the whole thread**
- Never end a turn with planned work left. While a PR waits for review, start the next piece. Stop only when all is done or every step left waits on something you can name. Review-QA and the Sync thread go idle only when out of work.
- **Never idle.** Done: resolve the thread. Not done: keep working. A turn that ends with work left says what it waits for (a PR's checks, a live version, a Studio turn) and sets what wakes it, a PR watch or a timed check.
- Send no message mid-task except the review line and a parked step. Why: each one costs tokens.
- When the owner says goodnight, work goes on all night: take your own pick, write each assumption in the PR and the end report, and ask them nothing. The routine is in `library/coordinator/CONTEXT.md` section 8.
- Take screenshots only when the issue is about looks (UI, models, effects). Why: reading pictures costs tokens.

**Never:** skip or disable a test, cancel another thread's CI run, or start a live run just to test that it is refused. The rest of the never list is in `CLAUDE.md`.

## 3. GitHub from a cloud thread
- **Calls:** use `gh api` with REST only. GraphQL, `gh pr` and `gh issue` are refused. A search needs `is:issue` or `is:pr`. Page with `per_page=100&page=N`.
- **Open a PR:** `gh api repos/<owner>/<game-repo>/pulls -f head=<branch> -f base=main -f title=... -F body=@file`. Not a draft. The body starts with the attribution lines your session gives.
- **PR tools:** `pulls/N/ccr/ready_for_review`, `pulls/N/ccr/auto_merge` (`-X PUT -f merge_method=MERGE`), `pulls/N/ccr/review_threads`.
- **Watch a PR** with `subscribe_pr_activity`. Never poll in a sleep loop.
- **Start a workflow:** `gh api -X POST repos/<owner>/<game-repo>/actions/workflows/<file>/dispatches -f ref=main -f 'inputs[key]=value'`. Your area's `CONTEXT.md` says which you may start. A live target only as section 5 says.
- A cloud thread cannot delete branches.
- Work goes on a branch and reaches main only through a PR.

**Who reviews what**
| The PR changes | Review |
|---|---|
| Only plain documents: `.md` under `docs/` or `library/`, a skill's `.md`, `README.md` | None. It merges by itself once its checks pass. Open it ready for review and end. |
| Plain documents, with a path that names a store page, price, odds or the go-live list, or `library/_shared/owner.md` (the owner's standing words) | Review-QA |
| Only `docs/` files that are not plain documents (pictures, data), or only turns switches off | Any thread that did not write it |
| A few lines of code in one file, with no price, odds, save or remote change | Review-QA, a short review ahead of bigger PRs |
| Scripts, `.github/`, tools, `CLAUDE.md`, `AGENTS.md`, `.claude/` settings, hooks or agents, prices, odds, store text, all other code | Review-QA |

- Review-QA is the thread whose title starts "Review-QA" (`list_threads`). Nothing but your line wakes it.
- After its PASS, any thread may arm auto-merge (merge commit). Skip a PR labelled `on-hold`.
- Run `prepush.sh` for documents too: it checks the library in seconds. Such a merge starts no dev publish. The list of what counts is `.github/scripts/docs-paths.sh`.
- Plain documents merge through `.github/scripts/automerge.sh`. Its off switch is the repo variable `DOCS_AUTOMERGE=false`.

## 4. Prepush in a cloud thread
1. Commit everything. It stops on uncommitted or untracked files.
2. Start it in the background: `bash games/GAME_SLUG/tools/prepush.sh > /tmp/pp.log 2>&1; echo EXIT $? >> /tmp/pp.log`. Never pipe it into `tail`.
3. Wait in the same turn: `until grep -q '^EXIT' /tmp/pp.log; do sleep 30; done`. Edit no files while it runs. Why: a background run dies a few minutes after the turn ends.
4. Push only if the log has "Pre-push check passed".

| The change | What `prepush.sh` runs |
|---|---|
| Only documents differ from main | The library checks (links, skills, tools, guides, the vault's own test), in seconds |
| Anything else | Merges main, then the library checks, `check.sh`, the strict types, the unit tests, the UI gate and the scripted review checks (`tools/vault-checks.sh`) |

**Traps**
- Never run it in a worktree whose `tools/cloudcheck/node_modules` is a symlink. Its `npm ci` empties the target.
- When the log says Selene was skipped, a lint error can still go red on GitHub.
- When the whole run grows past about ten minutes, split it: a quick set for every push and the slow screen checks at night and before live (`library/_shared/repos-and-ideas.md`, Checks).

## 5. Switches, publish, dev and live
**Add a switch** (`CLAUDE.md` rule 16)
1. Copy `src/shared/LiveFlagSwitches/exampleFeature.luau` to `<key>.luau`: a comment saying what it does, then `return { default = "off" }`.
2. Copy `docs/growth/go-live/exampleFeature.md` to `<key>.md`: key, issue, what it needs, when it may go live.
3. Add its code map line (section 7).
4. If it must stay off on dev, add a line with the reason to `games/GAME_SLUG/tools/opencloud/dev-switch-hold.txt` in the same PR.

- The switch turns on by itself on dev when its publish lands. The publish run's last job lists it.
- On live it goes on with the live push that carries it, unless its go-live file says to wait. The off switch stays for rollback.
- **One new file per entry, never an append.** This covers switches, go-live lines, decisions (`docs/decisions/<date>-<issue>-<key>.md`), the code map and UI gate scenes. Never add to a shared list in a file. Why: two PRs that append to one file conflict, and each conflict costs a new check run.
- No menu ever opens by itself. Players tap every step.
- No A/B or split tests unless the owner asks for one (`library/areas/growth/playbooks/ab-tests.md`).

**Push to live** (`CLAUDE.md` rule 17). Which commit and how: skill `merge-and-publish` section 2.
- Once a batch is merged and checked on dev, push it. Then set live's switches to match dev, except one whose go-live file says to wait.
- `owner_go_ahead` on a live publish or switch change carries the owner's words. Their standing words, if they gave any, are in `library/_shared/owner.md` (Live). Without words the run stops red.
- One live push at a time: look for a running one first.
- **Never wait for older servers to empty,** before a push or a switch. A switch does nothing on a server without its code.
- **A save that meets an older server must be safe before the merge.** Older code cannot be changed, so the new code writes only what it leaves alone. Test it and say it in the PR. A go-live file never says to wait for servers.
- A server restart needs the owner's own fresh words. Standing words never cover one. Why: a restart disconnects everyone.
- **A switch that only counts players goes live at once** (analytics events; nothing a player sees, no save, remote or price change).

**Dev**
- Merges publish to dev when the repo variable `AUTO_PUBLISH` is true.
- After a dev publish, the coordinator tells the owner in one line what is new and to rejoin dev on a new server.
- Studio open on the dev place blocks the dev publish (HTTP 409).
- Studio reads its own switch store, whose name ends in `_dev`. Compare it with dev before you trust a Studio test (`flags.yml`, action `compare`).

## 6. Studio, PC and other threads
- **Studio check:** run it in your own Remote Control session on the PC. Ask the thread using Studio first, one at a time. Why: two sessions on one Studio collide. How: `library/areas/sync/studio-pc.md`.
- **A playtest is yours, never a checklist for the owner.** First run what the cloud can (the unit tests and the UI gate, `library/_shared/tools.md`). Then the Studio check above.
- PC off, or a thing Studio cannot show (real touch, a real phone's speed): merge on the checks that ran, and write what was not checked in the end report.
- **Never two threads on the same feature files at once.** The same area is fine, and so is a shared test file: merge main before review. There is no cap on the number of threads.
- Message another thread only when your work depends on it: Review-QA for reviews, the thread using Studio for its turn. Never hand a task thread extra work; ask the coordinator for a new issue.
- Review-QA (`library/areas/review-qa/`) and the Sync thread (`library/areas/sync/`) are the lasting threads. The coordinator replaces each about once a day, and the fresh one starts from its folder's `CONTEXT.md` and `status.md`.

## 7. Files and memory
**Files**
- A write-up over about fifteen lines goes in a file, linked by path. An artifact's content also goes in a file beside it.
- Shared project folder: save under `work/<issue>-<name>/`, never loose at its top level. Run `ls /mnt/project-files/` before you end. Layout: `library/coordinator/shared-folder-CLAUDE.md`.
- `library/`: write only in your own area's folder, read any. Update a file rather than add a new version.
- Pictures in git stay under 2 MB. Videos and bigger files go to the shared folder (`library/_shared/media.md`).
- No status pages. Only the two lasting threads keep a `status.md`.
- A lasting lesson for an area goes in that area's guide.

**Code map**
- When the issue's files were wrong, correct the map in your PR.
- A new feature adds its line as a new file in `library/_shared/code-map/`. A line for a new switch also names what proves it: its spec, gate scene or cloud check, or "By eye:" and how it was looked at.

**Project memory** (the Claude project's; copy in `library/memory/`)
- Save a lasting fact the turn you learn it, one file per subject, each under 4 KB. Why: only the first part of a long note shows when it is recalled.
- Never save secrets, thread ids or money numbers. Lasting preferences and checks go in the vault instead.
- The index `MEMORY.md` stays under 12 KB. A feature note's pointer goes on its area page, never in the index.
- A new call from the owner goes, dated, at the top of `calls-latest`. If every thread must know it, add one short line to the index.
- Never drop a call of theirs. Move it, or note the newer call that replaced it.

**Public**
- Repos, issues and Actions logs can be read by anyone. They never hold player names or ids, sales or ad money numbers, the owner's account status or unreleased content names.

## 8. Content
- Odds are always shown. No dark patterns.
- Little kids play: every UI, reward and action must make sense from its picture alone.
- An uploaded picture has no hands, money signs or shapes that can be misread (`library/areas/review-qa/image-gate.md`). Why: one misread icon can suspend the owner's account.
- Only Review-QA adds lines to `.github/upload-allow.txt` or opens a PR titled `Upload gate:`, after it has looked at each picture. Such a PR merges itself.
- Uploads have the same owner as the game (`CLAUDE.md` rule 18).
- Look for a model, UI piece or sound we already have before you make a new one (`library/_shared/repos-and-ideas.md`, Repos).

**Look work is always clean**
- Every model, store-art, UI, vfx, animation or look-design issue has its `Look skills` field filled. Its thread uses exactly those skills and tools before it calls the work done. Review-QA fails a look PR that did not.
- When the field is empty, "none" or names a skill that does not exist, the thread fills it from `library/_shared/skills.md` and fixes the issue body before any look work starts.
- Which skills for which look (the Blender package, the UI skills): `library/_shared/skills.md`, Look issues.

## 9. General traps
- **The dev publish never fires:** when runners are slow, main's check sits queued. A `tools` or `gameplay` thread starts the publish by hand.
- **A merge that started no runs** (a GitHub startup failure): start `publish.yml` for dev with `new_switches` on.
- **Removing code, a switch, a remote or a save field:** search that nothing reads it, check that old saves still load, and playtest a fresh and an old save.
- **Analytics custom events** keep only a few custom fields; a fourth is dropped silently. When a funnel's steps change, rename it.
- Never save the QA place, and never join live servers for tests.
- **Shared folder writes can be lost** when several threads write at once. Read the file again a few seconds after writing.
