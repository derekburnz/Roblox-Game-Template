# Roblox game template for a Claude project

A starting point for making a Roblox game with Claude doing the work and one person deciding. It holds no game. It holds the working setup one shipped game ended up with after two months of daily changes: the rules, the guides each kind of work reads, the checks, the skills, and the workflows that publish to Roblox.

Each new game gets its own repo, made from `starter-game-repo/`. Code, assets, rules and guides live together in that one repo.

## Start a game

### What you need
- A **GitHub** account, and a new empty repo for the game.
- **Roblox Studio** on a Windows or Mac PC, and a Roblox account.
- A **Claude plan with projects**. Remote Control into your PC is needed only when something must be seen in Studio.

You do not need a game idea. Without one, the first thread helps you find one.

### What you do
1. Create a Claude project and attach this repo and your empty game repo.
2. In the project chat, type **setup**.

Claude asks a few questions in one message, makes the game repo and tells you what waits on you. Only you can do these: create the two Roblox experiences (live and dev), make the Open Cloud key and paste it into GitHub, and turn on the required checks. `docs/setup-guide.md` in the game repo has the exact clicks.

## For Claude, when the person types "setup"

You are the coordinator of a new project. Keep every message to the owner short and lead with the answer.

1. **Ask, all in one message:** their first name and GitHub login; a game idea and working name, or none; their time zone; whether a Roblox group or their own account owns the game (a group is recommended); which Claude plan they are on; and how hands-off they want to be: may Claude act without asking, and may it push to live without asking, or do those wait for their yes?
2. **Make the game repo.** In a clone of this repo run
   `tools/make-game.sh <clone of the empty game repo> <game-slug> <GamePrefix> "<Game Name>" <owner>/<game-repo>`.
   It copies `starter-game-repo/` there and fills in the names. Commit and push to `main`. The `repo-labels` workflow creates the labels on that first push.
3. **Finish setup in the game repo.** Follow `library/coordinator/new-project.md` there, section "First setup": fill the marks from the owner's answers, confirm the starter preferences, paste the project instructions, start the two lasting threads.
4. **Walk the owner through** `docs/setup-guide.md`. Leave the repo variable `AUTO_PUBLISH` unset until the first build is worth publishing.
5. **Start work.** With no game idea: one `design` thread on `library/areas/design/planning.md`. With one: the one-page design first, then the first issues from its milestone plan.

From then on the coordinator's guide is `library/coordinator/CONTEXT.md` in the game repo.

## How the work moves

This is the way of working the first game ended up with. Each line is a rule in the starter, and `library/_shared/lessons.md` says what happened before it was one.

1. **Every ask becomes a GitHub issue** from a form, with an area label. One issue is one short thread, one feature and one pull request.
2. **A thread reads little.** `CLAUDE.md` (the rules), `AGENTS.md` (which guide to open), one area guide, and the owner's preference pages for that area.
3. **It claims the issue with a script,** builds on its branch, and runs one pre-push script that runs every check a pull request will meet.
4. **Another thread reviews it.** One lasting Review-QA thread reads every pull request and arms auto-merge. Documents-only pull requests merge themselves.
5. **A merge publishes to a dev experience,** never to live. New features ship behind a switch that is off; in dev it turns on by itself.
6. **Live gets a batch once it is checked on dev.** Whether that needs the owner's yes each time is the owner's choice at setup. Servers are never restarted without the owner's own words.
7. **An issue closes when its fix is merged and seen working,** not at merge.
8. **Mistakes that repeat become checks.** A script first, a check line second, a sentence in a guide last. The owner's corrections are kept word for word in a vault of preference pages.
9. **Nobody waits.** A blocked thread parks the step, takes the next one and says so. The owner reads only the coordinator's chat.

## What is in the starter

| Path in `starter-game-repo/` | Holds |
|---|---|
| `CLAUDE.md` | The 18 numbered rules, the Never list, commands, naming, known traps |
| `AGENTS.md` | The router: issue label to area guide |
| `library/_shared/` | `rules.md` (a thread's life, GitHub from a cloud thread, switches and publishing), and the lists below |
| `library/areas/<area>/CONTEXT.md` | One contract per kind of work: gameplay, ui, design, tools, model, motion-fx, growth, review-qa, sync |
| `library/coordinator/` | The coordinator's guide, project setup and hand-off, scheduled tasks |
| `library/vault/` | The owner's preferences by area, the recurring mistakes with their checks, the owner's exact words |
| `library/_tools/` | Scripts that check the library itself: links, guide shape and size, skills list, tools list, vault wiring |
| `library/memory/` | The project instructions text and the project memory seed |
| `dot-claude/` | 48 skills, 9 helper roles and the hard-rules hook. Becomes `.claude/` in a game repo |
| `.github/` | Issue forms and labels, and the workflows: check, automerge, publish, switches, uploads, store page, analytics |
| `games/GAME_SLUG/` | The Rojo project, starter modules (remotes, saves, switches, analytics, restart notice), unit tests, the UI gate and the Open Cloud scripts |
| `docs/` | The setup guide, the design folder, decisions and go-live lines (one file each) |

### The lists

| List | Where |
|---|---|
| Skills, with what each is for and where it came from | `starter-game-repo/library/_shared/skills.md`, sources in `starter-game-repo/dot-claude/skills/THIRD_PARTY.md` |
| Tools: every script and workflow, with when to use it | `starter-game-repo/library/_shared/tools.md` |
| Repos, connectors, and ideas the first game built that are not shipped here | `starter-game-repo/library/_shared/repos-and-ideas.md` |
| Rules learned the hard way, with what happened | `starter-game-repo/library/_shared/lessons.md` |
| Worked examples, step by step | `starter-game-repo/library/_shared/examples.md` |
| Why it is set up this way | `starter-game-repo/library/_shared/choices.md` |

## Working on the template itself

- `bash tools/check-template.sh` is this repo's own check. It runs the starter's library checks, makes a trial game in a temp folder with `tools/make-game.sh`, and runs that game's checks: the scripted checks on a real change, the unit tests, the strict type check and the UI gate. Run it before every pull request here. CI runs it with `--gate`, which adds the trial game's Rokit gate (Rojo, luau-lsp, Selene, StyLua).
- Nothing tied to one game goes in this repo: no game names, ids, player data or numbers.
- A problem found while using the template: open an issue here with the "Problem with the template" form.
- The library layout follows [FileDriven-Architecture](https://github.com/derekburnz/FileDriven-Architecture), which is the same method without the Roblox parts. Reusable models, UI kits and code from earlier games are in [Roblox-Asset-Library](https://github.com/derekburnz/Roblox-Asset-Library).

## Licences

This template is under the MIT licence (`LICENSE`).

- The skills under `starter-game-repo/dot-claude/skills/` include third-party skills. Each keeps its own `LICENSE` file where its source has one, and `THIRD_PARTY.md` in that folder lists where each came from and at which commit. Keep those files in every copy.
- `src/server/Vendor/ProfileStore.luau` in the game folder is [ProfileStore](https://github.com/MadStudioRoblox/ProfileStore) by loleris, under the Apache License 2.0, kept as shipped with two header lines added. Its license text is beside it in `ProfileStore.LICENSE.md`.
- The scripts in `starter-game-repo/library/_tools/` come from FileDriven-Architecture (MIT).
- The UI gate and test runner in `tools/cloudcheck` use [`@luau-rs/luau`](https://www.npmjs.com/package/@luau-rs/luau) from npm.
