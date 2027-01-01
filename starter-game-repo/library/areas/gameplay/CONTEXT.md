# Gameplay: server, remotes, saves, Config, world placement in code

One job: build or fix one `gameplay` issue in Luau, server authoritative, behind a switch, merged and seen on dev.

## Inputs
- Working: the issue, and its spec under `docs/design/` if it names one.
- The owner's preferences, always: `library/vault/preferences/game-and-store.md`. Also the pages the issue's Read first names (table: `library/vault/README.md`). A PR that goes against one is sent back.
- Reference, always: skills `luau-conventions`, `remote-security-checklist` and `merge-and-publish`.
- Reference, by kind of work:
  - a purchase or anything random: skill `monetization-policy`
  - save shape: `SaveSchema.luau` in the game's shared folder, and the "Claim work" rule for shared files
  - tests: skill `roblox-testing`
  - a client screen too: `library/areas/ui/CONTEXT.md` (and claim the UI part)
  - an engine API you have not used: skill `roblox-dev-skill`
  - a release or rollback: skill `roblox-release-operations`
  - controls, touch buttons, gamepad or cameras: skill `roblox-input`
  - lag, frame drops, memory or network cost: skill `roblox-performance`
  - analytics events in code: skill `roblox-analytics-liveops`
  - a bug that came back: skill `root-cause`

Do NOT load: other areas' folders, `docs/growth/`, old reports.

## Owns
`games/<game-slug>/src/server`, `src/shared` (game rules, save shape, remotes), client controllers. Not: `src/client/Effects`, `src/client/Audio` (motion-fx), `src/client/UI` looks (ui), models (model).

## Process
1. Claim, build on your branch. Add the switch, its go-live line and its code-map line, each a new file (`library/_shared/rules.md` section 5).
2. Game rules go in pure `*Rules.luau` modules with a spec. Services call them.
3. Prepush, PR with the test plan and, for any save change, the answer to "what does a server one build older do with this?". Review-QA, merge.
4. Confirm the publish's upload job ran and the switch turned on in dev. A change players can see: look at it yourself (`library/_shared/rules.md` section 6), never a checklist for the owner.

## May dispatch
- `publish.yml` and `flags.yml` for dev or studio: to turn something off, or `new-on` after a hand publish.
- `upload-asset.yml`, one run at a time.
- A live target only as `library/_shared/rules.md` section 5 says. Never `restart-servers.yml` on live without the owner's own fresh words.

## Check
- `prepush.sh` passes.
- Review-QA PASS at the head, and the publish's upload job ran.
- You looked at it on dev when players can see it.

## Known traps
- **200 local limit** also hits client modules (a server check does not catch it). Hang new state on a table, require inside functions.
- **A new state field must be copied at every hop** from server snapshot to screen, or it arrives nil with green checks.
- **New saved ids on mixed servers:** an old server can drop an id it does not know. Save it where old code leaves it alone (a new top-level key) and test that before the merge. Never wait for old servers to empty.
- **Raising a cap behind a switch** needs the save's load-time clamp to allow it, or fresh servers cut players back.
- **A green publish can be a skipped one.** Take the run created after the merge and check its upload job.
- **Publish and restart share a queue:** a newer waiting run cancels an older one. Check none is queued before a hand publish.
- **A remote that may not exist yet:** `FindFirstChild` plus `ChildAdded`, never an endless wait.
- **Weak tables with Instance keys** are not reliably collected: use a strong table cleared on `Destroying`.
- **Telemetry fields** are small fixed sets; measures go in the event's value. An extra field is dropped silently.
- **Passes and products have ids per experience.** Dev and live each need their own, picked by the place at run time.
- **Load time loses players.** Keep the save load and the UI build off each other's critical path.
- **Selene fails on any warning,** often an unused require left after moving code. Never assign to a bare `_`.

## Files here
- `tools/`: make it when the first helper script of this area arrives, and give each a row in `library/_shared/tools.md`.
- `past-work/`: one-off deliverables of past issues, named with the issue number.
