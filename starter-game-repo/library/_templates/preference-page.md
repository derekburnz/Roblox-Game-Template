# Preference page shape (one subject of the owner's calls)

A page in `library/vault/preferences/`. Each line is one call of the owner's with its date. Their exact words go in the page of the same name in `library/vault/history/`, never here.

```
---
name: <page name, same as the file>
description: <what the page holds, in one line>
areas: [<areas that always read it, "all", or empty>]
match: [<lower-case subject words that bring the page in for an issue>]
---
# <Subject>

- **<The rule.>** <What to do.> (<date>, issue <N>)
- **<A newer rule.>** <What to do.> (<date>, issue <N>; replaces the call of <older date>)
```

- One rule per line, at most about 300 characters, with no quotes and no past cases.
- A change that goes against a dated line is sent back in review.
- A call the owner had to make twice also gets a check line in `library/vault/checks.md`.
