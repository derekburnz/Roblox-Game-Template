---
name: stray-or-cut-files
description: A pull request carries files that are not part of the change, or a file that was cut off while being written
areas: [all]
match: ["scratch file", "stray file", "cut off", "truncated", "pasted twice", "unrelated file"]
---
# Stray or cut files in a pull request

**Keeps happening:** A scratch or temp file is committed with the change. A formatter run from the wrong folder rewrites hundreds of files. A long file is written in one go and stops mid line, or a block is pasted twice.

**Seen:** carried over with the kit.

**Check:**
- Read the list of changed files against the merge base before you push: every file in it belongs to the issue.
- Each changed file ends the way its kind should.
- A change far bigger than its issue is stopped and looked at, not explained away.

**Scripted:** in part. `vault-checks.sh` fails a new file with a scratch name, any change to a vendored file and a code file that ends mid line or in a comment. A file of another area is the reviewer's.
