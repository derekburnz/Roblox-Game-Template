---
name: phone-overlap-and-clipping
description: A screen overlaps, clips or shrinks below a finger on a small phone
areas: [ui]
match: ["overlap", "clipped", "cut off", "too small", "small phone", "squished", "scroll"]
---
# Overlap and clipping on a phone

**Keeps happening:** The screen is built and looked at on a desktop size. On a small phone in landscape the same window covers the HUD, a label clips, a button with a scale height falls under 44 px, or a list does not scroll on touch.

**Seen:** carried over from the first game.

**Check:**
- The UI gate is clean at every size, and every new window, card or full screen has its own scene file.
- An overlap fix adds a scene that warned before the fix and is clean after it.
- Touch targets have an offset height of at least 44 px.
- Look at the gate's picture for the small phone, not only its pass line.

**Scripted:** the UI gate (`uigate.mjs`, run by `prepush.sh` and CI) fails on overlap, clipping and small targets in the scenes it has. A screen with no scene is not checked.
