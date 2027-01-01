# <Game Name> library

The working library of the game repo `<owner>/<game-repo>`: what a thread reads, which tools and skills it uses and which checks it passes. Threads start at [AGENTS.md](../AGENTS.md) in the repo root, which routes each issue to one area folder here. This page is only the map.

**This folder's top level holds this page and folders, nothing else.** A new page goes in the folder for its subject.

| Folder | Holds |
|---|---|
| `_shared/` | what every thread may need: `rules.md`, `folders.md` (what is where, and which area owns it), `skills.md`, `tools.md`, `code-map.md`, `owner.md`, `ids-and-secrets.md`, `media.md` (videos and big pictures), `choices.md` (set up this way on purpose), `moved.md` (where a moved or deleted page went), `lessons.md` (what happened before each rule), `repos-and-ideas.md` (repos we use and things worth building later), `examples.md` (worked examples) |
| `vault/` | the owner's preferences and the recurring issues with their checks ([home](vault/README.md)); `history/` has the owner's exact words behind a call |
| `areas/<area>/` | `CONTEXT.md` (the contract for that kind of work), `traps/` by kind of work where the area has them, its tools and references, `past-work/` for dated one-offs a page still links |
| `coordinator/` | the coordinator guide, starting or moving the project, scheduled tasks, the shared folder's guide |
| `_templates/` | the task brief, the issue body, the lasting thread status file, the `CONTEXT.md` shape, a preference page, a recurring page, a decision |
| `_tools/` | the library checks (`links.py`, `skills.py`, `tools.py`, `vault.py`, `walk.py`, `readcost.py`, `paths.py`) |
| `memory/` | word for word copy of the Claude project's memory and instructions (the Sync thread keeps it; never edit by hand after setup) |

## Keeping it clean
- Anyone may read this repo: never secrets, player names or ids, or money numbers. Pictures under 2 MB, no videos in git ([media.md](_shared/media.md)).
- A one-off deliverable (a sheet, a before and after picture, a run report) goes in the shared folder `work/<issue>-<name>/`, not here. It comes here only when a guide page links it, and it is deleted when nothing links it any more. Git history keeps every deleted file.
- A dated page (`<name>-<date>.md`) is a record: once its lasting lines are in a guide page, a playbook or the vault, delete it.
- A moved or deleted page gets a row in [moved.md](_shared/moved.md) in the same PR.
- A fact has one home. Link the page that holds it instead of saying it again.
- Before deleting or moving a file, search the whole repo for its name (pages, scripts, workflows, skills), then run the library checks from the repo root: `python3 -I library/_tools/links.py . --skip docs games assets`, `python3 -I library/_tools/skills.py`, `python3 -I library/_tools/tools.py` and `python3 -I library/_tools/walk.py`.
