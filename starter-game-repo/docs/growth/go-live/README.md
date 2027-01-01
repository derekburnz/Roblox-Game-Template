# Go-live list, one file per switch

Every switch has a file here named `<key>.md` with one line: the key, its issue, what it needs before live (an upload, a store item, a check on dev) and when it may go live. `tools/vault-checks.sh` fails a new switch file that has none. Copy `exampleFeature.md`.

- A batch goes live once it is merged and checked on dev (`library/_shared/rules.md` section 5). After a live push, match live's switches to dev with `flags.yml` action `compare`.
- When a switch has been on in live for two weeks with no trouble, its code becomes the only path and its three files go: the switch file, this file and its test of the off state (skill `routine-upkeep`, old switches out).
