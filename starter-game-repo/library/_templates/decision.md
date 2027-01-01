# Decision file shape

One new file per decision: `docs/decisions/<date>-<issue>-<key>.md`. Never rewrite an old one; a changed mind is a new file that names the old one.

```
# <what was decided, in one line>

- Date: <YYYY-MM-DD>
- Issue: #<N>
- Decided by: <the owner | thread, by its own pick under the owner's standing words>
- Status: <Decided | Proposed>

## What
<the choice, in two or three lines>

## Why
<the reason, and what was tried or ruled out>

## What changes
<files, scripts, rules>

Template: <yes | no>
```

The last line says whether a new game should start with this too. `yes` for a workflow, script or rule that is not about this game's content.
