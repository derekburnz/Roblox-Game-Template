---
name: game-and-store
description: The owner's calls on what ships, how it reaches players, and the store page.
areas: [gameplay, design, growth]
match: ["switch", "live", "publish", "restart", "store", "price", "pass", "reward", "tutorial", "first session", "ads"]
---
# Game and store

Each line is one call. The lines marked starter default are where the first game's owner ended up; they stand until this owner says otherwise. Their exact words go in [history](../history/game-and-store.md).

- **New features ship off.** Every new feature, and every tutorial or first-session change without exception, sits behind a switch that is off by default. (starter default)
- **Dev first, then live.** A merge publishes to dev. A batch goes to live once it is merged and checked on dev, then live's switches are matched to dev. (starter default)
- **Never restart servers** without the owner's own fresh words for that restart, and never wait for older servers to empty before a push or a switch. (starter default)
- **Switches on right away.** A switch goes on the same hour its PR is checked; an off switch stays as the fast way back. (starter default)
- **Never cut a reward players already get.** If a step is too fast, raise its cost. (starter default)
- **No dark patterns.** No fake timers or discounts, odds shown before any purchase of a random thing, nothing that nags. (starter default)
- **The store is the owner's.** The title, store settings, prices, uploads to the page and ad budgets change only by their hand. Threads prepare the text or picture. (starter default)
- **The page promises only what the first minutes show.** Never "free" in store text or ads. (starter default)
- **Money numbers stay private.** Sales, revenue and player counts never go in the repo, an issue or memory. (starter default)
