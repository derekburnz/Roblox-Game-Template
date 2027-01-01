# Choices in this repo

What is set up this way on purpose, one line each, so a reader does not "fix" it. The reasons and dates of later choices go in `docs/decisions/`; the rules are in `CLAUDE.md`, `AGENTS.md` and `library/_shared/rules.md`.

## Where this came from
- This repo began from the Roblox-Game-Template starter, which is the way one shipped Roblox game ended up working after two months of daily changes. What that game learned the hard way is in `library/_shared/lessons.md`.
- The library layout (a short `CLAUDE.md`, a router `AGENTS.md`, one `CONTEXT.md` per area, a vault of preferences and recurring checks, scripts that check the pages) is built on [FileDriven-Architecture](https://github.com/derekburnz/FileDriven-Architecture), taken 2027-01-01. Its `METHOD.md` says why each part exists and its `ADOPT.md` how to bring the method to a project that is not a Roblox game. The files here are a copy, so this repo works with no network and no link back.
- The scripts in `library/_tools/` are that kit's own (MIT, same owner), copied whole. Two carry a small patch for this layout: `tools.py` also looks in `.github/scripts`, the game's `tools/` folder and the hooks folder, and both read the skills and hooks from the template's own folder before setup has moved them into `.claude/`. Take a newer kit by copying its files again and putting those two patches back.

## Repo and tools
- One game, `games/<game-slug>/`, synced by Rojo. Code lives in files; Studio holds the world only.
- One repo per game, with the library inside it. Why: a rule and the script that checks it change in one PR.
- `rokit.toml` pins every tool, and CI and `prepush.sh` use those exact versions. A tool bump is a PR with nothing else in it, because a formatter bump reformats code.
- Every text file checks out with Unix line endings (`.gitattributes`), Windows included, because StyLua and the gate compare bytes.
- The repo may be public: no secrets, player names, user ids or sales numbers. Keys are GitHub secrets; ids are repo variables.
- Videos and files over 2 MB are not in git (`library/_shared/media.md`).
- The repo root holds `CLAUDE.md`, `AGENTS.md`, `README.md` and `LICENSE` only, and the top of `library/` holds `CLAUDE.md` and folders only. A new page goes in the folder for its subject.
- The person who owns the game is called "the owner" in every file; their name is in `library/_shared/owner.md` only.
- Fill-in marks are plain text: the word FILL and a colon inside angle brackets, followed by what goes there, for a value the coordinator fills once at setup (`library/_tools/walk.py` fails while one is left); plain `<angle brackets>` for a value that differs per use.

## Code
- Small starter modules, not a framework: `NetService` (remotes, rate limits), `Guard` (argument checks), `DataService` on a vendored ProfileStore (session-locked saves), `SaveSchema` (save shape and migrations), `Telemetry` with `TelemetryRules` (analytics, 3 custom fields at most) and `RestartNoticeService` (the in-game restart countdown).
- Game rules sit in pure `*Rules.luau` modules so they get specs. Tests and the UI gate run on Node with a WebAssembly Luau (`tools/cloudcheck`), with no Studio, as a second required check. The starter UI is a tiny example HUD so the gate has something to check; replace it.
- Each live switch is a file of its own in `src/shared/LiveFlagSwitches/`, and its go-live line a file in `docs/growth/go-live/`, so two PRs never touch one list.
- All switch values are stored in one DataStore entry. Why: one entry per switch outgrew the read budget of a new server once the game had a few dozen switches.

## Work and merging
- Every request starts as a GitHub issue with an area label. Short task threads take one issue each; Review-QA and Sync-Agent are the lasting threads, replaced daily.
- An area is a guide a thread reads, not a standing thread. Helper roles in `.claude/agents/` are modes of the thread that starts them.
- Planning (finding the game idea) is a design task that ends when the one-page design is agreed.
- GitHub's own auto-merge (merge commit) comes first; the `automerge` label is the fallback. A PR that changes only guides and notes merges itself on green checks; `CLAUDE.md`, `AGENTS.md` and `.claude/` settings, hooks and agents still go to Review-QA.
- An upload gate PR (only lines added to `.github/upload-allow.txt`, title starting `Upload gate:`) merges itself on green checks. Off switch: repo variable `UPLOAD_GATE_AUTOMERGE=false`.
- The vault's checks are lines a script runs where one can. Why: a reader forgets; a script does not.

## Publishing
- There are two experiences: live and dev. Merges to main publish to dev when `AUTO_PUBLISH` is true. `AUTO_PUBLISH` stays unset until the first build is worth publishing, and `AUTO_RESTART` stays unset.
- Live gets a build or a switch change only with the owner's words on the run (`owner_go_ahead`); standing words recorded in `library/_shared/owner.md` count. A restart needs fresh words every time.
- A publish reaches new servers only. Nobody waits for older servers to empty.
- Uploads have the game's owner (the group, when a group owns the game), because a personal upload does not load in a group-owned game. One `upload-asset` workflow takes pictures and sounds; who owns the upload comes from repo variables.
