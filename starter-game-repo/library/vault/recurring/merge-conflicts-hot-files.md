---
name: merge-conflicts-hot-files
description: Two pull requests change the same shared file, and the second one conflicts or silently undoes the first
areas: [all]
match: ["conflict", "merge main", "hot file", "shared file", "overwrote"]
---
# Merge conflicts in files many threads share

**Keeps happening:** A few files are touched by almost every change: a shared list, a registry, a central config. Two threads each add their line, both pass their checks alone, and the second to merge conflicts or, worse, merges cleanly and drops the other's line.

**Seen:** carried over with the kit.

**Check:**
- Merge the newest main right before you ask for review.
- Before you touch a shared file, look at the open pull requests that touch it.
- A feature adds only its own lines to a shared file. Any other change to that file is its own small pull request.
- Better: turn the shared list into a folder with one file per entry (`library/_shared/rules.md` section 5 does this for switches), so there is nothing to conflict on.

**Scripted:** in part. `prepush.sh` merges main and stops on a conflict.
