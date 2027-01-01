# UI: screens, HUD, menus, mockups

One job: build or fix one `ui` issue: a screen that reads state from controllers, fits every device and passes the UI gate.

## Inputs
- Working: the issue, its mockup or spec under `docs/design/` if it names one.
- The owner's preferences, always: `library/vault/preferences/ui-and-look.md`. Also the pages the issue's Read first names.
- Reference, always: skills `ui-review` and `roblox-gui`.
- Reference, by kind of work:
  - one UI API you have not used: skill `roblox-ui`
  - the chunky simulator look: skill `roblox-ui-genre-studs`, only when the game has that look
  - touch, thumb zones, safe areas: skill `roblox-mobile-playtest`
  - controls and on-screen buttons: skill `roblox-input`
  - a first mockup or a look to pick: skill `concept-visuals`

Do NOT load: server code beyond the controller you read from, other areas' folders.

## Owns
`games/<game-slug>/src/client/UI/`, UI mockups in `assets/<game-slug>/ui/`, UI gate scenes in `games/<game-slug>/tools/cloudcheck/uigate-scenes/`.

## Process
1. A new screen or a visible redesign: an HTML mockup first, its picture to the coordinator, then the Luau port.
2. One ModuleScript per screen, shared pieces as their own modules. Testable logic goes in pure modules.
   - The UI reads state from controllers and reports presses. It never fires a remote or decides an outcome.
3. Every new window, card or full screen gets a gate scene: a new file in `uigate-scenes/` (copy `Example.luau`), never a line in a shared list.
4. Check phone, small phone, tablet, desktop and console sizes. An overlap fix adds a scene that warned before and is clean after.
5. Prepush, PR with before and after pictures, Review-QA, merge, seen on dev.

## Check
The `ui-review` checklist and the QoL checks in `library/areas/review-qa/CONTEXT.md` pass; the UI gate is clean (`node uigate.mjs`, run by `prepush.sh`); Review-QA PASS.

## Standing rules
- Pictures for little kids: every bonus, reward and action has a picture, not words alone.
- No menu opens by itself. No pop-up over a full-screen menu except warnings and purchase confirmations.
- Touch targets at least 44 px, with an offset height (a scale height falls under 44 px on a small phone).
- Odds are shown before any purchase of a random thing, even for coins, from one set of rules everywhere.
- Only pressable things look like buttons. Every piece says what it is: a name, one plain line, a verb or price on each button.

## Known traps
- **A connection on another piece's signal outlives your piece.** Roblox drops a destroyed instance's own connections, not the ones it made on a parent, the camera or a service. Disconnect them on your piece's `Destroying`, and cancel an endless tween the same way.
- **A gate scene that needs a switch** turns it on with `h.flag` in its own scene file. The gate puts every switch back after each scene, so a scene needs no close for switches.
- **A scene never calls `:Fire()` on a button signal:** the gate's stand-in signals have none, and the scene errors at every size.
- **"Code is too complex to typecheck"** in a big module after adding requires: move a block into a top-level helper.
- **Cast `FindFirstChildOfClass` results** (`:: UIGradient?`) before setting properties.
- **StyLua only on your own files** (run as `CLAUDE.md` says); on all of `tools/cloudcheck` it rewrites the shims.
- **Text widths are per font.** A label that fits in one font clips in another: check the gate picture after a font change.
- **Outlined text:** the outline is a `UIStroke` on the text, not the button border, or letters get holes.

## Files here
- `traps/`: make pages by kind of work (layout and text, the gate, the HUD) once Known traps passes ten lines.
- `past-work/`: one-off deliverables of past issues.
