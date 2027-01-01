# <Game Name>: rules for every session

Loaded in every Claude session in this repo. Read `AGENTS.md` next: it says which area guide to open. How a thread works is in `library/_shared/rules.md`.

- Game: <Game Name>, a Roblox game. Slug `<game-slug>`, code and asset names start with `<GamePrefix>`.
- This repo, `<owner>/<game-repo>`, is the source of truth. Treat it as public: see rule 13.
- Use judgment where a case is not covered. Other pages cite these rules by number, so a number never changes.

## Never
- Work in the live place, or edit a synced script in Studio (rules 1, 2).
- Put a secret, player name, user id, sales number or ad money number in the repo, an issue, a log or chat (rule 13).
- Restart servers without the owner's own fresh words for that restart (rule 17).
- Force-push, push to main, use `--no-verify`, or reset a branch whose PR is open. Why: armed auto-merge could merge the wrong change. `tools/githooks/pre-push` refuses these unless the command carries `OWNER_GO_AHEAD="<the owner's words>"`.
- Edit the vendored files in `games/<game-slug>/src/server/Vendor/`.

## Rules
1. **Live place.** Agents work on files and on dev, never in the live place. Commit before an agent session starts. Why: a mistake there reaches players at once.
2. **Code lives in files.** Edit scripts under `games/<game-slug>/src/`; Rojo syncs them and overwrites any Studio edit. Use Studio for the world, non-script instances, playtests, console output and screenshots.
3. **Server authority.** The client asks, the server decides. Validate every remote argument and rate-limit every remote (skill `remote-security-checklist`). Why: a player can run any code on their device and fire any remote with any arguments.
4. **Pipeline.** Each feature goes spec, build, review, QA. No agent signs off its own work.
5. **Small steps.** One feature per PR, with a test plan. Small fixes in one area may share a PR that lists what changed. Why: easy to review and roll back.
6. **Done** means three things: the gate passes (`games/<game-slug>/check.sh`, or `check.ps1` on Windows), the vault checks for your work pass, and a playtest shows no new console errors.
7. **Creator Store assets.** Check each for scripts before use (skill `roblox-creator-store-security-audit`). Why: free models are the usual backdoor.
8. **No other game's or brand's names, characters, art or audio.** Mechanics and ideas may be copied freely. Why: Roblox takes such games down.
9. **Paid random items** follow skill `monetization-policy`. Show the odds before purchase, also when the price is a currency Robux can buy.
10. **Young audience.** No dark patterns, filter all user text, match the declared maturity label.
11. **Models.** Threads and their helpers run on the models named in `library/coordinator/CONTEXT.md` section 2, at high effort or above.
12. **Decisions.** Each is a new file `docs/decisions/<date>-<issue>-<key>.md` with its date and reason (`docs/decisions/README.md`); never rewrite an old one.
13. **Secrets** stay in environment variables or GitHub secrets, never in the repo, chat or memory. Repos, issues and Actions logs can be read by anyone: no player names, user ids or money numbers there either.
14. **Explain a Roblox concept** to the owner the first time it comes up. They may be new to Luau and Studio.
15. **Issues and claims.** Every request, research included, is a GitHub issue before work starts. The exception is routine upkeep (skill `routine-upkeep`). Why: two threads must not build the same thing.
    - File it from a form in `.github/ISSUE_TEMPLATE/`, with an area label from `.github/labels.json`. Body headings: `library/_templates/issue.md`.
    - Claim it: `bash games/GAME_SLUG/tools/claim.sh <issue> <thread>`. The PR says "Closes #N" only when every check is done before the merge, else "Part of #N": an issue closes once its fix is merged and checked (`library/_shared/rules.md` section 2, step 9).
    - Open a "Claim work" issue first for work that takes several PRs or touches a shared file: the design document, `Services/DataService.luau`, `src/shared/SaveSchema.luau`, or a shared module such as `Remotes.luau`.
16. **Live switches.** Every new feature, and every tutorial or first-session change without exception, ships behind a switch that is off by default. Why: a bad first minute loses players, and a switch flips back in a minute. Files and steps: `library/_shared/rules.md` section 5.
17. **Publishing.** A merge to main publishes to dev by itself, never to live. Live gets a batch once it is merged and checked on dev; whether that needs the owner's word each time is in `library/_shared/owner.md` (Live). A publish reaches new servers only; never wait for older ones to empty, before a push or a switch. Steps: `library/_shared/rules.md` section 5 and skill `merge-and-publish`.
18. **Uploads have the game's owner.** In a group-owned game a personal upload does not load, and placeholder art can hide that for days. Check that each upload loads on dev, then on live after its push.

## Commands
- Before every push: `bash games/GAME_SLUG/tools/prepush.sh`. Push only after "Pre-push check passed". Why: a red check emails the owner. A push that only saves a branch with no PR yet needs no check (`library/_shared/rules.md` section 2, step 3).
- To start new work after a merge: `bash games/GAME_SLUG/tools/newbranch.sh`. It moves your branch to the newest main with no reset.
- The check lines for your area, before you open a PR: `python3 -I library/_tools/vault.py checks <area>`.

## Whose files
Write only in your own area's folders (`library/_shared/folders.md` lists them). For a change elsewhere, open an issue for that area, or add a "Proposed" file in `docs/decisions/`. Why: two agents in one file is the main source of merge conflicts.

Hot shared files are `Remotes.luau` and the shared UI modules in `src/client/UI/`. A feature PR adds only its own lines there; any other change to them is its own small PR. When two open PRs touch one, merge main into the second right before arming it.

A list many PRs add to is a folder with one file per entry, never one file with a line per entry (`library/_shared/rules.md` section 5).

## Naming
- Files `PascalCase.luau`. Server entry points end in `.server.luau`, client ones in `.client.luau`.
- Studio instances `PascalCase`. Placeholder parts `PH_<Thing>`.
- Assets `<GamePrefix>_<Category>_<Name>` (skill `asset-pipeline`).

## Known traps
Each area guide has more.
- **"Out of local registers":** a function, and a file's top level, holds at most 200 local variables. Group requires in a table, or require inside functions.
- **StyLua:** run it from `games/<game-slug>` with `--respect-ignores`. From the repo root it reformats the vendored files.
- **luau-lsp:** CI's result is the one that counts. Annotate a value read from a table before comparing it with nil, and type an if-expression's result before looping over it.
- **A green PR that stays "blocked"** with checks "expected": its newest run was cancelled. Turn auto-merge off and on.
- **Stacked PRs:** GitHub does not retarget a PR when its base merges, unless the base branch is deleted. Retarget it to main by hand.
- **A skill with another repo's path:** after a skill loads, its first line names its base directory. If that is not this repo's `.claude/skills/`, drop it and read ours by its path (`AGENTS.md`, Skills).
