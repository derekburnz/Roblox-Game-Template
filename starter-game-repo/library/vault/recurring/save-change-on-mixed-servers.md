---
name: save-change-on-mixed-servers
description: A save change loses data when an older server loads or writes a save a newer server touched
areas: [gameplay]
match: ["save", "wiped", "lost", "older server", "migration", "clamp", "schema"]
---
# A save change on mixed servers

**Keeps happening:** A publish reaches new servers only, so old and new servers run side by side for hours, and a player can hop between them. An old server loads a save with a value it does not know and drops or clamps it, then writes the save back. A cap raised behind a switch is cut back by a load-time clamp that does not read the switch.

**Seen:** carried over from the first game.

**Check:**
- The PR answers in words: what does a server one build older do with this save?
- A new id goes where old code leaves it alone (a new top-level key), never into a list old code filters.
- Every field has a default and a clamp, and a raised cap is allowed by the clamp before the switch turns on.
- A spec loads a new save with the old rules and an old save with the new ones.
- Never wait for old servers to empty, and never restart to get rid of them.

**Scripted:** in part. `vault-checks.sh` fails a `clean` function in a shared module that gains a key: an older server rebuilds that table without it, so a once-ever mark kept there is wiped. The older-server answer is the reviewer's.
