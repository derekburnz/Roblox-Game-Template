# Videos and big pictures

Videos and any file over 2 MB are not in git. Why: every thread and every CI run clones the repo, and the first game's clone grew by about 500 MB before they were taken out.

- **Pictures under 2 MB** may go in git under `library/` or `docs/`, and only while a guide, report, script or mockup names them.
- **Check sheets, before and after pictures, renders and drafts** go in the project's shared folder, `work/<issue>-<name>/`.
- **Videos** never go in git. Raw takes stay on the owner's PC; drafts and finals go in the shared folder.
- **A file that must outlive the Claude project** (reference videos, a final cut): put it in a zip on a GitHub release of this repo, one zip per folder, and list it in the table below. A cloud thread cannot edit releases, so a workflow uploads it. Never over 95 MB a file in git, and never a private file on a release: a release can be read by anyone who can read the repo.
- **From the owner's PC to the shared folder:** the PC cannot write there. A thread linked to the PC reads the file with its device folder tools, or the PC session pushes a small picture on the thread's branch under `library/`.

| Folder | Where its big files are | Files | Size |
|---|---|---|---|
| (none yet) | | | |
