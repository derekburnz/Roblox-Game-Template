# Preference page shape (`library/vault/preferences/<subject>.md`)

One page per subject. Newest call first. The owner's exact words in quotes, with the date; the rule it sets in plain words; the check that proves a PR followed it.

```
---
areas: [<area>, <area>]
match: [<word in an issue title or body that means this page applies>]
---
# <Subject>: what the owner wants

## Standing
- <a rule in one line> ("<the owner's words>", <date>). Check: <script line, gate scene or what to look at>.

## Replaced
- <an older call and what replaced it, so nobody brings it back>
```
