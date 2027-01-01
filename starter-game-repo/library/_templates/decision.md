# Decision file shape

One decision is one new file, `docs/decisions/<date>-<issue>-<key>.md`. The date is the day of the decision, and the key is the switch or two or three words.

```
<YYYY-MM-DD>: (issue <N>) <the decision, in one or two sentences>.
Why: <the reason>.
Decided by: <the owner, with their words, or the thread, with the picks it made>.
Replaces: <an older decision file, or "nothing">.
```

- Never rewrite an old decision. When one changes, add a new file that names the one it replaces.
- A call that is not made yet, or a note for another area, starts `<YYYY-MM-DD>: Proposed for <area>:`.
