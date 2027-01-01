# Decisions, one file each

What was decided and why. Each decision is a file of its own in this folder, so two pull requests that each record one never conflict. There is no single decisions file: `tools/vault-checks.sh` fails a pull request that adds one.

- **Name:** `<date>-<issue>-<key>.md`, for example `2027-01-15-42-daily-gift.md`. The key is the switch, or two or three words. The date is the day of the decision, so the folder lists oldest first.
- **Holds** one entry, in the shape of `library/_templates/decision.md`: the date, the issue, the decision, why, and who decided. Use the owner's own words when they are the owner's.
- **Proposed:** a note for another area, or a call that is not made yet, starts `YYYY-MM-DD: Proposed for <area>:`.
- **Never rewrite an old one.** When a decision changes, add a new file that names the one it replaces.

Newest: `ls docs/decisions | tail`. Search: `grep -rn <word> docs/decisions/`.
