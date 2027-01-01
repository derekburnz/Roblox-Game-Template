---
name: menu-opens-by-itself
description: A menu, offer or pop-up opens without the player's tap, or sits over a full-screen menu
areas: [ui, design, gameplay]
match: ["opens by itself", "pop-up", "popup", "offer", "auto open", "over the menu", "closed unread"]
---
# A menu that opens by itself

**Keeps happening:** A spec wants players to notice a thing, so the screen opens on join, on level up or when a timer ends. To a player it reads as an ad and is closed unread; a young player may press buy by accident. A walk into a tutorial target can open a shop on touch the same way.

**Seen:** carried over from the first game.

**Check:**
- Every menu opens from the player's own tap. A thing worth noticing gets a mark on its button.
- No pop-up over a full-screen menu except warnings and purchase confirmations.
- Any new pop-up type is gated and rate-limited.
- Walk the tutorial's path on touch and see what each target opens.

**Scripted:** not yet. A gate scene can show what is open after a join; whether an open reads as an ad is the reviewer's.
