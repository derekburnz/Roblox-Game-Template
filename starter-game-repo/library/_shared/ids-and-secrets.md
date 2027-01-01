# Ids, secrets and repo variables

Names and places only. A secret's value is never written in a file, in memory or in chat. The owner creates each one and pastes it once into GitHub. The click-by-click steps are in `docs/setup-guide.md` step 8.

## Ids (not secret)
The coordinator fills these at setup.
- Live: universe <FILL: live universe id>, place <FILL: live place id>.
- Dev: universe <FILL: dev universe id>, place <FILL: dev place id>. Every merge publishes here.
- Owner of every upload: <FILL: group name and id, or the owner's user>.
- Switch store: `<GamePrefix>_Flags` in each experience; Studio playtests of the dev place read `<GamePrefix>_Flags_dev` in the dev experience.

## GitHub Actions secrets (repo > Settings > Secrets and variables > Actions > Secrets)
| Name | What it is | Used by |
|---|---|---|
| `ROBLOX_PUBLISH_KEY` | Open Cloud API key with access to the live and the dev experience | `publish`, `restart-servers`, `flags`, and `upload-asset` and `asset-permissions` when there is no group key |
| `OWNER_KEY` | Optional. A key made by the account that owns the group | `analytics`, `store-media` and `badges` on a group-owned game, where Roblox refuses a member's key |
| `ROBLOX_GROUP_KEY` | Optional. Open Cloud key created under the group, with `asset:read`, `asset:write` and `asset-permissions:write` only | `upload-asset` and `asset-permissions` for a group-owned game |

## Repo variables (same page, Variables tab; not secret)
| Name | Value | What it does |
|---|---|---|
| `ROBLOX_UNIVERSE_ID`, `ROBLOX_PLACE_ID` | the live experience and its start place | where a live publish and a live switch go |
| `ROBLOX_DEV_UNIVERSE_ID`, `ROBLOX_DEV_PLACE_ID` | the dev experience and its start place | where every merge publishes. A dev run with these unset fails; it never falls back to live |
| `AUTO_PUBLISH` | `true` once wanted | every passing merge to main publishes itself to dev |
| `ROBLOX_GROUP_ID` | the group id, when a group owns the game | `upload-asset` makes the group the owner of each upload |
| `ROBLOX_OWNER_USER_ID` | the owner's Roblox user id, when no group owns the game | `upload-asset` makes that user the owner |
| `DOCS_AUTOMERGE` | unset, or `false` to turn it off | a PR that changes only guides and notes merges itself on green checks (`rules.md` section 3) |
| `UPLOAD_GATE_PREFIX` (default `claude/`), `UPLOAD_GATE_AUTOMERGE` | branch prefix of gate PRs; `false` turns it off | an image gate PR that only adds lines to `.github/upload-allow.txt` merges itself on green checks |
| `AUTO_RESTART` | leave unset | set to `true`, every automatic publish also restarts servers, which disconnects players |

## Scopes for the publish key
Give the key only what the workflows use: `universe-places` Write (publish), `universe:write` (restart), and `universe-datastores.objects` read, create, update and delete (live switches), plus `universe-messaging-service:publish` for the in-game restart countdown. Add both experiences to the key. Accepted IPs `0.0.0.0/0`, because GitHub runners have no fixed address. Add a scope only when a new workflow needs it. Why: a leaked key can do only what it was given.

## The owner holds these themselves
Roblox, Creator Hub, ads and social logins. Threads use the owner's signed-in browser only when the owner says so, and never type a password or a code.

## What stays out of the repo even though it is not a key
Universe, place and group ids may be written here, in memory and in the project instructions. Player names, user ids, sales numbers and ad money numbers stay out of the repo, issues, logs and chat, because the repo may be public. Say "about a third" or "down since last week" where a report needs the shape.

## If a secret leaks
Tell the owner at once in one line. The owner deletes the key in Creator Hub, makes a new one and replaces the GitHub secret. Then find how it leaked and remove the copy.
