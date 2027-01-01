# Recurring page shape (one problem that keeps coming back)

A page in `library/vault/recurring/`, under 4 KB, linked from a line of `library/vault/checks.md`.

```
---
name: <page name, same as the file>
description: <the problem, in one line>
areas: [<areas it covers, or "all">]
match: [<lower-case words or phrases from the verdicts and issues that show it>]
---
# <The problem, as a short title>

**Keeps happening:** <what goes wrong, and why it is easy to do>

**Seen:** <the pull requests and issues where it showed, newest last>

**Check:** <what the author and the reviewer do, so it is caught before a merge>

**Scripted:** <the script that catches it, or "not yet" and why a script cannot>
```

- A reason a review sends back twice with no page gets a page and a check line.
- A page whose check has not failed for a while, or that a script now enforces in full, is removed.
