---
name: code-review-checklist
description: Review-QA's checklist for any game pull request: severity scale, what to check in Luau, switches, saves, purchases, models and UI, and the verdict format with Restart, QoL and Sync lines. Use when reviewing a PR or re-checking a new head before arming auto-merge.
---

# Code review checklist

The one list Review-QA (and the `luau-reviewer` helper) works through on every pull request. The severity scale and parts of the Roblox checks are adapted in our words from EL4CTEO/roblox-skills `roblox-code-review` (MIT, `LICENSE-el4cteo`); the rest is our own rules from `CLAUDE.md`. the owner added it on 2026-12-05 (issue 1803, item 1).

Deeper lists this one points to, read only when the PR touches that area: `remote-security-checklist` (remotes, saves, text), `monetization-policy` (anything bought), `ui-review` (screens), `asset-pipeline` (models), `roblox-dev-skill/references/security-hardening.md` (exploit patterns, only for a new remote or a purchase). Do not run a second full security pass on top of this one.

## 1. Before reading code
- Note the exact head sha. Every verdict names it.
- `git diff --stat` against the merge base. A file outside the author's folders (CLAUDE.md "Where things live") or a vendored file is a finding by itself.
- One feature per PR. The issue it closes is named, and nobody else has an open PR on it.
- A new head after a PASS: if the only change is main merged in, compare the added and removed lines of both heads against their merge bases. Equal means SAME_CODE; anything else is a fresh review.

## 2. Severity
- **Blocker:** the client decides a reward, currency, inventory or ownership; an unvalidated or unthrottled remote; a purchase granted outside `ProcessReceipt` or not idempotent by `PurchaseId`; a save path that can write defaults over a failed load or lose data; a secret or player data in the repo; unfiltered player text; paid random items without odds shown first or without the PolicyService gate; a first-session or tutorial change without an off switch; a script inside a model file.
- **Should-fix:** memory or connection leaks; per-frame remotes or per-frame instance creation; infinite yields; `InvokeClient`; client code that breaks when an instance has not streamed in yet; a menu that opens by itself; a deprecated API.
- **Nit:** naming, comments, magic numbers, dead code. Mention once; never hold a PR for a nit.

## 3. Luau checks
- **Server authority:** every remote validates types, ranges, ids against the catalog and ownership, checks distance and state on the server, and is rate limited. No yield between a check and a spend.
- **Saves:** session locking, `UpdateAsync` for read, modify and write, retries with backoff, `BindToClose` flush, player tables cleared on leave. Ask what a server still running older code does with the new save shape.
- **Lifecycle:** players and characters already present at start are handled; per-character state rebuilt on respawn; no top-level yields or require loops; one owner per piece of state.
- **Cleanup:** every `Connect` has a matching disconnect or dies with its instance; spawned parts, guis and attachments are destroyed; loops have an exit.
- **Phones:** no new per-frame searches or table churn on the client; effects and tweens run on the client; effects stay inside the counts in `docs/vfx/GAME_SLUG/effects-list.md`.
- **Style:** `--!strict`, `GetService`, `task.*` not `wait` or `spawn`, no `_G`. Gate passes (sourcemap, luau-lsp, Selene, StyLua) and CI is green on the head.
- **Tests:** pure logic has a spec. A spec that only restates a constant is fine for a switch default, not as the only test of new logic.

## 4. Our project rules
- **Switch:** a new feature adds its own file in `src/shared/LiveFlagSwitches/` (off by default) with its go-live file and code-map line, and its off path leaves the old behaviour exactly as it was. A switch that must stay off on dev has a line in `tools/opencloud/dev-switch-hold.txt`.
- **One switch PR armed at a time.** The next one merges main right before it is armed.
- **Hot shared files** (`Remotes.luau`, toast and HUD modules): only the feature's own lines, unless the PR is a small one of its own.
- **Young audience:** odds always shown, no fake timers or pressure copy, players tap steps themselves, no menu opens by itself.
- **Models:** no `Script`, `LocalScript` or `Source` in an added `.model.json`; uploads owned by the game's owner (the group, when a group owns it); pivots and seats checked with the asset tools.
- **Public repo:** no player names, user ids, sales numbers or keys anywhere in the diff.

## 5. Verdict
Post one comment on the PR, ending with the Claude Code footer:

```
Review-QA: PASS | CHANGES NEEDED | SAME_CODE at head <sha7> (issue N, switch <key>).

Checked: <short list of what was read and why it is safe>
Findings: <severity, file:line, what goes wrong for a player, the fix> (none for a pass)

Restart: <none needed | needed, and why>
QoL: <what the player notices>
Sync test (dev, <switch> on): <steps Sync-Agent runs in Studio and what to expect, including no console errors>
```

On PASS or SAME_CODE, arm auto-merge with a merge commit (`gh api -X PUT repos/<owner>/<game-repo>/pulls/N/ccr/auto_merge -f merge_method=MERGE`). If GitHub answers that the PR is already clean, merge it at the reviewed sha instead. Skip PRs labelled `on-hold`. Then send Sync-Agent the Sync test line and tell the author.
