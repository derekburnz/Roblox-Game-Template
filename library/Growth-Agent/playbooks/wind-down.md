# Winding a game down

How to end active work on a game without hurting the players who still play it. Use it when the owner says the game
is not growing and asks to stop updates, or when the go/no-go read (`go-no-go.md`) says stop and the owner agrees.
The owner makes the call; this file is how to carry it out.

## When it is time
- Paid ads have ended and the game is not coming back on its own: new players from Home recommendations keep falling
  week on week, and day 1 retention of those players stays under the line in `go-no-go.md`.
- Nothing shipped in the last two weeks moved day 1 retention or the first ten minutes of new players.
- The owner says so in their own words. A thread never winds a game down on its own reading of the numbers.

## The steps, in order
1. **Pick the last update.** One update ships last, ideally a seasonal event that runs for weeks without new work
   (a holiday event with a daily calendar is ideal: it gives returning players a reason to log in and needs nothing
   after it opens). Write its end date in memory.
2. **One restart, if any.** The last update may need one server restart so every server runs it. The owner approves
   that one restart; after it, no more restarts unless the owner says so. Publishes stay silent and reach new
   servers only.
3. **Remove what is not finished.** An event or area behind an off switch that will never ship is removed in one PR
   (code, models, switch key), so nobody turns it on by mistake later.
4. **Stop pushing players.** Turn off away notifications and any other re-engagement push (disable the workflow and
   set its switch off). A game that is not being worked on should not call players back. Leave in-game opt-in
   prompts harmless (they may stay, but nothing sends).
5. **Stop the spend.** Ads off (the owner runs them). Social posts only on the owner's say.
6. **Drop the reads that no longer matter.** Cancel scheduled Home tests, go/no-go reads and daily ad reads. Keep one
   final baseline read of every stat (Home recommendation players first), saved in the library.
7. **Fixes only.** Bugs that hurt players still get fixed and published silently. No new features, no new switches.
8. **Hand it off.** Update the library: the handoff file (see `library/Setup/6-moving-or-rebuilding.md`), each
   thread's context file, memory and instructions, so the game can be picked up again later.

## Worked example (the first game made with this template)
- Nov 24: ads ended and Home traffic was not recovering. The owner said: finish all updates, the Christmas event is
  the last update, released with one restart.
- Nov 25: an unfinished spring area, built behind an off switch, was removed in one PR.
- Nov 29: one restart at 16:25 UTC, then the event and advent calendar switches on. Doors opened 17:00 UTC.
  The event runs to Jan 3 with 24 advent doors and nothing left to build.
- Nov 30: away notifications off (workflow disabled, its switch off).
- Dec 1: final library sync and a handoff file, so the project could move to a new account the next day.
