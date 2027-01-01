# Scheduled tasks

Scheduled tasks live in the Claude project and die when it is deleted, so they are written here. The thread named as owner creates each one. Give times in UTC in the task and in the owner's time zone when reporting. Every firing costs usage: create a task only when its job exists and delete it when the job is done.

## Recurring
| Name | When | Owner | Prompt |
|---|---|---|---|
| The sweep | every 20 minutes while any issue or PR is open | Coordinator | "Sweep. Follow `library/coordinator/CONTEXT.md` section 5. If no issue or PR is open, pause this task." |
| Lasting threads refresh | once a day | Coordinator | "Replace Review-QA and Sync-Agent with fresh threads: `library/coordinator/CONTEXT.md` section 4." |
| Tidy pass | every 3 days | Coordinator | "Start one thread: Routine upkeep, tidy pass, skill routine-upkeep. Checklist in `library/coordinator/CONTEXT.md` section 6." |
| Repeat pass | every 7 days | Coordinator | "Start one thread: Routine upkeep, repeat pass, skill repeat-pass." |
| Daily stats read (optional, once the game has players) | once a day, a set hour | a growth thread | "Daily read. Read yesterday's funnels by device, playtime marks, new and returning players and day 1 return from the analytics workflow. Compare with the benchmark sheet. Save the read. Tell the coordinator only if something is clearly better or worse." |

## One-shot patterns (fill in the times when the event happens)
| Name | When | Owner | Prompt |
|---|---|---|---|
| Benchmark read, plus 24 hours | start + 24 h | a growth thread | "Benchmark +24 h read. The start minute is in the benchmark sheet. Read the onboarding funnel and playtime marks by device for players who joined after the start. Compare with the before numbers and the lines to beat. Save the read, add one line to the sheet, tell the coordinator in plain words." |
| Benchmark read, day 1 | start + 2 days | a growth thread | "Benchmark day 1 read: next day return for the first full day after the start, against the before number and the lines in the sheet. Save, add a line to the sheet, tell the coordinator." |
| Benchmark read, day 7 | start + 8 days | a growth thread | "Benchmark day 7 read: week later return for the first players, day 1 for the week, minutes per player. Save, add a line to the sheet, tell the coordinator." |
| Go or no-go read | the decision day set in the sheet | a growth thread | "Go or no-go read. Use the thresholds written in the benchmark sheet before the test began; do not move them. Send the verdict in plain words with one simple chart." |
| Switch read | one full day after a switch went on | a growth thread | "Before and after read for switch <key>, on at <UTC minute>. Read the funnel step it touches, by device, for the day before against the day after. Say how many players and whether that is too few to trust. File a `design` issue if the numbers call for a change." |

## Rules
- A task that names an event which was cancelled is deleted, not left to fire.
- When a project is remade, recreate only tasks that have not fired, and do by hand any missed one that still matters.
