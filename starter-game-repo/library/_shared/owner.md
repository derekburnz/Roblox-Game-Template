# The owner: how they work

The person who owns the game. The coordinator fills each `<FILL: ...>` mark at setup and keeps this page current. Dated calls the owner makes later go in the vault (`library/vault/preferences/`), each on the page for its subject; this page is the lasting part.

## Asked once at setup
- Name and GitHub login: <FILL: the owner's name>, `<FILL: their GitHub login>`.
- Time zone: <FILL: time zone>. Threads give times in it.
- PC for Studio: <FILL: the PC's name>, game folder <FILL: the folder the game clone sits in>. Used for Remote Control.
- Who owns the game on Roblox: <FILL: group name and id, or the owner's user>. Every upload has the same owner.
- Models: <FILL: the owner's pick of models and effort; write the same line in `library/coordinator/CONTEXT.md` section 2>.
- **Live:** <FILL: the owner's standing words with their date, for example "push checked work to live without asking, never force a restart", or "none: ask each time">. These words go in `owner_go_ahead` on a live publish or switch run. With "none", a live push waits for the owner's words each time, and the coordinator asks in one line.
- **Social posts:** <FILL: ask each time, or Claude decides and schedules>. The default is ask each time.

## The defaults
The working preferences this project starts with: the calls the first game's owner ended up with after two months. They are defaults, not laws. At setup the coordinator shows this list and asks one question: "Keep these, or change any?" A changed line is changed here, in the project instructions and in `library/vault/preferences/talking-and-process.md`.

**Talking to the owner**
1. Answer first, in plain short words. Why: they read on a phone between other things.
2. Only the coordinator talks to them, in the project chat, in bullets only, each one sentence or less. Threads send the coordinator the same.
3. No emojis, no dashes, no Oxford commas. One house style.
4. No decision cards in the project chat: plain text with options and a pick. Why: a card press can open a stray thread.
5. Never call something "high priority" unless they said so.
6. Never say a thing works until its result is in.
7. A post that says "here is" a picture carries the file.
8. After a dev publish, one line on what is new and that they should rejoin dev on a new server.

**How work moves**
9. Hands off: ask the owner only when something costs money. Threads test, look and pick themselves, and report each pick as done.
10. Every ask becomes an issue first. One issue, one thread, one feature, one PR.
11. No thread sits idle or blocked. Done: resolved. Not done: it keeps working. Blocked: the coordinator answers with its own pick.
12. Auto-merge every PR once Review-QA passes it.
13. A merge publishes to dev by itself. Checked work goes to live on the owner's standing words above.
14. Never restart servers without the owner's own fresh words for that restart. Why: it disconnects every player.
15. Every new feature ships behind a switch that is off by default. It goes on in dev at once and on live with its push.
16. An issue closes once its fix is merged and checked working, never at the merge alone.
17. Goodnight: work goes on all night, nobody waits for the owner, and the morning starts with one short report.

**Where things run**
18. Studio runs on the owner's PC through Remote Control, one thread at a time. Threads run the playtests; the owner plays when they like and says what they see.
19. Store uploads and settings, prices, keys and ad budgets stay with the owner. Threads prepare the file or text.
20. Claude never types passwords or codes, and uses the owner's signed-in browser only for a job they named.
21. Free tools are fine. Paid tools need the owner's yes.

**Game rules**
22. No other game's or brand's names, characters, art or audio.
23. Young audience: no dark patterns, odds always shown, nothing truly limited, no pressure to buy. Little kids play: every UI, reward and action works from pictures alone.
24. Tutorial steps are tapped by the player, and no menu ever opens by itself.
25. Icon, thumbnails and title promise only what the first minutes show.

## What they do themselves
This is what threads do not do for them, not a list to send them (`rules.md` section 1).
- Uploads of store media and videos, store settings, prices in Creator Hub, keys and GitHub secrets, ad budgets.
- The go-ahead, in their own fresh words, for any server restart.
- Pressing Allow on the PC for screen control, and installing software there.

## What they like
Start empty. The first time the owner says how something should look or work, write the call with its date on the matching page in `library/vault/preferences/`, and the lasting part here in a line.
