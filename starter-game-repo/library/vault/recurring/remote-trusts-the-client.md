---
name: remote-trusts-the-client
description: A remote handler acts on what the client sent without checking type, range, ownership or rate
areas: [gameplay]
match: ["remote", "exploit", "validate", "rate limit", "ownership", "trust"]
---
# A remote that trusts the client

**Keeps happening:** The handler is written for the honest client that the same PR also wrote. A player can fire any remote with any arguments, as often as they like: a negative amount, another player's item, a table where a number was expected, a hundred calls a second.

**Seen:** carried over from the first game.

**Check:**
- Every argument is checked for type and range, ids against the catalog, and the thing acted on belongs to that player.
- The state allows the action now, the player is close enough, and the remote is rate-limited.
- Nothing yields between the check and the spend.
- Text a player typed is filtered before anyone else sees it.

**Scripted:** in part. `NetService.on` takes a rate limit with every handler, so none is registered without one, and `vault-checks.sh` fails a new remote that one side never names. The checks inside the handler are the reviewer's (skill `remote-security-checklist`).
