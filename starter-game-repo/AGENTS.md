# Which guide to read

This page only routes. `CLAUDE.md` holds the studio rules and is already loaded. Every path is from the repo root.

**New Claude plan or project, and the old one has stopped?** Read [library/coordinator/handoff.md](library/coordinator/handoff.md) first: where things stand and what to connect.

## Read in this order, and nothing else
1. `library/_shared/rules.md`: how a thread works, from claim to end report.
2. Your area's `CONTEXT.md`, from the table below. It names the skills, tools and files for each kind of work.
3. The owner's preference pages: the ones your area always reads, plus the ones your issue names. The table in [library/vault/README.md](library/vault/README.md#preferences) says which.
4. What the issue's `Read first` and `Look skills` fields name. If one is empty or names a skill that does not exist, find the right one in `library/_shared/skills.md` and fix the issue body.

Then, when you need them:
- **Before you open a PR,** run the checks for your area: `python3 -I library/_tools/vault.py checks <area>`. Name a second area when your change touches its files. Do not open all of `library/vault/checks.md`. A miss is CHANGES NEEDED.
- **Before you write a script, check or workflow,** or work around a site or app you cannot reach, look in `library/_shared/tools.md` and use or extend what is there.
- **To find a feature's files,** read `library/_shared/code-map.md`. The issue's Files field comes from it.
- **To find whose folder something is,** read `library/_shared/folders.md`.
- **When no skill of ours fits,** use skill `find-skills`. It never installs anything: finish with what we have and name the find in your end report. A `tools` issue reads and routes the found skill before any thread uses it.

## Skills
- A skill is `.claude/skills/<name>/SKILL.md`. Some show only their name in your list (`skillOverrides` in `.claude/settings.json`); load one when a guide, an issue or a person names it.
- After a skill loads, check its first line. If `Base directory for this skill:` names another repo, drop it and read ours at the path above. Why: a project with two game repos attached has skills and helper roles (`.claude/agents/`) with the same names in both.

## Route by the issue's label
| Issue label or ask | Area folder | Thread |
|---|---|---|
| `gameplay` (server, remotes, saves, Config, world placement in code) | [areas/gameplay](library/areas/gameplay/CONTEXT.md) | task |
| `ui` (HUD, screens, menus, buttons, UI wiring) | [areas/ui](library/areas/ui/CONTEXT.md) | task |
| `design` (specs, numbers, economy, tutorial flow, decisions; finding the game idea) | [areas/design](library/areas/design/CONTEXT.md) | task |
| `tools` (CI, publish, switches, Open Cloud, uploads workflow) | [areas/tools](library/areas/tools/CONTEXT.md) | task |
| `model`, `store-art` pictures (Blender, areas, icons, store pictures) | [areas/model](library/areas/model/CONTEXT.md) | task |
| `vfx`, `animation`, `sound` (effects, motion, audio, video cuts) | [areas/motion-fx](library/areas/motion-fx/CONTEXT.md) | task |
| `growth` (stats, funnels, store copy, go-live list, research, social video) | [areas/growth](library/areas/growth/CONTEXT.md) | task |
| `qa`, reviewing a PR, test plans, image gate | [areas/review-qa](library/areas/review-qa/CONTEXT.md) | lasting |
| Studio on the owner's PC, library and memory sync | [areas/sync](library/areas/sync/CONTEXT.md) | lasting |
| Coordinator: writing issues, starting threads, daily resets | [coordinator](library/coordinator/CONTEXT.md) | coordinator |

- An issue that spans areas goes to its first pipeline step: design, then build, then review, then QA.
- A look issue (model, store-art, ui, vfx, animation, look design) must have its `Look skills` field filled: `library/_shared/rules.md` section 8.
- A task thread is short and fresh: one issue, one PR, then it ends. A lasting thread is replaced by a fresh one about once a day and starts from its area's `status.md`.

## Where other things are
- Work state is on GitHub (issues, PRs, checks), never in a page here.
- The map of `library/` is `library/CLAUDE.md`.
- The cloud shared folder is laid out in `library/coordinator/shared-folder-CLAUDE.md`.
- Why a rule exists, and what happened before it did: `library/_shared/lessons.md`. No thread reads it by default.
