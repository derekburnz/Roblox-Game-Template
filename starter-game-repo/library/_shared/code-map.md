# Code map: feature to real files

Which files make up each feature, so an issue can name exact paths and a thread opens only those. Paths are under `games/GAME_SLUG/`.

**One file per feature in `code-map/`**, named after the feature, holding its line in the shape below. Never add a line to this page: two pull requests that each add one would conflict.

```
- <What the player sees> (issue <N>, switch `<key>`): `src/shared/<Name>Rules.luau` (the rules, spec `tests/specs/<Name>Rules.spec.luau`), `src/server/Services/<Name>Service.luau` (checks and pays), `src/client/Controllers/<Name>Controller.luau`, `src/client/UI/<Name>.luau`, gate scene `tools/cloudcheck/uigate-scenes/<Name>.luau`.
```

- **The line names what proves the switch works**, a file that is there: its spec, its gate scene or a cloud check. When no script can show it, write `By eye: <where and how it was looked at>`. `tools/vault-checks.sh` fails a new switch whose line names no proof.
- A thread that finds an issue's files were wrong fixes the feature's file here in the same pull request.
- Find a feature: `grep -rl <word> library/_shared/code-map/`.

## What the starter ships

- Saves: `src/server/Services/DataService.luau` (ProfileStore, vendored in `src/server/Vendor/`), shape and migrations in `src/shared/SaveSchema.luau` (spec `tests/specs/SaveSchema.spec.luau`).
- Remotes: the one typed list `src/shared/Remotes.luau`, served by `src/server/Services/NetService.luau`; argument checks in `src/shared/Guard.luau`, rate limits in `src/server/Util/RateLimiter.luau`.
- Live switches: `src/shared/LiveFlags.luau`, one file per switch in `src/shared/LiveFlagSwitches/`, read on the server by `src/server/Services/LiveFlagService.luau`.
- Restart notice: `src/shared/RestartNotice.luau`, `src/server/Services/RestartNoticeService.luau`.
- Analytics events: `src/shared/TelemetryRules.luau`, `src/server/Services/Telemetry.luau`.
- UI: `src/client/UI/init.luau` (HUD, windows, toasts), started by `src/client/Controllers/UIController.luau`.
