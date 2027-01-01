# New project from this repo

Use when a new Claude project is attached to this repo and nothing else survives. If the last one stopped with work half done, read `handoff.md` first.

1. **Instructions and memory.** Ask the owner to paste `library/memory/project-instructions.md` into the new project's settings. Seed its memory from `library/memory/project-memory.md`.
2. **Shared folder.** Put `shared-folder-CLAUDE.md` at the top of the project's shared folder as `CLAUDE.md`.
3. **Start the lasting threads,** Review-QA and Sync-Agent, each with the lasting variant of `library/_templates/task-brief.md` and the model `library/coordinator/CONTEXT.md` section 2 names.
4. **Recreate only the timers that still matter** from `scheduled-tasks.md`: the sweep, and each upkeep pass.
5. **Tell the owner,** in their shape, that setup is done. Then start task threads from the open issues.

## First setup (a game just made from the template)
Do this once, before the steps above. The owner's answers to the setup questions are all it needs.
1. `python3 -I library/_tools/walk.py` lists every fill-in mark. Fill each from the owner's answers:
   - `library/_shared/owner.md`: who they are, their time zone, what needs their word, how they want to be told things.
   - `library/vault/preferences/talking-and-process.md` and its history page: the same answers, in their own words with the date.
   - `library/coordinator/CONTEXT.md` section 2: the models threads run on, for the owner's plan.
   - `library/memory/project-instructions.md` and `project-memory.md`: the text the owner pastes into the project.
   - `library/_shared/ids-and-secrets.md` and `library/areas/sync/studio-pc.md`: leave these marks until the experiences and the PC exist, then fill them the same day.
2. Read the lines marked "(starter default)" in `library/vault/preferences/` to the owner in one message. Take the mark off each line they keep, and change the ones they change.
3. Send it as one documents pull request. It holds `owner.md`, so it does not merge by itself: start Review-QA (step 3 above) and send it the pull request. Setup is done when `walk.py` prints no problem.
4. Walk the owner through `docs/setup-guide.md`: two experiences, the key, the required checks. Nothing publishes before that.

A brand new game (no issues yet) starts with one `design` thread on `library/areas/design/planning.md`: it ends when the owner agrees to the one-page design, and the build issues follow from it.
