---
name: state-not-carried
description: A new state field or function exists on the server but never reaches the screen, with every check green
areas: [gameplay, ui]
match: ["nil", "not showing", "never updates", "snapshot", "field", "nobody calls"]
---
# New state that never arrives

**Keeps happening:** State travels in hops: the save, the server's snapshot, the remote, the client controller, the screen. A new field is added at the first hop and the last, and one hop in between builds its own table and drops it. Types are loose across a remote, so nothing fails: the screen just shows nothing. The same happens to a new function nobody calls.

**Seen:** carried over from the first game.

**Check:**
- Search each hop for the field by name and list the hops in the PR.
- Search for the callers of every new function.
- See the value on screen in a real run, not only in a spec of one hop.

**Scripted:** in part. `vault-checks.sh` fails a new module function that no code line calls, and a new remote that the server or the client never names. The hops in between are the author's and the reviewer's.
