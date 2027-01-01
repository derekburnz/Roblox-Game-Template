# Rules learned the hard way

What happened in the first game before each rule was written. Read it when a rule looks like too much trouble: each one cost real days. The rule itself lives where the last column says; this page only keeps the story, so a later tidy pass does not delete a rule nobody remembers the reason for.

A new lesson is added here only after it has happened twice and has a home (a script, a check line, a rule). Keep each row to two sentences.

## Publishing and players

| Rule | What happened | Home |
|---|---|---|
| Every feature ships behind a switch that is off | A change to the first minute went live at once and new players left in that minute. A switch flips back in a minute; a publish takes a fix, a review and a merge. | `CLAUDE.md` rule 16 |
| Dev experience first, then live | Changes were checked in Studio only, and things that differ on real servers (saves, uploads, many players) broke on live. A second experience that every merge publishes to shows them first. | `rules.md` section 5 |
| Never restart servers without the owner's fresh words | A restart disconnects every player mid-play. An old "yes" was read as covering a later restart. | `CLAUDE.md` rule 17 |
| Never wait for older servers to empty | Threads held a push for hours waiting for old servers to drain. A publish reaches new servers only, so waiting gained nothing. | `CLAUDE.md` rule 17 |
| New code does nothing while its switch is off | A feature that was off still ran its loops and connections on every device. Off must mean no work, not hidden work. | `library/vault/recurring/switch-rules-missed.md` |
| A new save field goes in its own key | A field added inside a table that older servers rebuild was wiped while old and new servers ran side by side, so a one-time gift could be taken again. | `library/vault/recurring/save-change-on-mixed-servers.md` |
| Uploads are owned by the game's owner, and checked on dev | Pictures uploaded under a personal account showed blank in the group's game. Placeholder art hid it for days. | `CLAUDE.md` rule 18 |
| Look at every picture before upload | The owner's Roblox account was suspended for a week after a filter misread a plain icon. The filter judges shapes, not intent. | `library/areas/review-qa/image-gate.md` |

## Threads and merging

| Rule | What happened | Home |
|---|---|---|
| One issue, one thread, one feature, one pull request | Long threads that took task after task filled their context, forgot rules and cost more per task. Two threads built the same thing twice. | `CLAUDE.md` rule 15 |
| Claim before work, with a script | Claims written by hand were skipped or doubled. `claim.sh` looks first and writes last, and a workflow flags a double claim. | `games/GAME_SLUG/tools/claim.sh` |
| One new file per entry, never a line in a shared list | Every pull request added a line to the same switch list, go-live list and scene list, so each merge broke every other open pull request. GitHub's merge ignores the union rule. | `choices.md` |
| Run the pre-push check before every push | A red check emails the owner, and each one was a push that a two-minute script would have stopped. | `rules.md` section 4 |
| Push your branch as you go | A usage limit or a dead machine stopped a thread with no warning and took hours of unpushed files with it. | `rules.md` section 2 |
| Leave a reviewed branch alone | A thread pushed one more change after review, and armed auto-merge merged it unread. | `rules.md` section 2 |
| No force push, no reset of an open pull request's branch | A reset branch with auto-merge armed can merge the wrong change. A hook and a git guard refuse it now, because a rule alone was skipped. | `CLAUDE.md` Never |
| "Closes" only when it is checked, else "Part of" | Issues closed at merge while the fix did not show in the running game, so the owner had to report the same thing again. | `rules.md` section 2 |
| Proof lines in every pull request | "Tests pass" hid that nobody had reached the change the way a player does. Way in, Seen and Not proven make the gap visible. | `rules.md` section 2 |
| No thread sits blocked | Threads stopped to ask and waited hours for an owner who was away. Take the option you would recommend, say so, and go on. | `library/_shared/owner.md` |
| A review by a thread that did not write it | Self-review passed its own blind spots. One lasting Review-QA thread reads every pull request. | `library/areas/review-qa/CONTEXT.md` |
| Lasting threads are replaced daily | A review thread that ran for days slowed down and drifted from the rules. It writes `status.md` and a fresh thread takes over. | `library/coordinator/CONTEXT.md` |

## Files and reading

| Rule | What happened | Home |
|---|---|---|
| A reader forgets, a script does not | The same mistakes came back although a page said not to make them. Each repeat became a scripted check first, a check line second, a sentence last. | `library/vault/README.md` |
| A thread reads one area guide, not the library | Every thread read every page, which cost a large part of its budget before work began. A router and a size budget per guide fixed it. | `AGENTS.md` |
| One repo for code and library | The library lived in a second repo: two clones, two sets of checks, and pages naming files the other repo had moved. | `library/areas/sync/library-and-sync.md` |
| Skills listed once, with what each is for | Threads loaded big skills they did not need, or missed the one that had the answer. Name-only skills load when named. | `skills.md` |
| Two game repos in one project clash on skill names | A skill loaded from the other game's repo and gave that game's rules. Check the base directory a skill prints. | `CLAUDE.md` Known traps |
| Nothing private in a public repo, issue or log | Numbers and ids were written into issues and workflow logs that anyone can read. Scripts print words, not numbers. | `library/vault/recurring/private-data-leaks.md` |
| The owner's words are kept word for word | A paraphrase of what the owner wanted drifted with each retelling. The history pages keep the exact words with the date. | `library/vault/history/` |

## Screens

| Rule | What happened | Home |
|---|---|---|
| Every new window gets a gate scene | Screens shipped that overlapped or ran off a phone, because nobody had opened them at a phone's size. The gate opens every scene at every size in seconds. | `library/areas/ui/CONTEXT.md` |
| Nothing opens by itself over play | Pop-ups stacked on a player who had just joined. One ask at a time, and never during the core action. | `library/vault/recurring/menu-opens-by-itself.md` |
| Every piece of a window says what it is | The owner could not tell what half the buttons and numbers in two windows were for. Pictures first never means pictures alone. | skill `ui-review` |
| A new state field is carried to the screen | A field was added on the server and never sent, stored or drawn, so the feature looked done and showed nothing. | `library/vault/recurring/state-not-carried.md` |
