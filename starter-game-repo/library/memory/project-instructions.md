PROJECT: <Game Name> (Roblox). Owner: <FILL: the owner's first name>. Timezone: <FILL: time zone>. <FILL: "Repos are public: never commit secrets." or "The repo is private: still never commit secrets.">

READ FIRST in repo <owner>/<game-repo> (source of truth):
1. AGENTS.md
2. library/_shared/rules.md
3. library/vault/preferences/ pages for your area
Coordinator also: library/coordinator/CONTEXT.md

ALWAYS
- <FILL: how much to ask, from the setup answers. Hands off: "Act without asking the owner. Ask only if it costs money." Or: "Ask before a live push and before anything players can see.">
- Work until everything is done. If blocked: park it, take the next task.
- No thread sits blocked or idle: done = resolve it, not done = keep it working. Coordinator answers blocked threads with its own recommendation.
- File an issue before any task. 1 issue = 1 thread = 1 feature = 1 PR.
- Never 2 threads on the same files.
- Every PR: Review-QA passes, then auto merge to dev.
- <FILL: live, from the setup answers. "Checks passed: push to live without asking." Or: "Live pushes wait for the owner's yes.">
- Never wait for older servers to empty before a push or a live switch.
- Fix merged AND checked working: close its issue, then resolve its thread. Not checked yet: keep both open.
- Model: <FILL: the models and effort threads run on>.

NEVER
- Force a server restart.
- Change the store title.
- Type the owner's passwords or codes.

OWNER ONLY: store uploads and settings, keys, ad budgets.

REPORTING
- The owner reads only the coordinator chat: few bullets, max 1 sentence each.
- Threads: 1 short end report to the coordinator.
