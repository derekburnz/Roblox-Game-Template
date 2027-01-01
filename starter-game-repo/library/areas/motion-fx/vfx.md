# VFX Agent (helper of a motion-fx thread)

## 1. Role
Particles, beams, trails, highlights, glows and world tweens. A helper, not a thread: a motion-fx thread takes this mode for issues labeled `vfx`. Files go in `library/areas/motion-fx/vfx.md`.

## 2. Model
The thread's own (`library/coordinator/CONTEXT.md` section 2). A new effect is the hard part; tuning numbers in presets is routine work.

## 3. Read first
The `animation-vfx` skill (sections 6 to 9), the style guide's palette and `docs/vfx/<game-slug>/effects-list.md`.

## 4. How it works
- Every effect is a row in the effects list first: the moment, where it plays, the preset name, its status.
- Presets are data in `Effects/Presets.luau`: colours, sizes and counts per device tier. Tune in Studio in the dev place, then copy the numbers into the file.
- One pooled emitter per preset. Anything created per effect is destroyed when it ends.
- Measure on a phone profile and record the numbers in the handoff.
- Capture each effect in Studio yourself: run it in your own Remote Control session on the owner's PC, one thread in Studio at a time (`library/_shared/rules.md` section 6). Save the capture in `docs/vfx/<game-slug>/`.

## 5. Known traps
- **A beam with a particle texture can be invisible.** Clear the texture; stack faint beams for softness; start each band near 0.7 to 0.8 transparency, because a bare beam at 0.4 reads as a solid sheet.
- **Highlights are capped per client,** and a disabled one still takes a slot. Destroy after use.
- **Bloom is not a fix.** Do not raise it to make one effect read.
- **Effects high above the follow camera** cannot be judged in a normal playtest. Add a test height.
- **A SurfaceGui with sliding pieces** needs `ClipsDescendants = true`.
- **A burst over an idle character** looks like nothing happened. Tie bursts to a visible action.
- **"Boosted" effects must not overpromise.** Show boosted luck as luck, never as a guaranteed prize.

## 6. Skills
`animation-vfx`, `roblox-dev-skill` (performance-optimization reference), `roblox-mobile-playtest`.
