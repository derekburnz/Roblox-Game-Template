---
name: root-cause
description: Use when a bug comes back - the issue's Owner's words say "still" or "again", its Related issues name an earlier fix, or your own fix just failed. Find why it really happens before changing any code. Not for a first report of a plain bug or for new features.
---

# Root cause: find why before you fix

For a bug that has already been fixed once and came back. The biggest repeat in the first game built this way was a fix that did not hold (`library/vault/recurring/fix-did-not-hold.md`): several bugs each took three or four fix PRs, because each PR patched the first thing it saw. This skill is the order of work that stops that.

Adapted from `systematic-debugging` in [obra/superpowers](https://github.com/obra/superpowers) (MIT, `LICENSE` here); what was taken and what was left out is in `../THIRD_PARTY.md`. It adds to the repeat ask check on the vault page, it does not replace it.

**The rule: no fix before you can say the cause in one line.** "The button is dead because X sets Y before Z exists", not "the button is dead, so I raise its ZIndex". If you cannot write that line yet, you are still in step 1.

## 1. Find the cause

1. **Read the earlier fixes first.** Open every earlier issue and PR the issue names. Write down what each one changed and why it did not show in the running game (switch off or held, another path for an older save or a setting, real data longer or later than the scene's, one copy fixed of several, live on older code). The new cause is very often the thing the last fix assumed.
2. **Make it happen, from the owner's report.** The same screen, device size, save state and switches as dev (`flags.yml` action `show`). A gate scene, a unit test, or Studio. A Studio check runs in your own Remote Control session on the PC; ask the thread using Studio first, one at a time. If it will not happen, you do not know the cause yet: get more facts, do not guess. Read every error and warning in the output whole.
3. **See what changed.** `git log` on the files since it last worked, switches that turned on, a hot shared file another PR touched.
4. **Find which part breaks before you look inside one.** A bug here crosses parts: save, server service, remote, client controller, UI module, switch. Print what goes in and what comes out at each crossing, run once, and read where the value first goes wrong. Then look only there. Take the prints out before the PR.
5. **Walk back to where the bad value starts.** The place the bug shows is rarely the place it is made. Ask what called this with the bad value, then what called that, until you reach the first wrong step. Fix there, not where it shows.

## 2. Compare with one that works

Find the nearest thing that works: the same window on another device size, another build of the same kind, the same button in another window, the code before the change. List every difference, small ones too. Do not rule one out because "that cannot matter". If the code follows a pattern from another module, read that module whole, not a skim.

## 3. One guess, one test

1. Write the guess on the issue: "I think X is the cause because Y."
2. Test it with the smallest change there is, one thing at a time.
3. Right: go to step 4. Wrong: undo the change and make a new guess from what you learned. Never stack a second change on a failed one.
4. Not sure what a part does: say so on the issue and read more (the code, `roblox-dev-skill`, the engine docs). Do not build on a guess.

## 4. Fix it

1. The failing test or gate scene comes first (`checks.md`, every bug fix: see it fail, fix, see the same one pass). It starts from the owner's report, as in step 1.
2. One fix, at the cause. No tidy ups or extra changes in the same PR.
3. Every copy: a thing that exists more than once is fixed in all of them (the vault page says which kinds).
4. The PR says the cause in one line, and why each earlier fix missed it.

## Three fixes failed: stop fixing

Count the fixes on this bug, earlier PRs included. At three or more, or when each fix makes a new fault show up somewhere else, the design is the bug, not the line. Signs: the same state is kept in two places, the fix needs a wait or a retry to work, the fix adds another special case to a list of them.

Do not open fix four. Write on the issue what the three fixes had in common and the design change that would make the bug not possible (one owner for the state, one path instead of two, a signal instead of a wait). If it fits one PR, build that as the fix. If it is bigger, build the smallest safe fix now, and put the design change in your end report as a new issue for the coordinator to file, with your pick. Never wait on a person for this.

## Signs you are guessing

Go back to step 1 when you catch any of these:
- "Quick fix now, find out why later."
- "Try changing X and see."
- Several changes in one run.
- "It is probably X" with no test of X.
- A fix that works and you cannot say why.
- A `task.wait` or a retry added to make it pass.
- A fix written before the bug was made to happen.

## When there is no cause in the code

Some faults are outside: Roblox answering late, a device, an upload not owned by the game's owner. Then say on the PR what you checked and ruled out, handle it plainly (a condition to wait for with a time limit, never a bare wait; a clear fallback) and leave a warning in the output so the next report has a fact to start from. Be slow to land here: most "no cause" is a search that stopped early.
