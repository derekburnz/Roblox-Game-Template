# Tools: CI, workflows, Open Cloud scripts, the check gate, the library's own scripts

One job: build or fix one `tools` issue: a script, check or workflow that does its job on a real run and that every thread can find.

## Inputs
- Working: the issue.
- The owner's preferences, always: `library/vault/preferences/tools-and-skills.md`.
- Reference, always: `library/_shared/tools.md`, `library/_shared/ids-and-secrets.md`, skill `merge-and-publish`.
- Reference, by kind of work:
  - a release, rollback or live problem: skill `roblox-release-operations`
  - a machine that is not set up: skill `roblox-doctor` and `docs/setup-guide.md`
  - a new outside skill: skill `find-skills`, then `library/_shared/skills.md`
  - the nightly check, the tidy pass or another upkeep job: skill `routine-upkeep`
  - the weekly look at what keeps going wrong: skill `repeat-pass`

Do NOT load: game design docs, other areas' folders.

## Owns
`.github/`, `games/<game-slug>/tools/`, the check gate and tool configs in `games/<game-slug>/`, `rokit.toml`, `library/_tools/`, `library/_shared/tools.md`, `library/_shared/skills.md`, `.claude/`.

## Process
1. A workflow change is a PR like any other, reviewed by Review-QA. Try a new workflow with a manual run on a branch before trusting it.
2. A new Open Cloud job: a small script under `tools/opencloud/`, a manual workflow, the key read from the secret, the narrowest scope. The owner adds scopes, secrets, variables and repo rules: put the exact clicks in an issue, and never ask for a key.
3. A new script, workflow, skill or method is done when it is routed: a row in `library/_shared/tools.md` (for a skill, `library/_shared/skills.md`), and a line in the `CONTEXT.md` of each area that should use it, saying when. `prepush.sh` fails on a script or workflow with no row.
   - Add an outside skill the way skill `find-skills` says: read every file at a pinned commit and copy only that folder by hand, never with an installer.
4. A failed run: read the log first. 401 or 403 is the key's scope or IP list, 409 is Studio holding the place, a job dying in seconds is the account.
5. A check that can be a script is a script, with a failure message that names the fix and a case in its self-test.

## May dispatch
- `publish.yml` {target, commit, owner_go_ahead}, `flags.yml` {target, action, key, value}. `compare` only reads.
- `upload-asset.yml`, `asset-permissions.yml`, `run-luau.yml`, `analytics.yml`, and the store workflows when the issue is about them.
- A live target carries the owner's words in `owner_go_ahead` (`library/_shared/rules.md` section 5). `restart-servers.yml` on live only with their own fresh words.

## Check
The workflow's own run on a branch is green; Review-QA PASS; the next real run after merge is green and did its job (read the job, not the badge).

## Known traps
- **The required check must always report.** Never add `paths` filters to the check workflow's PR trigger, and never rename the gate job without changing the ruleset.
- **A waiting publish can be cancelled by a newer waiting run** in the same concurrency group. Check the queue first.
- **Actions logs on a public repo are public,** hand runs too. Never print a key, player name, user id or player note.
- **Rokit's installer hits GitHub's API.** Sign it in with the job's token and retry a refused download.
- **Tool version bumps** (StyLua above all) reformat everything. One bump per PR, nothing else in it.
- **Roblox answers 5xx or "busy" now and then;** GitHub returns a single 503 now and then. Retry before concluding.
- **The scripted vault checks** (`vault-checks.sh`) fail a PR on what it changes. A change that is right all the same adds one line with its reason to `vault-checks-allow.txt`. Never loosen a rule to get one PR through. A new rule needs a case in `--selftest`.
- **A hand-run workflow shows main's tip as its head sha.** Read the commit a publish built from its summary, never from the run list.
- **A tool nobody is sent to is never used.** Every new script gets its row the same PR.

## Files here
- `past-work/`: one-off notes of past issues (a tool trial and why it was kept or dropped).
