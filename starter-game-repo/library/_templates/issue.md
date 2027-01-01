# Issue body (how the coordinator writes a small task)

Everything starts as an issue on the game repo, research included. Pick the form that fits: **Task** (build or change something), **Bug** (something is broken), **Research** (a question to answer before building) or **Claim work** (multi-PR work or a shared file). A good issue is one PR of work for one fresh thread: one area, one feature or one batch of tiny same-area fixes, done in a day.

Filed through the API, the body uses the form's headings so `issue-labels.yml` can read them: it adds the area label from `### Area` and `simple` when `### Simple` says yes. `gh api repos/<owner>/<game-repo>/issues -f title=... -F body=@file -f 'labels[]=task'` (or `bug`, `research`).

Task:
```
### Goal
<what a player sees, or what the thread delivers, in one or two lines>

### Area
<one of: ui, animation, gameplay, model, sound, vfx, store-art, tools, qa, design, growth>

### Files
<exact paths the thread changes, Config keys, numbers looked up from Config>

### Steps
1. <step>

### Done means
- [ ] <checkable result>
- [ ] Checks green, the fix merged and checked, then the issue closed (`library/_shared/rules.md` section 2, step 9)

### How to check on dev
<what the owner or Review-QA does in the dev game to see it work; "not visible" for tools work>

### Simple
<Yes: small, clear, one file or two | No: normal>

### Needs a live switch
<switch key, or "no"; anything in the first session always needs one>

### Owner's words
"<the owner's words>" (<date, owner's time zone>)

### Read first
<exact files and skills the thread reads, from the area CONTEXT: its CONTEXT.md, skill names, extra files; and each preference page the subject calls for that the area does not always read>

### Look skills
<REQUIRED; "none" only when the issue is not about how something looks. See the look rule below>

### Related issues
<numbers, or none>
```

Bug: `### What happened`, `### What should happen`, `### Where in the game`, `### Area`, `### How to check it is fixed`, `### Files`, `### Screenshot, clip or console error`, `### Simple`, `### Read first`, `### Steps`, `### Done means`, `### Related issues`. Research: `### Question`, `### What the answer is for`, `### Area`, `### Done means`, `### Sources to start from`, `### Read first`, `### Related issues`.

**Preference pages in Read first.** The area's guide already names the one or two pages it always reads, so Read first adds only the pages the subject calls for, picked from the Preferences table in `library/vault/README.md`.

**Look rule.** Every model, store-art, UI, vfx, animation or look-design issue fills `### Look skills` with the skills for its kind of work, and the same names go first in Read first. Model and store-art: the Blender skills (`blender-core`, `blender-asset-qa` as the mandatory gate, `blender-game-optimization`, `blender-retopology-uv`, `blender-export-pipelines`, `blender-to-roblox`) and `asset-pipeline`. UI: `ui-review`, `roblox-gui`, and `roblox-ui-genre-studs` when the game has that look. Effects and animation: `animation-vfx`. Why: the first game's looks went wrong again and again until the skills were named in every issue, not left to the thread.

**The triager fills every field**, so the task thread never decides what to read. Look up the exact files (`library/_shared/code-map.md`), the area CONTEXT, the skills for the kind of work from `library/_shared/skills.md` (exact names, each must exist under `.claude/skills/`), and the tools from `library/_shared/tools.md` (named in Steps).

**Done means.** Each line can be answered yes or no, and says what answers it where that is not plain (a spec, a gate scene, a cloud check, a look on dev). "The shop looks better" is not a line; "scene `ShopPhone` shows two whole rows at 667 x 375" is.

**Title.** A verb and the thing in the owner's words ("Fix shop button on small phones"). Extra labels: `launch-blocker` when it blocks launch. An issue that waits on the owner says so in a comment and takes `on-hold`.

**Split it** when it needs two areas, two PRs, a spec first (file a `design` issue and write "depends on #n" under Steps), or a file another open issue also changes. Work on a shared file (`Services/DataService.luau`, `src/shared/SaveSchema.luau`, `Remotes.luau`, the design document) or multi-PR work also gets a "Claim work" issue first (`CLAUDE.md` rule 15).

**Handoff.** When a thread stops before the work is done, it leaves a comment on the issue: what is done, what is left, the branch and PR.
