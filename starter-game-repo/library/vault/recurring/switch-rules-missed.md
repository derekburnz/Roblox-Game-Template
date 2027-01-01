---
name: switch-rules-missed
description: A feature ships with no switch, a switch that is not fully off, or no line saying what it needs before live
areas: [gameplay, ui, motion-fx, design]
match: ["switch", "flag", "off by default", "go-live", "first session", "tutorial"]
---
# Switch rules missed

**Keeps happening:** A small change "does not need a switch" and then breaks the first minute for every new player. A switch hides the button but the server still grants the reward. A switch is added to a shared list and two PRs conflict. A switch goes live with nobody knowing it needs another one on first.

**Seen:** carried over from the first game, where this was the most common reason a PR was sent back.

**Check:**
- The switch is a new file in `src/shared/LiveFlagSwitches/`, off by default, with a comment that says what it turns on and what it needs.
- With the switch off, nothing of the feature runs: no remote answers, no save field is written, no UI shows.
- Its go-live line is a new file `docs/growth/go-live/<key>.md`, and its code-map line a new file in `library/_shared/code-map/`.
- Code reads the switch with `LiveFlags.isOn`, and a client waits with `LiveFlags.waitReady` before its first read.
- A tutorial or first-session change has a switch without exception.

**Scripted:** in part. `vault-checks.sh` fails a new switch with no go-live file, with no code-map line, or whose code-map line names nothing that proves it (a spec, a gate scene or "By eye:"), and a key written into a list in `LiveFlags.luau`. The `LiveFlags` spec fails a bad name or default. Whether off is fully off is the reviewer's.
