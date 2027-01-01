# Library and sync (sync area): read before a library or memory sync

The library is the `library/` folder of the game repo, with the entry guide `AGENTS.md` at the repo root. It holds the area guides, the owner's preferences and a word for word copy of project memory. Why it exists: a Claude project's shared folder and memory can be lost and every thread starts fresh, so the library is what lets a new thread, or a whole new project, start where the last one stopped.

Learned the hard way: the first game kept its library in a second repo. Two repos meant two clones, two sets of checks and pages that named files the other repo had moved. One repo with `library/` inside it ended that.

## Layout
`AGENTS.md` routes; the map of `library/` is `library/CLAUDE.md`. The shared project folder holds deliverables by issue (`work/<issue>-<name>/`), laid out in `library/coordinator/shared-folder-CLAUDE.md`.

## Writing (any thread, in its own area)
1. Branch from the newest `origin/main` (the branch your session gives you).
2. Edit your own area folder. Update a file in place rather than adding a version beside it; never let a `.md` shrink without reading why.
3. Secret scan the change: `ghp_`, `gho_` or `github_pat_` followed by 30 or more characters, `sk-` followed by 20 or more, `AKIA` followed by 16, `BEGIN ... PRIVATE KEY`. Stop and tell the coordinator on a hit.
4. `python3 -I library/_tools/links.py . --skip docs games assets` passes (every relative link resolves).
5. Commit, run `prepush.sh` (a documents-only branch passes in seconds), push, open a PR. A library PR is documents only: its checks pass in about a minute, its merge starts no dev publish, and it merges itself on green. Never force-push: a forced snapshot once wiped hundreds of files from a library like this one.

## Sync routine (Sync-Agent)
1. Copy project memory and the project instructions into `library/memory/` word for word whenever they change (`project-instructions.md`, `project-memory.md`, one file per topic). Cut only what the public-repo rule keeps out (money numbers, account status, names), marked with an HTML comment.
2. Secret scan, links check, one commit, one PR touching only `library/`.

When to sync: when memory or the instructions change, before a lasting thread is replaced, near the weekly usage limit, or when asked. No scheduled sync: each costs usage.

## Cleanup
The rules are in `library/CLAUDE.md` (Keeping it clean): deliverables live in the shared folder, a page comes here only when a guide links it, and it goes when nothing links it. Delete in one commit that says what went and why, and add a row to `library/_shared/moved.md` for anything moved. Git history keeps the rest. Every thread and every CI run clones this repo, so it must stay small: pictures under 2 MB may go in `library/`; videos and anything bigger go in the shared folder, never in git (`library/_shared/media.md`).
