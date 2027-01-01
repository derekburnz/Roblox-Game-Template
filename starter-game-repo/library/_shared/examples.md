# Worked examples

How each piece of this setup is used, step by step. Every example comes from the first games made with it, with
their own names swapped for placeholders. `<game-slug>` is the game folder name and `<GamePrefix>` the code prefix
that `tools/init-game.sh` filled in. Tool paths are in `tools.md`.

## 1. A feature, from ask to live
The owner writes in the project chat: "players leave before their first catch, make it faster".
1. **Issue.** The coordinator opens a Task issue (the form's headings: goal, files, read first, steps, done means)
   with the `design` label and starts a design thread on it.
2. **Spec.** The design thread writes a one-page spec (skill `gdd-onepager`) in `docs/design/<game-slug>/`: what
   changes, the switch name (`fasterFirstCatch`) and how the funnel will show it worked. The coordinator files the
   build issue from it, label `gameplay`.
3. **Build.** A gameplay thread claims the issue (`claim.sh`) and adds three small files, never a line in a shared
   list: the switch `src/shared/LiveFlagSwitches/fasterFirstCatch.luau` (`return { default = "off" }`), its go-live
   line `docs/growth/go-live/fasterFirstCatch.md` and its code-map line in `library/_shared/code-map/`, which names
   the spec that proves it. The rules go in a pure `*Rules.luau` module with a spec. It runs `prepush.sh` and opens
   a PR with a test plan, the three Proof lines and "Part of #n".
4. **Review.** Review-QA reads the PR at its head (skills `code-review-checklist`, `remote-security-checklist`) and
   on a PASS arms auto-merge. The thread that wrote it never merges it.
5. **Dev.** The merge publishes to the dev experience by itself and the new switch turns on there by itself. The
   thread looks at the change in the dev game, then closes the issue.
6. **Live.** The batch goes to live as `rules.md` section 5 says: `publish.yml` with `target=live`, the commit that
   was checked on dev and `owner_go_ahead`, then `flags.yml` to turn the switch on in live. The off state stays in
   the code, so `set fasterFirstCatch false` rolls it back in about a minute with no publish.
7. **Read.** Two days later a growth thread runs `analytics.yml` and compares the onboarding funnel before and
   after (playbook `benchmark-sheet.md`).
8. **Clean up.** After two weeks on in live with no trouble, the switch and its off path are taken out (skill
   `routine-upkeep`).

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
A UI thread needs a look at its new menu on a phone screen before review. The check is its own, never the Sync
thread's and never the owner's (`rules.md` section 6).
1. It asks the thread using Studio for its turn, then starts its own Remote Control session on the owner's PC (the
   PC's name and folder are in `library/areas/sync/studio-pc.md`).
2. It moves the clone to its commit, runs `rojo build default.project.json -o <scratch>/<GamePrefix>_q<sha>.rbxl`,
   opens that local file in Studio, sets the phone size from Lua and runs the steps. It never opens or saves the
   published place.
3. It posts the pictures and the commit it tested on the pull request, then closes Studio.
4. What Studio cannot show (real touch, a real phone's speed) goes in the end report as not checked.

## 4. A short story video with the narrator voice
A growth thread's Social Video helper plans it; a motion-fx thread renders it.
1. Write `videos/<slug>/script.txt` by the rules in `library/areas/growth/playbooks/short-video-format.md`.
2. Voice it: `python3 library/areas/growth/story-kit/src/kokoro_voice.py <workspace> <slug>`. The default is the
   voice the first game's owner picked by ear: Kokoro `am_adam` raised 4 semitones with a 0.08 wobble, the free
   match for the "In this town" trend narrator. `--pitch 3` is deeper, `--voice af_bella --pitch 0 --wobble 0` is
   a plain voice. Never clone a real person's voice.
3. Copy `story-kit/engine/videos/example/` to `videos/<slug>/`, write `shots.py`, check one frame per shot with
   `engine/run.sh <slug> --preview`, then `engine/run.sh <slug> --skip-voice --endcard card.png` for the final.
4. Watch it on a phone. The owner approves it and says when it may go out (playbook `buffer-posting.md`).
5. To change the voice later without re-rendering: `python3 story-kit/src/revoice.py <workspace> <slug> --pitch 4`.

## 5. The game page video
1. Copy `library/areas/motion-fx/video-tools/page-video/shots.example.txt` and list the takes, best moment first.
2. The motion-fx thread records each take in its own Remote Control session on the owner's PC
   (`video-tools/recording-tips.md`): real gameplay, no text, no tips or other players' names in frame.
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
1. Look at the picture first (`library/areas/review-qa/image-gate.md`), add its sha256 line to
   `.github/upload-allow.txt` in a small PR that merges itself, then upload with `upload-asset` (group-owned when a
   group owns the game).
2. Run `run-luau` with `AssetCheck.luau` and the new ids. `fetch=Success ours=true` is ready to ship. `fetch=Failure`
   is still in moderation; `ours=false` needs a re-upload owned by the group.
3. The first game found 72 user-owned pictures this way that had been silently blank for days behind fallback icons.

## 9. A restart
Only on the owner's own fresh words for that restart; an older yes never covers it. Check the build you want is already published, then run `restart-servers` with
`warn_players` on (an in-game countdown of 10 and 2 minutes, 30 seconds, then now). Note the player count before and
a minute after, and tell the owner both.

## 10. Ending a game, and moving the project
- **Ending:** `library/areas/growth/playbooks/wind-down.md` (one last seasonal update, one restart at most, remove
  unfinished work, stop away notifications, fixes only).
- **Moving or rebuilding the Claude project:** `library/coordinator/new-project.md` (write a handoff file,
  rebuild from it in about 15 minutes, check the copy byte for byte, then clean the library).
