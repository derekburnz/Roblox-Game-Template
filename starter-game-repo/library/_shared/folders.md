# Folders: what is where, and which area owns it

Read this before you write outside your own area's folders, or to find where a kind of file lives. The files for each feature are in `library/_shared/code-map.md`. Most of these folders do not exist yet: create one when its first file arrives.

| What | Path | Owner area |
|---|---|---|
| Luau code, synced by Rojo | `games/<game-slug>/src/{server,client,shared}` | gameplay |
| UI modules | `games/<game-slug>/src/client/UI/` | ui |
| Effects and audio code, client only | `games/<game-slug>/src/client/Effects/`, `games/<game-slug>/src/client/Audio/` | motion-fx |
| Rojo project, tool configs, check gate | `games/<game-slug>/` | tools |
| CI, Open Cloud publish, live switches | `.github/`, `games/<game-slug>/tools/opencloud/` | tools |
| Tool versions | `rokit.toml` | tools |
| Design docs and decisions | `docs/design/<game-slug>/`, `docs/decisions/` | design |
| Style guide, concepts | `docs/art/style-guide.md`, `docs/concepts/<game-slug>/` (pictures a guide names; one-off sheets go in the shared folder) | model |
| UI mockups | `assets/<game-slug>/ui/` | design, ui |
| 3D sources, exports, Rojo model files | `assets/<game-slug>/{blender,exports,rbx}/` (`rbx` becomes `ReplicatedStorage.Assets`) | model |
| Animation, VFX and audio sources, license log | `assets/<game-slug>/{anim,vfx,audio}/`, `docs/audio/` | motion-fx |
| Code reviews, playtest reports | `docs/reviews/`, `docs/playtests/` | review-qa |
| Research, analytics, store page, launch plan, go-live lines | `docs/growth/` | growth |
| Devlog, setup guide | `docs/devlog.md`, `docs/setup-guide.md` | coordinator |
| Area guides | `library/areas/<area>/` | that area |
| Preferences and recurring checks | `library/vault/` | any thread adds a line; Review-QA keeps the Seen counts |
| Copy of the Claude project's memory and instructions | `library/memory/` | the Sync thread, which owns nothing outside `library/` |
| Helper roles a thread may start | `.claude/agents/` | the area that owns the role's folders |
| The shared lookups `skills.md`, `tools.md`, `choices.md`, and `library/_tools/` | `library/_shared/`, `library/_tools/` | tools |

- The one-page game design is `docs/design/<game-slug>/gdd.md`.
- `docs/setup-guide.md` says what to do when a tool is missing on the PC.
- The cloud shared folder is laid out in `library/coordinator/shared-folder-CLAUDE.md`.
- The repo root holds `CLAUDE.md`, `AGENTS.md`, `README.md` and `LICENSE` only, beside the folders and tool configs.

## Roblox words, for anyone new to it
- A **place** is one level or world file. An **experience** (also called a universe) is the published game that holds places. The game has two experiences: **live**, which players join, and **dev**, a copy that every merge publishes to.
- **Server scripts** run on Roblox's server (`ServerScriptService`), **client scripts** on each player's device (`StarterPlayerScripts`), and **ModuleScripts** are libraries either side can `require`. `ReplicatedStorage` is visible to both; `ServerStorage` only to the server.
- **RemoteEvents and RemoteFunctions** are how client and server talk. An exploiter can fire any remote with any arguments, so the server validates everything.
- **Rojo** maps folders on disk to that instance tree using `default.project.json`.
- **DataStores** are Roblox's saved key and value storage. Saves and the live switches live there.
- **Open Cloud** is Roblox's web API. GitHub Actions uses it, with a key held as a GitHub secret, to publish the place and flip switches.
- A **live switch** turns a feature on or off in every running server within about a minute, with no publish.
