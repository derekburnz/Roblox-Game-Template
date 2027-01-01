---
name: merge-and-publish
description: How a thread hands a reviewed pull request to GitHub auto-merge instead of waiting on CI, how the game publishes to Roblox from GitHub Actions without Studio, how live switches are flipped and when servers may be restarted. Use when a PR is reviewed and ready, when the owner asks to publish or roll back, when a switch must go on or off, or when a merge, publish or flags run fails.
---

# Merge and publish

GitHub Actions takes the waiting out of the pipeline. The workflows live in the repo, so they work the same from a cloud thread, the owner's PC or the owner's phone.

## 1. Queue a merge with GitHub auto-merge

Rule: a pull request merges once a separate reviewer has passed its exact head and the required check is green. Nobody waits on CI by hand. Auto-merge waits for main's required check (the ruleset in `docs/setup-guide.md` step 9): `Rojo sourcemap, luau-lsp, Selene, StyLua`.

1. Queue only a pull request you would merge by hand right now apart from CI: the reviewer's findings are addressed, its test plan is written, it targets `main`, it is not a draft and it has no `on-hold` label.
2. Turn auto-merge on with a merge commit (never squash or rebase, so history stays one shape). With the GitHub tools: enable auto-merge with merge method MERGE. From a shell: `gh pr merge <n> --auto --merge`.
3. End your turn. A failed check leaves auto-merge on: push the fix and it merges once the new run passes. A push after the review needs the reviewer to confirm the new head first (a push that only merges main in is "same code" and needs only a quick confirmation). A merge conflict blocks auto-merge: merge main in by hand, resolve and push. Never force-push.
4. When GitHub refuses because the pull request is already green ("clean status"), merge it directly with a merge commit, or add the `automerge` label: the `automerge` workflow merges it once both required checks pass on its newest commit, and drops the label with a comment on a conflict.
5. A green pull request that stays "blocked" with required checks "expected" usually has a cancelled run as its newest. Turn auto-merge off and on again to start a fresh run.

The required check must report on every pull request or auto-merge waits forever. So never put `paths` filters on `check.yml`'s `pull_request` trigger and never rename the `gate` job without changing the ruleset with it.

Plain documents pull requests (a `.md` under `docs/` or `library/`, a skill's `.md`) merge themselves once the checks pass, with no review queue and no publish; so does an upload gate pull request that only adds lines to `.github/upload-allow.txt`. Anything that names a store page, a price, odds or the go-live list still goes to Review-QA (`.github/scripts/automerge.sh` has the exact rules).

Two pull requests that both add a live switch never conflict on it: each switch is a file of its own (section 3).

## 2. Publish: dev first, then live

There are two experiences. **Dev** is a private copy where every merge lands by itself. **Live** is what players join. `.github/workflows/publish.yml` builds `default.project.json` with Rojo and uploads it through Open Cloud (`games/<game-slug>/tools/opencloud/publish.sh`).

- **Dev, automatic:** with the repo variable `AUTO_PUBLISH` set to `true`, the tip of main is published to dev after every check run on main that passes. A merge of documents only is skipped, and the file `.github/publish-hold` holds every automatic publish while it exists.
- **New switches turn on in dev by themselves.** After a dev publish, the `dev-switches` job runs `flags.sh new-on`: every off-by-default switch that was never set in dev is turned on in dev and in Studio's store, unless it is listed in `tools/opencloud/dev-switch-hold.txt`. A switch that was ever set, on or off, is left as it is. So a merged feature can be seen on dev with nobody flipping anything.
- **Confirm it landed:** take the `publish` run created after the merge and check that its upload job ran and printed "Published version N". A green run can be a skipped one. Never say "on dev" from a merged pull request alone.
- **Live:** dispatch `publish.yml` with `target` `live`, `commit` the full 40-character sha that was checked on dev, and `owner_go_ahead` carrying the owner's words for live. The run refuses a commit that is not on main, a commit with no passed check run on main, and a run with `restart_servers` ticked (a live restart is section 4). Standing words ("push checked work to live without asking") are written in `library/_shared/owner.md` with their date; without them, ask each time.
- **After a live push, match the switches:** `flags.yml` with `action` `compare` lists where dev and live differ. Turn on in live each switch that was checked on dev (`target` `live`, `action` `set`, with `owner_go_ahead`), one run at a time.
- **Who sees it:** running servers keep their old version; new servers start on the new one. That is normal. Never wait for older servers to empty, and never restart to hurry them (section 4).
- **Roll back:** flip the feature's switch off (section 3), which takes a minute. A whole build: publish the earlier commit the same way.
- **Failures:** a missing secret fails the first step with that message. A 401 or 403 means the key lacks a permission or its IP list blocks GitHub. A 409 means a Studio session has the place open: close Studio and run it again. Roblox answering 5xx is retried by the script.
- **Limits:** Open Cloud place publishing cannot update some instance types made only in Studio (for example unions and EditableMesh). If assets start using them, publish those changes from Studio.

## 3. Live switches (ship dark, switch on, keep the off switch)

A new feature ships behind a switch: a new file `games/<game-slug>/src/shared/LiveFlagSwitches/<key>.luau` that returns `{ default = "off" }`, with a comment saying what it turns on and what it needs. Copy `exampleFeature.luau`. One file per switch means two pull requests never edit one list.

1. The same pull request adds the go-live line as a new file `docs/growth/go-live/<key>.md` and the code-map line as a new file in `library/_shared/code-map/`, and wraps the feature in `LiveFlags.isOn("<key>")`. A client waits with `LiveFlags.waitReady()` before its first read. `vault-checks.sh` fails the pull request when one of the files is missing.
2. It merges and publishes while off, so nothing changes for players. On dev it turns on by itself (section 2).
3. Look at it on dev. Then push to live and turn it on there, the same hour: held work is unshipped work.
4. By hand: dispatch `flags.yml` with `target` (`dev`, `studio` or `live`), `action` (`show`, `set`, `clear`, `compare`, `new-show`, `new-on`), `key` and `value`. One run at a time; read the job log to confirm. Servers pick a change up within about a minute.
5. Tell the growth thread the exact UTC minute each live switch went on. Before and after reads split on that minute.
6. Something wrong? `value: false` (or `action: clear`) is the instant rollback. Then fix forward in a new pull request.
7. Retire a switch once its feature has long been on for everybody (skill `routine-upkeep`, "Old switches out"). Never give a new switch a retired one's name: the stored value would start it on.

All switch values of an experience sit in one DataStore entry, read once a minute by each server. Why: one entry per switch outgrew a new server's read budget once the first game had a few dozen switches.

Code reaches a server only when that server starts, so a switch turned on is live only on servers new enough to contain the feature. Servers older than the publish ignore a key they do not know.

A feature that changes saved data needs more care: an older server must not drop or mangle a save a newer server wrote. Save new data where old code leaves it alone, and test that before the merge (`library/vault/recurring/save-change-on-mixed-servers.md`).

Every change to the tutorial or the first session ships behind a switch, with no exception. A broken first minute loses new players before anyone can react.

## 4. Restarts

A restart moves every running server onto the newest version and disconnects every player. Rule: never restart unless the owner says so in their own words. Publishing silently to new servers is the default.

When the owner does ask:
1. Check the build they want is already published (section 2). Never restart onto an old build.
2. Record the live player count just before and 30 to 60 seconds after, so the cost of the restart is known. The public endpoint `https://games.roblox.com/v1/games?universeIds=<universe id>` has the field `playing`.
3. Dispatch `restart-servers.yml` with `target` `live` and the owner's fresh words for this restart in `owner_go_ahead` (with `warn_players` on, every server shows its players a countdown first: 10 and 2 minutes, 30 seconds, then now). That workflow is the only way to restart live: `publish.yml` refuses a live run with `restart_servers` ticked, because the standing words that allow a live publish never cover a restart. The countdown needs `universe-messaging-service:publish` on the key; without it the run warns and restarts with no countdown.
4. Tell the owner the minute it finished and both player counts.

`AUTO_RESTART` stays unset unless the owner asks for automatic restarts.

## 5. Other Open Cloud jobs

The starter repo also ships:
- `upload-asset.yml`: uploads pictures (Image or Decal) or sounds (Audio) from the repo, one file or a batch of up to 20, and prints each `rbxassetid`. It runs on main and refuses any file whose sha256 and path are not on `.github/upload-allow.txt` (the image gate: `library/areas/review-qa/image-gate.md`). The owner of the upload is the group in `ROBLOX_GROUP_ID`, else the user in `ROBLOX_OWNER_USER_ID`. Every run makes new assets, so upload once and commit the id. Audio counts against the owner's monthly allowance.
- `asset-permissions.yml`: `list` prints every `rbxassetid` the shipped code uses; `grant` gives the experience Use permission on each, so assets owned by a person keep working in a group-owned game. Run `grant` after new ids land.
- `repo-labels.yml`: creates the labels in `.github/labels.json` whenever that file changes on main.

- `analytics.yml`: the daily read (funnels, players and day 1 retention, benchmark items, first sessions, custom events, audience). Runs every morning by itself and on demand. Worked example: run it with `days` 7, read the biggest "Lost since the step before" in the funnel tables, and lead the write-up with new players' day 1 retention.
- `store-page.yml`: `show` reads the game's name and description; `set` writes them from `tools/opencloud/store-page.txt` on main, so the text is reviewed in a PR first.
- `store-media.yml`: the icon, the gallery thumbnails and the Home thumbnail test. The English gallery itself is changed in Creator Hub (Roblox has no key route for the source language).
- `game-passes.yml` and `dev-products.yml`: create what is missing from `passes.json` or `products.json` (off sale until the code that grants it is merged), print the Config lines for the ids, and change a price or sale state. Passes cannot be deleted, so name and describe each as final first.
- `badges.yml`: list badges, create free ones from `badges.txt` (every create sends a cost of 0, so it can never spend Robux), or turn old ones off.
- `run-luau.yml`: runs a read-only Luau file from `tools/opencloud/` inside a real Roblox server for a place version. `Smoke.luau` requires every module; `AssetCheck.luau` says whether fresh uploads load yet (still in moderation fails).
- `branch-cleanup.yml`: deletes branches whose pull request merged. `dry_run` is on by default.

Each one's key permission is in `docs/setup-guide.md` step 8. Add a new job the same way (a small script under `tools/opencloud/`, a manual workflow, the key from the secret, the narrowest permission) as its own pull request. Remember that Actions logs on a public repo are public: never print a key, a player name or a user id.

After any upload, check the asset is owned by the game's owner (the group, when a group owns the game) and that it draws in the live game. A user-owned asset in a group-owned game fails silently.
