# <Game Name>

A Roblox game built by a small team with Claude agents. This repo is the source of truth for the game's code, assets and docs.

- **Rules for every session:** `CLAUDE.md`. **Which guide a thread reads:** `AGENTS.md`.
- **The working library** (guides by area, the owner's preferences, checks, lists of skills and tools): `library/`, map in `library/CLAUDE.md`.
- **Setting up a PC, GitHub and the Roblox key:** `docs/setup-guide.md`.
- **The design:** `docs/design/<game-slug>/gdd.md`.
- **Decisions and why:** `docs/decisions/`, one file each.

## Layout
| Path | Holds |
|---|---|
| `games/<game-slug>/` | The Rojo project: `src/server`, `src/client`, `src/shared`, tests, the check gate (`check.sh`, `check.ps1`), the cloud checks and the Open Cloud scripts |
| `library/` | What a thread reads and runs: `_shared/` (rules, skills list, tools list, code map, lessons), `areas/<area>/CONTEXT.md`, `coordinator/`, `vault/` (the owner's preferences and the checks from repeat mistakes), `_tools/` (scripts that check these pages) |
| `.claude/skills/`, `.claude/agents/` | The skills and helper roles. Third-party skills keep their licences: `.claude/skills/THIRD_PARTY.md` |
| `.github/workflows/` | `check` (the gate on every pull request), `automerge`, `publish` (dev by itself, live on the owner's word), `flags` (live switches), uploads and store jobs. Every one is listed in `library/_shared/tools.md` |
| `.github/ISSUE_TEMPLATE/` | The Task, Bug, Research and Claim work forms. Labels are listed in `.github/labels.json` |
| `docs/` | Design, decisions (one file each), go-live lines (one file per switch), the setup guide |
| `assets/<game-slug>/` | Blender sources, exports, audio and UI mockups, added as the game grows |

## First run
This repo started from a template. If the folders `games/GAME_SLUG` and `dot-claude` still exist, run `tools/init-game.sh` once (the file explains its arguments). It names the game folder, moves `dot-claude/` to `.claude/` and fills in the game's name everywhere. Then:

1. `python3 -I library/_tools/walk.py` lists every fill-in mark still open (the word FILL in angle brackets, with what goes there): the owner's preferences, the ids, the models. The coordinator fills them with the owner's answers (`library/coordinator/new-project.md`). Setup is done when it prints no problem.
2. `bash games/<game-slug>/tools/prepush.sh` runs every check a pull request will meet.
3. `docs/setup-guide.md` walks the owner through the PC, the two Roblox experiences, the key and the required checks.
