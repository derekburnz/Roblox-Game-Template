# memory

The word for word copy of what lives in the Claude project and not in git: the project instructions and the project memory. Sync-Agent keeps it in step (`library/areas/sync/library-and-sync.md`).

- `project-instructions.md`: the project instructions as saved in the Claude project's settings. The owner pastes this text there at setup.
- `project-memory.md`: the project memory index. Each memory topic gets its own file beside it, linked from the index.

Why: a Claude project can be lost or remade, and every thread starts fresh. These copies let a new project start where the last one stopped (`library/coordinator/new-project.md`).

Rules:
- Never a secret, a player's name or id, or a money number here. A line the public-repo rule keeps out is cut and marked with an HTML comment.
- Memory holds only the owner's decisions and ids. A method, a tool or a rule belongs in the repo, where a script can check it. The tidy pass moves anything else out.
- The index stays short (under 12 KB): a long index is only partly loaded.
