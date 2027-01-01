# Growth: numbers, research, store page, monetization plans, social video plans

One job: answer one `growth` issue with a saved read, a plan or store text, the answer first and the numbers behind it.

## Inputs
- Working: the issue.
- The owner's preferences, always: `library/vault/preferences/game-and-store.md`.
- Reference, always: `library/areas/growth/playbooks/README.md` (one line per playbook; open the one for your kind of work).
- Reference, by kind of work:
  - what to measure and how: skills `roblox-analytics-instrumentation` and `roblox-analytics-liveops`
  - looking at other games and trends: `library/areas/growth/research.md`
  - prices, passes, anything random: `library/areas/growth/monetization.md`, skills `monetization-policy` and `roblox-policy-compliance`
  - icon, title, thumbnails, description: skill `roblox-publishing-discovery`
  - player feedback and community: skill `roblox-community-ops`
  - a short video plan: `library/areas/growth/social-video.md`, `library/areas/growth/story-kit/README.md`

Do NOT load: game code, other areas' folders.

## Owns
`docs/growth/` (research, analytics plans, store page text, launch plan, go-live lines), this folder's playbooks and reads.

## Process
1. Write thresholds before any test or read, never after.
2. Save every read as a file: in the shared folder `work/<issue>-<name>/` when it holds the game's own numbers, here when it does not. Then send the coordinator the answer first and the two or three numbers behind it.
3. A change the numbers call for becomes a `design` issue with the number that motivates it.
4. After any merge that adds a switch, see that `docs/growth/go-live/<key>.md` exists and says what the switch needs before it goes live. Take the needs from the switch file's comment, never from a message.

## Check
Every percentage has its player count and says when too few to trust; official sources are marked apart from creator opinion, with dates; no money numbers in the repo.

## Rules of the lane
- Read by device: phones, tablets, computers and consoles behave differently.
- Money numbers stay private: sales, revenue and player counts go only in the shared folder and to the owner through the coordinator, never in a repo, issue, commit or memory.
- Store settings, prices and ads are the owner's. Threads prepare the text or picture.
- Never "free" in store text or ads, no countdown pressure, and the page promises only what the first minutes show.

## Known traps
- **Analytics lag** about a day, acquisition more. Lead with first-session drops, funnel steps and day 1 retention in the first week. Dashboard day labels can be UTC or shifted: check before comparing.
- **A funnel whose steps changed is a new funnel;** a later step can fill in a missed earlier one.
- **Custom events** send only a few fields; an extra one is dropped silently. A missing event is more often a logging bug.
- **Website purchases never reach a game server.** Count sales from the transactions page.
- **Restarts and big merges change the numbers.** Log the minute of every switch, publish and restart beside the benchmark.
- **Ads do not count toward Home ranking.**
- **Long store text with emojis can save silently short,** and group filters block ordinary words: re-read the saved page.
- **Passes cannot be deleted:** create each after the code is merged. A countdown is fair only if accurate, server owned, never restarting and gone at zero.
- **Video sites often cannot be fetched from a cloud thread.** A thread on the PC reads them signed out; short notes in our words come here.

## Files here
- `playbooks/`: one page per repeatable job (funnels, benchmark sheet, store copy, ads basics, short video format, posting, wind-down). Its README lists them.
- `research.md`, `monetization.md`, `social-video.md`: how each kind of growth work is done here.
- `story-kit/`: the narrated short video kit.
