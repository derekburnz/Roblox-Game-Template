# Tools and methods: which one for which work

The one lookup for tools, as `skills.md` is for skills. Whoever writes an issue names the tool in its Steps; a thread about to write a script, a check or a workflow looks here first and uses or extends what exists. Each row says when to use it; how to run it is in the script's own header.

- A new script or workflow gets its row here in the same pull request. `library/_tools/tools.py` fails the pre-push check when one is missing.
- Dispatch a workflow as `rules.md` section 3 says. Live targets and restarts as `rules.md` section 5 says.
- Tools the first game had that are not in this starter are listed in `repos-and-ideas.md`, with what each was for.

## Every thread

| Tool | Use it when | More |
|---|---|---|
| `games/GAME_SLUG/tools/claim.sh` | Before any work on an issue: it checks the issue is open, unclaimed and named by no open pull request, then claims it | `CLAUDE.md` rule 15 |
| `games/GAME_SLUG/tools/prepush.sh` | Before every push of a branch that has a pull request. Push only after "Pre-push check passed" | `rules.md` section 4 |
| `games/GAME_SLUG/tools/newbranch.sh` | Starting new work on your branch after its pull request merged: moves it to the newest main with no reset | `CLAUDE.md` Commands |
| `games/GAME_SLUG/check.sh`, `games/GAME_SLUG/check.ps1` | The gate with the pinned Rokit tools: Rojo sourcemap, luau-lsp, Selene, StyLua (prepush runs it) | `CLAUDE.md` rule 6 |
| `games/GAME_SLUG/tools/vault-checks.sh` | Nothing to run by hand: prepush and CI run it on your diff. It fails the repeat mistakes a script can catch (a switch with no go-live file or proof, a stray file, a file cut mid line, a remote one side never names) | `library/vault/checks.md` |
| `games/GAME_SLUG/tools/githooks/pre-push`, `dot-claude/hooks/hard-rules.sh` | Nothing to run: they refuse a force push, a push to main, `--no-verify` and a live change without the owner's words | `CLAUDE.md` Never |

## The library's own checks (`library/_tools/`, Python, under a second each)

| Tool | Use it when | More |
|---|---|---|
| `library/_tools/links.py` | A library page changed: every link and heading anchor resolves (prepush runs it) | `library/CLAUDE.md` |
| `library/_tools/walk.py` | A guide changed, or setup is being finished: every area guide keeps its shape and size, the router reaches every guide, no fill-in mark is left (`--kit` lets the marks stand) | `library/coordinator/new-project.md` |
| `library/_tools/skills.py` | A skill was added, removed or named in a guide: every skill has its row in `skills.md` | `skills.md` |
| `library/_tools/tools.py` | A script or workflow was added: every one has its row on this page | this page |
| `library/_tools/vault.py` | `checks <area>` prints the check lines for your area; `selftest` proves every vault page is wired | `library/vault/README.md` |
| `library/_tools/readcost.py` | The tidy pass: what a fresh thread reads per area, in KB, against the 60 KB budget | skill `routine-upkeep` |
| `library/_tools/paths.py` | After moving or deleting files: backticked paths in the guides that no longer exist. Report only; read a hit before changing it | skill `routine-upkeep` |

## Cloud checks (`games/GAME_SLUG/tools/cloudcheck/`, Node only, no Studio)

| Tool | Use it when | More |
|---|---|---|
| `games/GAME_SLUG/tools/cloudcheck/run-tests.mjs` | Any change to a module with rules in it: runs every spec in `tests/specs/` as Studio would | `games/GAME_SLUG/tools/cloudcheck/README.md` |
| `games/GAME_SLUG/tools/cloudcheck/analyze.mjs` | Any Luau change: the strict type check, and the 200 locals limit (`--tests` includes the specs) | same |
| `games/GAME_SLUG/tools/cloudcheck/uigate.mjs`, `games/GAME_SLUG/tools/cloudcheck/uigate-checks.mjs` | Any UI change: builds the real UI at each screen size, opens every scene and fails on small buttons, tiny text, anything off screen or flickering. A new window gets a new scene file in `uigate-scenes/` | `library/areas/ui/CONTEXT.md` |
| `games/GAME_SLUG/tools/cloudcheck/rojo-tree.mjs` | Nothing to run: the two above use it to build the instance tree from the Rojo project file | same |
| `games/GAME_SLUG/tools/opencloud/flags-test.mjs` | You changed `flags.sh`: its cases against a pretend Open Cloud | its header |
| `games/GAME_SLUG/tools/automerge-test.sh` | You changed the merge rules: every case that must not merge, against a pretend GitHub | its header |

## CI and repo upkeep (run by themselves)

| Tool | Use it when | More |
|---|---|---|
| `.github/workflows/check.yml` | Every pull request and every push to main: the gate and the tests, both required | `docs/setup-guide.md` |
| `.github/workflows/automerge.yml`, `.github/scripts/automerge.sh` | A pull request with the `automerge` label merges when its checks pass; a documents-only pull request and an upload gate pull request merge the same way with no label | skill `merge-and-publish` |
| `.github/scripts/docs-paths.sh`, `.github/scripts/docs-only-since-publish.sh` | Nothing to run: the one list of what counts as a document, and the test that skips a dev publish when only documents changed | their headers |
| `.github/workflows/issue-labels.yml` | An issue is opened from a form: its Area becomes the label, and `simple` when the form says so | `.github/ISSUE_TEMPLATE/` |
| `.github/workflows/repo-labels.yml`, `.github/scripts/labels-check.py` | `.github/labels.json` changed: the labels are made on GitHub; the check fails a label GitHub would refuse | their headers |
| `.github/workflows/claims.yml` | Nothing to run: it flags an issue two threads claimed or two pull requests close (`double-claim`) | its header |
| `.github/workflows/branch-cleanup.yml` | Nothing to run: it deletes branches whose pull request merged | its header |

## Open Cloud jobs (`games/GAME_SLUG/tools/opencloud/`, each run through its workflow)

Open Cloud is Roblox's web API: it lets a workflow do what Creator Hub does, with a key kept in GitHub secrets.

| Tool | Use it when | More |
|---|---|---|
| `.github/workflows/publish.yml`, `games/GAME_SLUG/tools/opencloud/publish.sh` | Main publishes to the dev experience by itself after a green check. A live push is a dispatch with `target=live`, the checked commit and `owner_go_ahead` | `rules.md` section 5, skill `merge-and-publish` |
| `.github/workflows/flags.yml`, `games/GAME_SLUG/tools/opencloud/flags.sh`, `games/GAME_SLUG/tools/opencloud/switch-list.sh` | Read or flip a switch with no publish: `list`, `set`, `compare` dev with live, `new-on` for switches new in dev | `rules.md` section 5 |
| `.github/workflows/restart-servers.yml`, `games/GAME_SLUG/tools/opencloud/restart-servers.sh`, `games/GAME_SLUG/tools/opencloud/restart-countdown.sh` | Only on the owner's own fresh words for that restart: warns every server, then moves them to the new version | `CLAUDE.md` rule 17 |
| `.github/workflows/upload-asset.yml`, `games/GAME_SLUG/tools/opencloud/upload-asset.sh` | A picture, model or sound must become a Roblox asset owned by the group. A picture needs its sha256 line in `.github/upload-allow.txt` first | `library/areas/review-qa/image-gate.md` |
| `.github/workflows/asset-permissions.yml`, `games/GAME_SLUG/tools/opencloud/asset-permissions.sh` | An uploaded picture or sound does not load in the game: shares the ids with the experience | `library/vault/recurring/upload-does-not-load.md` |
| `.github/workflows/run-luau.yml`, `games/GAME_SLUG/tools/opencloud/run-luau.sh` | A question only a real Roblox server answers (does this asset load, what does this API return): runs one Luau file there and prints what it printed | its header |
| `.github/workflows/analytics.yml`, `games/GAME_SLUG/tools/opencloud/analytics.sh` | The daily numbers: funnels, retention and sessions, read only | `library/areas/growth/CONTEXT.md` |
| `.github/workflows/store-page.yml`, `games/GAME_SLUG/tools/opencloud/store-page.sh` | Read or set the store description from the repo. The title is the owner's | `library/areas/growth/CONTEXT.md` |
| `.github/workflows/store-media.yml`, `games/GAME_SLUG/tools/opencloud/store-media.sh` | Change the icon or the thumbnails from the repo | same |
| `.github/workflows/game-passes.yml`, `games/GAME_SLUG/tools/opencloud/game-passes.sh` | Make or change game passes from `passes.json`, and read their ids | `library/areas/growth/monetization.md` |
| `.github/workflows/dev-products.yml`, `games/GAME_SLUG/tools/opencloud/dev-products.sh` | Make or change developer products from `products.json`, and read their ids | same |
| `.github/workflows/badges.yml`, `games/GAME_SLUG/tools/opencloud/badges.sh` | List or create badges | its header |

## Setup

| Tool | Use it when | More |
|---|---|---|
| `tools/init-game.sh` | Once, right after copying the starter: fills in the game's slug, prefix, name and repo, and moves the skills, helper roles and hooks into `.claude/` | `library/coordinator/new-project.md` |

## Area tool folders

| Folder | What is in it |
|---|---|
| `library/areas/sync/studio-tools/` | Luau helpers for a Studio session on the owner's PC (walking the character to named spots) |
| `library/areas/motion-fx/video-tools/` | Cutting a gameplay video with ffmpeg (`page-video/cut.sh`), recording tips |
| `library/areas/growth/story-kit/` | The narrator voice and the steps for short story videos |

## Methods with no script

| Method | Use it when | More |
|---|---|---|
| Proof lines in the pull request (Way in, Seen, Not proven) | Every pull request: say how you reached the change, what you saw, and what you could not show | `rules.md` section 2 |
| "Closes #N" or "Part of #N" | "Closes" only when every check is done before the merge; else "Part of", and the issue closes after the fix is checked on dev | `rules.md` section 2 |
| One new file per entry | A switch, a go-live line, a decision, a code-map line, a gate scene: never a line added to a shared list, so two pull requests never conflict | `choices.md` |
| The vault loop | The owner corrects something twice, or the same mistake is fixed twice: it becomes a preference line, a check line or a script | `library/vault/README.md` |
| A Studio check on the owner's PC | Something only Studio shows (a model's look, a screen at a device size): the thread that built the change runs it in its own Remote Control session, one thread in Studio at a time, and posts what it saw | `library/areas/sync/studio-pc.md` |
| The image gate | Before any picture is uploaded: look at it, then add its sha256 line | `library/areas/review-qa/image-gate.md` |
