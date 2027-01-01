# Repos, connectors and ideas

What this setup is built from, and what the first game built that the starter does not ship. Read it before writing a new tool: the idea may already be proven, with its catch named here. Nothing on this page is needed to start.

## Repos

| Repo | What it is for |
|---|---|
| [Roblox-Game-Template](https://github.com/derekburnz/Roblox-Game-Template) | Where this repo came from. A fix that would help every game goes back there as an issue (its "Problem with the template" form). |
| [FileDriven-Architecture](https://github.com/derekburnz/FileDriven-Architecture) | The method behind `library/`: a short rules page, a router, one contract per area, a vault, scripts that check the pages. Not tied to games. The scripts in `library/_tools/` are its own. |
| [Roblox-Asset-Library](https://github.com/derekburnz/Roblox-Asset-Library) | Models, UI kits, code modules and sounds kept from earlier games, tagged by how much work reuse takes. Look there before building an asset or a module from nothing. |
| [rojo](https://github.com/rojo-rbx/rojo), [rokit](https://github.com/rojo-rbx/rokit), [luau-lsp](https://github.com/JohnnyMorganz/luau-lsp), [selene](https://github.com/Kampfkarren/selene), [StyLua](https://github.com/JohnnyMorganz/StyLua) | The toolchain. Rokit installs the versions pinned in `rokit.toml`; Rojo maps files to the place; the other three are the gate. |
| [ProfileStore](https://github.com/MadStudioRoblox/ProfileStore) | Session-locked saves, vendored as one file (Apache-2.0, its license beside it). |
| The skill sources | Every copied skill, its upstream and commit: `.claude/skills/THIRD_PARTY.md`. What each skill is for: `skills.md`. |

## Connectors and apps a project uses

| What | Used for | Needs |
|---|---|---|
| GitHub | Issues, pull requests, Actions, the repo itself | The Claude GitHub app on the game repo |
| Remote Control into the owner's PC | Roblox Studio (playtests, the world, screenshots through Studio's MCP server), Blender, video capture | The PC on, Studio open, one session at a time |
| Roblox Open Cloud | Publish, switches, uploads, store page, analytics, all from Actions | A key in GitHub secrets (`ids-and-secrets.md`) |
| Blender with its MCP add-on | Models and renders | Blender on the PC |
| A social scheduler (the first game used Buffer) | Queueing short videos and posts | The owner's account; posts follow `owner.md` |
| An image or video generator | Concept art, store art drafts, story clips | Every picture passes the image gate before upload |
| Obsidian (optional) | The owner reading `library/vault/` as linked notes | Nothing: the vault is plain Markdown in git |

## Built in the first game, not in this starter

Each was worth its cost there. They are left out because they are tied to that game's world or need a live game with players. Build one when its trigger shows up, as its own tools issue.

### Cloud checks that play the game (Node, no Studio)

| Idea | What it caught | Build it when |
|---|---|---|
| Play check: the whole server with the real save code, played at random for hours of game time | Errors and broken saves that only a long mixed session reaches | The game has a full loop and saves worth protecting |
| Join check: start every client controller, tap nothing, let four minutes pass | A window that opens by itself on a new or returning player | The second pop-up complaint |
| Freeze check: count each frame's reads and writes on join | A frame that does too much work and stutters on phones | The first stutter report |
| Leak check: open and redraw each menu over and over | Menus that get slower the longer the game runs | Menus redraw lists |
| Scene check: the game's own camera code for every cutscene | A camera inside a wall or pressed against decor | Cutscenes exist |
| Map check | A moved plot or street that left something unreachable | The map changes often |
| Quick screen pick: the gate scenes a diff reaches, at every size | Ran the right 8 scenes in seconds instead of all in minutes | The gate has over 100 scenes |
| Navigation crawl: tap every button, print every way into each window | Two ways into one screen, dead buttons | A UI audit |

### Watching live with the PC off (workflows that print words, never numbers)

| Idea | What it answered |
|---|---|
| Health read | Is live healthy: crashes, memory, frame rate, which versions have players |
| Errors read | Which script errors players meet, by script and line, new since a version |
| Push read | Is this live push worse than the one before it |
| Sales read | Do purchases arrive and do the books agree with the events |
| Save trail | "My progress reset": was a save kept, lost or rolled back |
| Versions line | Do dev, live and the Studio copy hold the same files and switches |
| Player feedback box | An in-game form, read daily by a thread, senders kept out of public logs |

### Keeping the process moving

| Idea | What it did |
|---|---|
| Night report | After a night of work: what merged, what waits and on what, what looks cut off |
| Old switches list | Switches on for 14 days that nothing holds, fewest code lines first |
| Full check watch and live when ready | Kept a full check pass ready for live, then finished a waiting live push with nobody watching |
| Publish watch | Restarted a dev publish that a merge failed to start |
| Nightly run | The full check plus a real server boot of dev with no player |
| Vault comment on each new issue, nightly vault report | Put the fitting check lines on the issue itself, so a thread reads them first |
| Monthly skills refresh | One issue listing copied skills that are behind their upstream |
| Owner's chat words | Kept only the owner's own lines from days of chat, so the repeat pass costs little |
| PC inbox | Moved big files (video takes) from the PC to cloud threads through a release |
| Events, codes and store setup with no publish | Timed events, redeem codes, sale prices from a file. Sale prices need a list of items every time: a run with none once halved every price |
| Screen proof code | A UI pull request had to carry the code a full screen check printed |

### Growth playbooks

The starter ships the ones in `library/areas/growth/playbooks/`. Left out, each worth writing again once there is a game to study: a competitor ad breakdown (what the top games' ads show in their first seconds), a similar-content study (which short videos of games like ours get watched), an Instagram posting guide and video edit checks.

## Ideas not built yet

- Setup that also opens the first issues. The template's `tools/make-game.sh` already makes the game repo and fills the names in one run; filing the milestone's issues from the design page is still done by the coordinator.
- A weekly read of how many issues were reopened, as the measure of whether checks hold.
- The gate scenes as the store page's screenshots: the same scenes, rendered in the real engine.
- A second game sharing one library: the skills, vault and tools in one repo, each game's code in its own. Until then, one repo per game (`choices.md`).
