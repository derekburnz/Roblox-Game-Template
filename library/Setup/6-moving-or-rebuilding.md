# Moving or rebuilding the project

A Claude project can be lost, remade or moved to another account. The library repo is what lets a new project pick
up where the old one stopped. This file is how to leave a clean handoff and how to rebuild from it.

## Before the move: write the handoff (Sync-Agent, about 30 minutes)
1. **Board.** List open issues and PRs in the game repo. Finish or close what can be, and name what is left.
2. **Memory and instructions.** Copy both word for word into `memory/` (rule: Sync-Agent keeps them equal). Copy every
   memory topic file into a dated folder (`memory/files-<date>/`), so the rebuild copies one folder.
3. **Thread folders.** Sync every thread's shared folder into `library/<Thread>/` by size compare (the mount's
   modification times can miss files). Skip superseded video drafts and anything over 95 MB.
4. **Write `HANDOFF-<date>.md` at the library root** and point the README at it. Sections that worked:
   the short version; repos and branches; Roblox ids (place, universe, group, event card ids; ids are not secret);
   secret names and where they live (never values); every workflow and what it is for; which switches are on and
   which are off on purpose; the live state (what is running, what is scheduled, which rules are in force); the
   thread roster with each one's model, effort and context file; the step list to rebuild; where everything is.
5. **Say what dies with the project:** scheduled tasks, thread ids, Remote Control links to the owner's devices.
   Write each one's replacement into the rebuild steps.

## The rebuild (coordinator first, then Sync-Agent)
1. The owner connects GitHub on the new account, installs the Claude GitHub App on both repos, creates the project
   and attaches both repos.
2. Coordinator: paste `memory/project-instructions.md` as the project instructions, load `memory/project-memory.md`
   as `MEMORY.md` and every file in the newest `memory/files-<date>/` as its own topic file, word for word. Add one
   memory line saying when the rebuild happened and that older thread ids are dead.
3. Coordinator: copy each `library/<Thread>/` to the shared folder (`cp -rn`), then start the role threads with the
   models in the handoff. Only with the owner's OK; a rebuild the owner asks for counts.
4. **Sync-Agent checks the copy:** instructions match the library file word for word; every topic file matches byte
   for byte; `MEMORY.md` differs only by the rebuild line (copy that line and its file back to the library); every
   thread folder is in the shared folder with nothing missing. Report one line.
5. The owner installs the Claude desktop app on the new account on each PC, turns on Remote Control, and signs Claude
   in Chrome in. Sync-Agent then reconnects (see `library/Sync-Agent/Sync Agent.md`, section 6).
6. Recreate only the scheduled tasks the handoff says are still due (usually just the coordinator's idle check).
7. **Clean the library** once the rebuild is checked, with the owner's OK: remove old archives, superseded handoffs,
   merged-role folders and old memory generations in one PR that lists every path. Keep the current handoff, each
   thread's context file, `Setup/`, `memory/` and anything a current file points to (grep for the path first). Fix
   the README and handoff lines that pointed at removed paths. Everything stays in git history.

## Worked example (the first game, Dec 1 to 2)
The owner moved the project to a new account on Dec 1. Sync-Agent wrote `HANDOFF-2026-12-01.md` (207 memory files,
every thread folder, 0 open issues). On Dec 2 the coordinator rebuilt from it in about 15 minutes; Sync-Agent found
the copy byte for byte equal apart from the new rebuild line, copied that back, then cleared 1,350 old files from the
library in one PR. Remote Control on the owner's PC came back the same evening once the desktop app was signed in.
