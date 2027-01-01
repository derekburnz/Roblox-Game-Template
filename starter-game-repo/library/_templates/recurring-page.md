# Recurring page shape (`library/vault/recurring/<problem>.md`)

One page per problem that has come back. It says what keeps going wrong, why, and what now stops it.

```
---
areas: [<area>]
seen: <count>
last: <YYYY-MM-DD>
---
# <The problem, in the words of the report>

## What happens
<two lines>

## Why it keeps happening
<the cause, once found>

## What stops it
- <a script, a check line in `library/vault/checks.md`, a rule>, with the PR that added it

## Seen
- <date>, issue #<N>: <one line>
```
