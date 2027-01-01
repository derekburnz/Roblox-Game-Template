# Studio on the PC (sync area): read before any job that uses Roblox Studio on the owner's PC

The facts below are filled in by the first thread that works on the PC and kept current by every one after it. A fact found the hard way (a real path, a size, a quirk) goes here the same day, so the next session does not guess.

## PC layout
- Device and folder row in the device list: <FILL: the PC's name and the folder a Remote Control session starts from>
- Game clone on the PC: <FILL: path of the clone>. Keep it on a detached head: `git fetch origin`, then `git checkout --detach origin/main`.
- Scratch places and captures: a scratch folder outside the clone. Never commit captures from the clone.
- Tools: Rokit's tools (`rokit.toml`), Studio, the GitHub CLI signed in as the owner.

## Build and open a test place
1. Move the clone to the commit under test and report its sha.
2. `cd games/<game-slug>` then `rojo build default.project.json -o <scratch>/<GamePrefix>_q<sha>.rbxl`.
3. Open that file in Studio. Close the previous scratch window first, and only a window whose title names a scratch place.
4. Set switches for the test before Play: `ReplicatedStorage:SetAttribute("LiveFlag_<key>", true)` from the server side (a local place has no DataStore, so the attributes are the switch state).
5. Set the device with the device simulator from Lua, then start Play and wait until the character has spawned before the first call.

## What Studio cannot show
- Real touch and a real gamepad: the simulator changes the screen size, not the input.
- Real device speed and memory: those come from live stats.
- Saves on a local place, a second player, purchases, and the text filter (it passes everything).
- First-session steps on an owner account with perks: use a seeded fresh save.

## Pictures and video
- Pictures for an issue go to the shared folder `work/<issue>-<name>/`, under 2 MB each. Names of real players never appear in a picture: set a test display name first.
- Videos never go in git. Raw takes stay on the PC; the cut goes to the shared folder.
- Video takes use a local build with a seeded test save, not the dev place.

## Cleanup rules
Never save or publish a place; nothing touches dev or live; no passwords or codes; no live servers. Close scratch windows by process id only after the title check. Remove worktrees from the clone; delete local branches only once their PR is closed or merged.

## Real paths and quirks found so far
- <FILL: instance paths, frame sizes, input offsets and quirks, one line each, as they are found>
