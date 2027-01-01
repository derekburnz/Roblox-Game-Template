# Skills: which to use for which work

A skill is a folder of know-how a thread loads by name: `.claude/skills/<name>/SKILL.md`. An area's `CONTEXT.md` names the skills for its kinds of work, and an issue's Read first names the ones for that issue. This page is the list they pick from. `python3 -I library/_tools/skills.py` checks it: every skill folder has a row here, and every skill a guide names has one too.

How a skill reaches a thread:
- **listed:** its description is in every thread's context, so it loads when the work fits.
- **name-only:** only its name is listed (`skillOverrides` in `.claude/settings.json`); it loads when the issue, a `CONTEXT.md` or a person names it. Name these in Read first. Why: every listed description costs context in every session, and the first game had over forty.
- **Is it ours?** When two game repos are attached to one session, a skill of the same name in the other repo can take the name. The first line after a skill loads says `Base directory for this skill:`. If it is not this repo's `.claude/skills/`, drop it and read our file by its path. Never put `paths:` in a skill's front matter: such a skill is held back until a matching file is touched, and the other repo's skill takes the name meanwhile.

The From column is `ours`, `outside` (with its licence and pinned commit in `.claude/skills/THIRD_PARTY.md`) or `host` (the host provides it, so it has no folder here).

## House skills

| Skill | Use it for | From | Areas | Loads |
|---|---|---|---|---|
| `luau-conventions` | Writing or reviewing any Luau: strict mode, layout, the Remotes module, UI in code | ours | gameplay, ui, motion-fx, review-qa | listed |
| `remote-security-checklist` | Any remote, purchase, save or world interaction on the server | ours | gameplay, review-qa | listed |
| `merge-and-publish` | Handing a PR to auto-merge, the dev and live publish, switch jobs, restarts, uploads | ours | gameplay, tools, review-qa | listed |
| `monetization-policy` | Anything that costs Robux or looks random: odds, passes, products | ours | gameplay, ui, design, growth, review-qa | listed |
| `ui-review` | Every screen, HUD piece, card or toast; UI sign-off | ours | ui, design, review-qa | listed |
| `code-review-checklist` | Reviewing a PR: severity scale, what to check, the verdict format | ours | review-qa | listed |
| `asset-pipeline` | Models from Blender to Rojo files: scale, budgets, naming, pivots | ours | model, motion-fx | listed |
| `audio-pipeline` | Sounds and music: sourcing, licenses, uploads, SoundGroups | ours | motion-fx | listed |
| `animation-vfx` | Animation, tweens, particles, glows, beams, highlights | ours | motion-fx | listed |
| `gdd-onepager` | A design spec or a change to the one-page design | ours | design | listed |
| `playtest-report` | Playtest write-ups and tickets | ours | review-qa, sync | listed |
| `routine-upkeep` | A red check on main, the tidy pass, the repeat pass, the vault inbox, the setup audit, old switches out, the report after the owner was away: clear it with no new issue | ours | coordinator, tools, review-qa | listed |
| `studio-test-movement` | A Studio check or capture where the test character walks somewhere | ours | sync, review-qa | listed |
| `repeat-pass` | The weekly look at what keeps going wrong or what the owner keeps having to say | ours | tools, coordinator | name-only |
| `root-cause` | A bug that came back: find the cause before any fix | ours | gameplay, ui, motion-fx | name-only |
| `find-skills` | No row here fits the work and a skill might do it better. Searches, weighs and reports. Never installs | ours | tools | listed |
| `page-video` | Cutting the store page video or a gameplay video: review rounds, what the store page takes, checks | ours | motion-fx | name-only |
| `concept-visuals` | Rough looks before a build: mockups, grayboxes, vote pages | ours | design, model, ui | name-only |
| `devlog` | A devlog entry at a milestone, when the owner asks | ours | coordinator | name-only |

## Outside skills

| Skill | Use it for | From | Areas | Loads |
|---|---|---|---|---|
| `roblox-dev-skill` | Current engine and Luau facts, Studio MCP tools, an API you have not used | outside | gameplay, tools, sync | listed |
| `roblox-gui` | Layout and fit on phones, tablets, desktop, console | outside | ui | listed |
| `roblox-ui` | How one UI API works (StyleSheets, UIListLayout, CanvasGroup) | outside | ui | name-only |
| `roblox-ui-genre-studs` | The chunky simulator look, only when the game has it | outside | ui | name-only |
| `roblox-input` | Controls, keybinds, touch buttons, gamepad, cameras | outside | gameplay, ui | listed |
| `roblox-performance` | Lag, frame drops, memory, network cost, phone crashes | outside | gameplay, motion-fx | listed |
| `roblox-testing` | Unit tests and test design | outside | gameplay | listed |
| `roblox-characters-animation` | Humanoid, Animator, tracks and tweens in depth | outside | motion-fx | name-only |
| `roblox-audio` | Audio API and Sound details | outside | motion-fx | name-only |
| `roblox-mobile-playtest` | Phone checks: safe areas, thumb zones, text size | outside | ui, motion-fx, review-qa | name-only |
| `roblox-code-review` | Is this API deprecated, and what replaces it | outside | review-qa | name-only |
| `roblox-release-operations` | A release, smoke test or rollback plan | outside | gameplay, tools, review-qa | name-only |
| `roblox-doctor` | A tool missing or broken on the owner's PC | outside | tools, sync | name-only |
| `roblox-policy-compliance` | Policy risk: odds, ads, age labels, IP | outside | design, growth, review-qa | listed |
| `roblox-creator-store-security-audit` | Any Creator Store or third-party asset before use | outside | model, motion-fx, review-qa | listed |
| `roblox-publishing-discovery` | Icon, thumbnails, store copy, first impression | outside | growth, model | name-only |
| `roblox-analytics-instrumentation` | Planning events and funnels | outside | growth | name-only |
| `roblox-analytics-liveops` | AnalyticsService API, live configs, events | outside | growth, gameplay | listed |
| `roblox-community-ops` | Player feedback, reports, update notes | outside | growth | name-only |
| `find-resources` | Free models, textures, sounds, music, icons and their licenses | outside | model, motion-fx | listed |
| `blender-core` | Any Blender work; routes to the other Blender skills | outside | model, ui, motion-fx | name-only |
| `blender-asset-qa` | The required gate for every Blender mesh | outside | model, review-qa | name-only |
| `blender-game-optimization` | A model too heavy for phones | outside | model | name-only |
| `blender-retopology-uv` | Retopology and UVs | outside | model | name-only |
| `blender-export-pipelines` | Exporting from Blender, and checking the exported file | outside | model | name-only |
| `blender-to-roblox` | Checks and export settings for Roblox, uploads | outside | model | listed |
| `unslop` | A last pass on words people read: store copy, update notes, social posts | outside | growth, coordinator | name-only |
| `ponytail` | Any code or script: the smallest change that fully does the job, reusing what is there. Where the house rules differ, `luau-conventions` wins | outside | gameplay, ui, motion-fx, tools, model, review-qa | listed |
| `karpathy-guidelines` | Any code or script, with `ponytail`: say what you assume, touch only what the task needs, set a check that proves it | outside | gameplay, ui, motion-fx, tools, model, review-qa | listed |

## Plugins on the owner's account
Plugin skills show to every thread as `plugin:skill` and are not in this repo. When a guide or issue names a bare skill, it means the one in `.claude/skills/`. The tidy pass compares the plugin skills a session lists with this table and adds a use or skip line for any new one.

| Plugin skill | Use or skip |
|---|---|
| <FILL: each plugin skill the owner's account has, with "use for ..." or "skip: ours cover it". Write "none" when there is none.> | |

## Rules
- No skill fits: finish with what is here and name the gap in your end report (skill `find-skills`). A `tools` issue reads and routes a found skill before any thread uses it.
- An outside skill is read in full at a pinned commit and copied by hand, never with an installer. Leave out anything that installs, calls out, needs a key or waits on a person. Never edit a copied skill in place.
- A new skill is done when it has its row here, its `THIRD_PARTY.md` row when it is from outside, its `skillOverrides` line when it is name-only, and a line in the `CONTEXT.md` of each area that should use it.
