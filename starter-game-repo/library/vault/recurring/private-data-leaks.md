---
name: private-data-leaks
description: A secret, a person's name or id, or a private number lands in the repo, an issue, a pull request or a run log
areas: [all]
match: ["secret", "token", "api key", "user id", "username", "leak", "private number"]
---
# Private data in a public place

**Keeps happening:** A real name or id is pasted into an issue as an example. A log line prints a key or a person's text. A money number goes in a pull request body to explain a choice. Each looked harmless where it was written, and a public repo keeps it for good.

**Seen:** carried over with the kit.

**Check:**
- The diff, the pull request body, issue comments and anything a script prints hold no secret, no person's name or id and no private number.
- An example uses a made up name and a made up number.
- A key that was ever shown is burned: the owner makes a new one (`library/_shared/ids-and-secrets.md`).

**Scripted:** in part. `vault-checks.sh` fails an added line shaped like a key, a token, a private key, a login cookie, a Roblox user id or profile link, or an email address, and never prints the value. Names and numbers stay the reviewer's.
