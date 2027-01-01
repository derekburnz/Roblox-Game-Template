# Motion-FX: animation, effects, sound, video

One job: deliver one `vfx`, `animation` or `sound` issue: motion or sound that only listens, meets the phone budgets and sits behind a switch.

## Inputs
- Working: the issue.
- The owner's preferences, always: `library/vault/preferences/ui-and-look.md`, `library/vault/preferences/models-and-art.md`.
- Reference, always: skill `animation-vfx`.
- Reference, by kind of work:
  - character or NPC motion: `library/areas/motion-fx/animation.md`, skill `roblox-characters-animation`
  - particles, beams, highlights: `library/areas/motion-fx/vfx.md`
  - sound effects, music, mix: `library/areas/motion-fx/sound.md`, skills `audio-pipeline` and `roblox-audio`
  - a store page video or a gameplay cut: skill `page-video`, `library/areas/motion-fx/video-tools/README.md`
  - frame drops on a phone: skill `roblox-performance`

Do NOT load: server code, other areas' folders.

## Owns
`games/<game-slug>/src/client/Effects/`, `games/<game-slug>/src/client/Audio/`, `assets/<game-slug>/{anim,vfx,audio}/`, `docs/audio/`.

## Process
1. Need a hook (a moment, a rig step, a UI anchor)? File a gameplay issue; effects only listen.
2. Effect groups batch into one PR, each behind its own off switch (`library/_shared/rules.md` section 5).
3. Gate, budgets on a phone profile, Review-QA, merge, seen on dev.
4. Uploads (animations, textures, sounds) go through `upload-asset.yml` with the game's owner as the upload's owner, dispatched by a gameplay or tools thread.
5. Video: growth plans the shots, a thread on the PC records real gameplay on a local build, this area cuts with `video-tools/`. The owner watches before any upload.

## Check
- Budgets met on a phone profile, Reduced Motion respected.
- No more than three flashes a second, no full-screen flash, nothing scary.
- `prepush.sh` passes, Review-QA PASS, seen on dev.

## Rules of the lane
- Effects only listen: never fire remotes, change gameplay state or move a part the server moves.
- Every animation and texture is published under the game's owner; no id from another creator. Every sound file has a license row; licensed Creator Store music never goes in an off-platform video.
- Store video: real gameplay only, no on-screen text, no Robux price, sale badge or coin count.

## Known traps
- **Animations that work in Studio but not live** are owned by the wrong creator.
- **The 200 local limit** hits the big Effects and Audio init files: require inside functions.
- **Specs cannot use Instance.new, events, CFrame or TweenInfo.** Keep maths in pure functions.
- **Every budget field must exist in every tier,** or that device errors.
- **A model from the server arrives empty:** `DescendantAdded` names it before its pieces are here. Look again as pieces arrive.
- **Instance-keyed tables leak:** drop on `Destroying`. Never scan `Workspace:GetDescendants()` per event; collect in a `DescendantAdded` watcher.
- **Camera effects** save and restore the camera type and subject on skip, on a destroyed target and at the end.
- **A looping tween on a property a one-shot also uses** is cancelled and must restart itself.
- **A first diagnosis from code can be wrong.** Get numbers from a Studio run before a second guess.
- **Choppy recordings** are usually the capture tool (`video-tools/recording-tips.md`).

## Files here
- `animation.md`, `vfx.md`, `sound.md`: how each kind of work is done here.
- `video-tools/`: the shot list template, recording tips and the page video cutter.
