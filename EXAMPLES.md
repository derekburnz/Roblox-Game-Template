# Worked examples

How each piece of this template is used, step by step. Every example is taken from the first game made with it
(a cat-catching cafe game, Nov 2026), with its own names swapped for placeholders. `<game-slug>` is the game folder
name and `<GamePrefix>` the code prefix that `tools/init-game.sh` filled in.

## 1. A feature, from ask to live
The owner writes in the project chat: "players leave before their first catch, make it faster".
1. **Issue.** The coordinator opens a Task issue with the `gameplay` label and routes it to Design-Agent.
2. **Spec.** Design-Agent writes a one-page spec (skill `gdd-onepager`) in `docs/design/<game-slug>/`: what changes,
   the switch name (`fasterFirstCatch`), and how the funnel will show it worked.
3. **Build.** Gameplay-Engineer claims the issue, adds `fasterFirstCatch` to `LiveFlags.KEYS` and `OFF_BY_DEFAULT`,
   builds on a `claude/` branch, runs the gate (`./check.sh`, or `tools/cloudcheck` in a cloud thread) and opens a PR
   with a test plan and "Closes #n".
4. **Review.** Review-QA-Agent reviews the PR at its head (skills `remote-security-checklist`, `luau-conventions`),
   asks Sync-Agent for a Studio check if the change is visual, then arms auto-merge.
5. **Live.** The merge publishes to new servers by itself (`publish.yml`). Within the hour Gameplay-Engineer runs
   `flags.yml` with `set fasterFirstCatch true`. The off switch stays, so `set fasterFirstCatch false` rolls it back
   in about a minute without a publish.
6. **Read.** Two days later Growth-Agent runs `analytics.yml` and compares the onboarding funnel before and after
   (playbook `benchmark-sheet.md`).

## 2. A switch read at server start
A seasonal prop that is built once when a server starts reads its switch after the first store read:
```lua
if LiveFlags.waitReady(10) and LiveFlags.isOn("winterProps") then
	WinterProps.build()
end
```
Without `waitReady`, a plain (default-on) switch that is off in the store still reads on for the first second of
every new server, and the prop goes up everywhere. The first game shipped exactly that bug once.

## 3. A Studio check on the owner's PC
Review-QA-Agent needs a look at a new menu on a phone screen.
1. It sends Sync-Agent the steps through the coordinator: build from main, open the menu, screenshot at phone size.
2. Sync-Agent starts Remote Control on the owner's PC (name and folder are in memory), pulls the game repo, runs
   `rojo build -o Dev.rbxlx`, opens the local file in Studio and runs the steps. It never opens or saves the
   published place.
3. Phone sizes need the Device Simulator, which needs computer use on Studio: Sync-Agent asks the owner once.
4. Sync-Agent sends back the pictures and the commit it tested.

## 4. A short story video with the narrator voice
Growth-Agent's Social Video helper plans it; Motion-FX-Agent renders it.
1. Write `videos/<slug>/script.txt` by the rules in `library/Growth-Agent/playbooks/short-video-format.md`.
2. Voice it: `python3 library/Growth-Agent/story-kit/src/kokoro_voice.py <workspace> <slug>`. The default is the
   voice the first game's owner picked by ear: Kokoro `am_adam` raised 4 semitones with a 0.08 wobble, the free
   match for the "In this town" trend narrator. `--pitch 3` is deeper, `--voice af_bella --pitch 0 --wobble 0` is
   a plain voice. Never clone a real person's voice.
3. Copy `story-kit/engine/videos/example/` to `videos/<slug>/`, write `shots.py`, check one frame per shot with
   `engine/run.sh <slug> --preview`, then `engine/run.sh <slug> --skip-voice --endcard card.png` for the final.
4. Watch it on a phone. The owner approves it and says when it may go out (playbook `buffer-posting.md`).
5. To change the voice later without re-rendering: `python3 story-kit/src/revoice.py <workspace> <slug> --pitch 4`.

## 5. The game page video
1. Copy `library/Motion-FX-Agent/video-tools/page-video/shots.example.txt` and list the takes, best moment first.
2. Sync-Agent records each take on the owner's PC (`video-tools/recording-tips.md`): real gameplay, no text, no tips
   or other players' names in frame.
3. `video-tools/page-video/cut.sh RAW_DIR shots.txt` makes the 20 second 1920x1080 cut. The owner uploads it.

## 6. The daily numbers
`analytics.yml` runs every morning by itself. To read on demand: Actions > analytics > Run workflow, `days` 7.
Lead the write-up with the players the game lives on (for a game that grows from Home recommendations: new players'
day 1 retention and the first ten minutes), then the rest as context. The biggest "Lost since the step before" in
the onboarding funnel is the next thing to fix.

## 7. Store page, pictures, passes and badges
- **Text:** edit `tools/opencloud/store-page.txt` in a PR, merge, run `store-page` with `set`.
- **Icon or a Home thumbnail test:** `store-media` with `icon <path>` or `home <path>` then `home-test <ids>`. Before
  any icon or title, list what a new player really sees in the first three minutes and promise only that.
- **A game pass:** add it to `tools/opencloud/passes.json` (named and priced as final; passes cannot be deleted),
  run `game-passes` with `create` (it stays off sale), put the printed id in Config, and only once the code that
  grants it is merged set it on sale. Paid random items follow the `monetization-policy` skill every time.
- **Badges:** add a line to `tools/opencloud/badges.txt`, run `badges` with `create <key>`. Creates are free only.

## 8. An uploaded picture that does not show
1. Upload with `upload-asset` (group-owned when a group owns the game).
2. Run `run-luau` with `AssetCheck.luau` and the new ids. `fetch=Success ours=true` is ready to ship. `fetch=Failure`
   is still in moderation; `ours=false` needs a re-upload owned by the group.
3. The first game found 72 user-owned pictures this way that had been silently blank for days behind fallback icons.

## 9. A restart
Only on the owner's word. Check the build you want is already published, then run `restart-servers` with
`warn_players` on (an in-game countdown of 10 and 2 minutes, 30 seconds, then now). Note the player count before and
a minute after, and tell the owner both.

## 10. Ending a game, and moving the project
- **Ending:** `library/Growth-Agent/playbooks/wind-down.md` (one last seasonal update, one restart at most, remove
  unfinished work, stop away notifications, fixes only).
- **Moving or rebuilding the Claude project:** `library/Setup/6-moving-or-rebuilding.md` (write a handoff file,
  rebuild from it in about 15 minutes, check the copy byte for byte, then clean the library).
