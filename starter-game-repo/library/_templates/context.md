# CONTEXT.md shape (the contract of one area)

Copy these headings for a new area and keep an old one to them. Aim for under 8 KB: a thread reads the whole page before its issue. A fact has one home: link `library/_shared/rules.md`, a skill or a vault page instead of repeating it. `python3 -I library/_tools/walk.py` fails when a heading is missing or the page is over size.

```
# <Area>: <what kinds of work land here>

One job: <one sentence: what one issue in this area delivers>.

## Inputs
- Working: <the issue and the docs it always needs>
- The owner's preferences, always: <at most three vault pages; the issue names any other>
- Reference, always: <skills every task here uses>
- Reference, by kind of work: <kind: page or skill>, one line each

Do NOT load: <what a thread here never needs>

## Owns
<folders this area may write>

## Process
1. <steps from claim to merge that differ from rules.md section 2>

## May dispatch
<workflows, or leave the section out>

## Check
<how the work is checked, in one or two lines>

## Known traps
<at most ten lines every task here trips on. More than that: pages in `traps/` by kind of work, linked from here>

## Files here
<each page and folder beside this one, one line each. Dated one-offs go in `past-work/`>
```
