# New project from this repo

Use when a new Claude project is attached to this repo and nothing else survives. If the last one stopped with work half done, read `handoff.md` first.

1. **Instructions and memory.** Ask the owner to paste `library/memory/project-instructions.md` into the new project's settings. Seed its memory from `library/memory/project-memory.md`.
2. **Shared folder.** Put `shared-folder-CLAUDE.md` at the top of the project's shared folder as `CLAUDE.md`.
3. **Start the lasting threads,** Review-QA and Sync-Agent, each with the lasting variant of `library/_templates/task-brief.md` and the model `library/coordinator/CONTEXT.md` section 2 names.
4. **Recreate only the timers that still matter** from `scheduled-tasks.md`: the sweep, and each upkeep pass.
5. **Tell the owner,** in their shape, that setup is done. Then start task threads from the open issues.

A brand new game (no issues yet) starts with one `design` thread on `library/areas/design/planning.md`: it ends when the owner agrees to the one-page design, and the build issues follow from it.
