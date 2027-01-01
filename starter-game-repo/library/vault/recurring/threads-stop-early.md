---
name: threads-stop-early
description: A thread stops with work left, or sits blocked on a question a pick could settle
areas: [all]
match: ["stopped", "idle", "blocked", "waiting on", "never finished", "stalled"]
---
# Threads that stop early

**Keeps happening:** A thread opens its pull request and ends, so nobody fixes the red check. A thread asks a question and waits hours for an owner who is away. A thread ends its turn with planned work left and nothing set to wake it.

**Seen:** carried over with the kit. In the project it came from, the owner asked for this more than once.

**Check:**
- A thread stays with its pull request until it merges, then runs the owed check and closes the issue.
- A question a pick can settle is settled by the pick, written down.
- A turn that ends with work left says what it waits for and sets what wakes it.
- The coordinator's sweep nudges a thread that went quiet, and starts a fresh one from the issue's "Where it stands" line when it stays quiet.

**Scripted:** not yet. The claim tool can list claims that went quiet.
