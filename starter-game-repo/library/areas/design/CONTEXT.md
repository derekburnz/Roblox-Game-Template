# Design: specs, numbers, the first session, finding the game idea

One job: turn one `design` issue into a short spec a builder can start from without a question.

## Inputs
- Working: the issue, and the one-page design under `docs/design/`.
- The owner's preferences, always: `library/vault/preferences/game-and-store.md`, `library/vault/preferences/ui-and-look.md`.
- Reference, always: skill `gdd-onepager`.
- Reference, by kind of work:
  - no game idea yet: `library/areas/design/planning.md`, then `library/areas/design/idea-research.md`
  - the tutorial or the first minutes: `library/areas/design/tutorial.md`
  - anything that costs Robux or is random: skills `monetization-policy` and `roblox-policy-compliance`
  - a look to pick: skill `concept-visuals`
  - numbers behind a call: `library/areas/growth/CONTEXT.md` (file a `growth` issue for a new read)

Do NOT load: game code beyond `Config`, other areas' traps.

## Owns
`docs/design/`, `docs/decisions/`. Never game code.

## Process
1. Smallest testable version first, concrete numbers, and an off switch named for anything in the first session.
2. Read every number you specify from `Config` or the design doc; never one you have not looked up.
3. One dated entry with its reason as a new file in `docs/decisions/` (its README says how); an entry that adds a workflow, script or rule ends `Template: yes` or `Template: no`.
4. A look with more than one good answer: pick one by the preference pages, save the picture and name the pick in the end report. Then the build issues, one per area, each "depends on" this one.

## Check
Review-QA or any thread that did not write it reads the docs PR; a builder can start from it without a question.

## Standing rules
- Young audience: no dark patterns, no fake timers or discounts, odds always shown and the same everywhere, nothing truly limited (a limited reward can come back).
- Never reward likes or favourites. Nothing random for Robux without the full odds rule.
- If a step is too fast, raise its cost; never cut a reward players already get.
- Check every screen on phone, tablet, desktop and console; most players are on touch.

## Known traps
- **Scenes that take the camera away get skipped;** the wait before an intro lost more players than it held. A second or two with no skip, or cut it.
- **A menu that opens by itself** reads as an ad and is closed unread.
- **A target the tutorial points at can open something on touch.** Check what walking into it does.
- **Many switches on in the same two days** cannot be told apart in stats. Give a change you must measure a clean day.
- **A spec that says "better" cannot be checked.** Write what a player sees and the number that shows it worked.

## Files here
- `planning.md`: from no idea to an agreed one-page design. Ends when the owner agrees.
- `idea-research.md`: how to look at what players play now, before picking an idea.
- `tutorial.md`: the first minutes, step by step, and how to measure them.
