# CONTEXT.md shape (the contract of one area)

Copy these headings for a new area, and keep an old one to them: `python3 -I tools/init.py area <name> "<kinds of work>"` makes the copy, and `python3 -I library/_tools/walk.py` checks the headings. Keep the page under 8 KB, because a thread reads all of it before its issue. A fact has one home: link `library/_shared/rules.md`, a skill or a vault page instead of saying it again.

```
# <FILL: area>: <FILL: the kinds of work that land here>

One job: <FILL: one sentence, what one issue in this area delivers>.

## Inputs
- Working: <FILL: the issue, and the pages it always needs>
- Owner's preferences, always: <FILL: at most three vault pages. The issue names any other>
- Reference, always: <FILL: the skills and pages every task here uses>
- Reference, by kind of work: <FILL: kind, then its page or skill, one line each>

Do NOT load: <FILL: what a thread here never needs>

## Owns
<FILL: the folders this area may write>

## Process
1. <FILL: only the steps that differ from `library/_shared/rules.md` section 2>

## Check
<FILL: how the work is checked, in one or two lines>

## Known traps
- <FILL: at most ten lines every task here trips on. More than that: pages in `traps/` by kind of work, linked from here>

## Files here
- <FILL: each page and folder beside this one, one line each. Dated one-offs go in `past-work/`>
```

An area that may start workflows or jobs adds a `## May dispatch` section before Check.
