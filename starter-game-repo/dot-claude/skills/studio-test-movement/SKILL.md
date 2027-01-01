---
name: studio-test-movement
description: "Use before any Studio playtest, capture or check that needs the test character to go somewhere in the world. Not for code changes."
---

# Studio test movement

Why this exists: in the first game Studio runs kept getting stuck, and the map was fine. The way the test character was moved was the cause. The Studio MCP `character_navigation` tool says "Success" even when the character never arrived, held keys follow the camera and not the target, a straight `MoveTo` walks into furniture and other characters, and phone auto-jump hops low walls.

## Rules
1. Move the character only with the helper `_G.qaWalkNamed("<Spot>")` or `_G.qaWalk(point)`. The helper file is `library/areas/sync/studio-tools/qaWalk.luau` (QA only, never shipped in the game). It finds a clear stand point next to the target, turns auto-jump off for the walk, follows a PathfindingService path, checks for being stuck, recomputes the path once, and only then falls back to a teleport, which it reports.
2. Never trust `character_navigation`. Do not use it to move the character. (An outside skill may list it; ignore that line.)
3. Never hold W, A, S or D to walk. Keys are for input tests only (Space to jump, E for prompts) after the helper has placed the character.
4. Never drive `Humanoid:Move()` from a script. The ControlModule overwrites it every frame.
5. No straight `Humanoid:MoveTo` across a room. It silently gives up after 8 s, `MoveToFinished` fires about 1 stud short, and on touch auto-jump hops anything under about 7 studs. For a deliberate collision test use one `MoveTo` leg with a 2 to 4 s limit, read the end position, then cancel with `MoveTo(root.Position)`.
6. Teleport only to a clear stand point: floor below and an empty box the size of a character. A `PivotTo` that overlaps a part flings the character. Zero the root's velocity after every `PivotTo` and wait until `FloorMaterial` is not Air before walking.
7. Aim at stand points, not object centres: solid things are solid around their own position.
8. Do not interrupt the game's own walk-ups (a prompt that walks the character). It leaves states stuck.
9. Wait for the world and the spawn before walking. Never run a multi-second `execute_luau` during an opening scene (it can leave the camera Scriptable); wait outside Studio with a shell until-loop.
10. Wall and gate tests must include a moving jump, not only walking.
11. Report every walk as reached, method and seconds. A tool's "Success" is never proof of arrival.

## Load the helper
1. Start Play and wait until the character has spawned and any opening is over.
2. Paste the whole `qaWalk.luau` as one `execute_luau` on the Client datamodel. It returns "qaWalk ready" and lives in `_G` for that Play session. Paste again after every Stop and Play. A respawn needs no reload.
3. Example: `local r = _G.qaWalkNamed("Spawn") return r.reached, r.method, r.seconds`.

## Named stand points
The table `_G.qaSpots` at the top of `qaWalk.luau` maps a name to the feet position of a clear stand point. Add each place tests keep going to (the spawn, a door, a shop counter) with a position read from the running game, and list it in `library/areas/sync/studio-pc.md` with what blocks the way there. A spot that moved with the map is fixed in the same PR as the map.

## Results
Keep the newest count of test walks that reached their spot in `library/areas/sync/studio-pc.md` (for example "114 of 114 on <commit>"). A fall in that count after a map change is a real finding.
