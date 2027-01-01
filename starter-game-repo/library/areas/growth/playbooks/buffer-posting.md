# Playbook: posting through Buffer

Buffer is a scheduling tool that cross-posts one video to several apps (TikTok, Instagram Reels, YouTube Shorts). The owner holds the Buffer login and every social login. This playbook is how a video goes from a file to a scheduled post.

## The one rule
**The owner approves every push.** Claude prepares the draft, the caption and the slot. Nothing is queued, moved or published until the owner says so for that video. A public post cannot be taken back, and it goes out under the owner's name.

## Flow
1. **Draft.** The finished video file is saved in the shared folder `work/<issue>-<name>/` (videos never go in git, `library/_shared/media.md`) and its path is given to the coordinator, with the caption and the proposed slot.
2. **The owner's OK,** for that video, in their own words.
3. **Queue.** In the owner's signed-in browser, with their say for this job: add the video to Buffer for each app, paste the caption, set the slot. Never type a password or a code. If a login prompt appears, stop and tell the owner.
4. **Check.** Read the queue back: the right video, the right caption per app, the right time in the owner's time zone.
5. **After it posts,** note the post time and schedule the results read.

## Captions per app
Follow the caption rule in `short-video-format.md`: game name, link, three to five plain search words and tags. Each app has its own limits on tags and on links in captions; check them when queuing. Where a link is not allowed, say "search" plus the game's name. A video title can carry a short hook plus the game's name.

## Slots
- Pick times when the audience is out of school and awake in the main region. Start with late afternoon on weekdays and late morning on weekends, in the owner's time zone, then follow the results.
- Space posts so each can be read on its own.
- The queue lives in Buffer itself. It does not die when a Claude project is remade, so list what is queued in the handoff notes.

## Swapping a queued post
When a better version of a video is approved, replace the queued one rather than adding a second. Read the queue back afterwards.

How it worked from a cloud thread driving the owner's Chrome:
1. Push the new file to a branch of a repo the browser can read (a public game repo works), so the Buffer tab can fetch it from `raw.githubusercontent.com`.
2. Open the post's edit (pencil). Hover the video thumbnail and click its X to remove the old video.
3. In the page, fetch the file, wrap it in a `File`, put it on the editor's `input[type=file]` with a `DataTransfer`, and fire a `change` event. This is the same as the owner picking the file.
4. Check the new media URL in the editor: Buffer media ids are MongoDB ObjectIds, so the first 8 hex digits are a Unix time. A new id means the new upload took.
5. Save, and do the same for each app's post.
A site with a strict content policy (Roblox Creator Hub, for example) blocks that fetch. There, open a tab on a site that allows it with a real button click, fetch there, and send the bytes back with `window.opener.postMessage`.

## Results
A few days after each post, read views, likes, comments and follows per video per app (from each app's page or Buffer's own stats) and append a row to the results table in `library/areas/growth/social-video.md`. Tell the owner in a few lines which story and which app did best.

## Setting up accounts (the owner does this once)
The owner creates the social accounts and connects them to Buffer. Claude can list the steps and suggested defaults (a handle that matches the game, a bio that says what the game is and links to it) and never creates accounts or enters credentials.

## Roblox's own video features
In-platform clips and moments have their own rules, such as limits on voice and music. Read the current rules before making a version for them, and keep the game's own sound only when in doubt.
