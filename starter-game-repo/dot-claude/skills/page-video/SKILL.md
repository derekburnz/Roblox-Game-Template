---
name: page-video
description: "Use when cutting or re-cutting the store page video or another gameplay video for the owner: review rounds with numbered drafts, what the store page accepts, music lined up to the picture, gentle sound effects, checks before sending. Not for recording takes in Studio (video-tools/recording-tips.md) or narrated story videos (the growth story-kit)."
---

# Page video

Tools and the command list: `library/areas/motion-fx/video-tools/page-video/README.md`. Cutting runs in a cloud thread with ffmpeg; only recording needs the PC.

**What the store page takes.** Learned the hard way in the first game: Roblox refused a trailer cut twice. The store page takes only a plain gameplay preview: HUD on, the avatar in view, normal speed, no title or added text, no Robux price or sale badge, a real 1920x1080 source at about 15 Mbps, 30 to 45 s. Speed-ups, a hidden HUD and a title drop are for social videos only.

## How a review round runs
1. The owner watches a draft and sends notes, often several messages. Wait for the whole list when they say more is coming.
2. Write every note as a numbered line in `work/<issue>-<name>/reshoot-list-N.md` in the shared folder, in their words, and sort each into: edit fix (this thread), reshoot (a take thread on the PC, through the coordinator), game fix (an issue, through the coordinator). Tick each line when done. A round that skips lines is the most common complaint.
3. Fix only what the notes say. Never restage, reorder or re-time a scene they did not mention. A note that needs a new take is a reshoot, not an edit trick.
4. Send two files: clean, and numbered (a scene number top left), so the next notes can say "scene 3".
5. Reply in the owner's shape: what changed, by scene. Say what could not be checked by ear.

## The picture
- Fast, straight into the action. Trim dead time before and after each action. No jump cuts inside a scene, no zoom crops.
- The game's own camera and angles. The hook of the game (the thing a player does most) is shown whole, start to finish.
- No mouse pointer, usernames, chat, Studio UI or stray pop-up text. Check every frame of a take for a stray label and cut those frames out.
- Real players' names never appear: record with a test display name.

## The cut
- A shot table per round (`shots.txt`, copy `shots.example.txt`): take, start, length. `cut.sh` joins them at 30 fps. Keep one table per round and a short note beside the draft saying what changed and why.
- "Speed up everything except A and B" means the others change and A and B stay byte for byte the same.
- Look at a contact sheet of the finished file before sending, every time.

## Music lined up to the picture
When a hit in the picture must land on the music: do not nudge the picture to fit a beat; fit the music to the picture.
1. Measure the frames of the hits on the built picture.
2. Put a whole number of bars between two hits and take the tempo from that: `bar = (second hit - first hit) / 30 / bars`, with the count that lands at a natural tempo.
3. Things off the grid get a sound placed by frame, not by beat.
- Sources: only music the project may use off Roblox. Creator Store music may not leave Roblox. Silent is fine for the store page.

## Sound effects
- Use the sound the game plays for that moment (`docs/audio/`), on the frame the action shows. Tonal ones must fit the music's key.
- Gentle: the effects sit well under the music. Short pops about 8 to 12 dB under the music around them.

## Before sending
- Store page upload: 1920x1080, under 60 s, under 100 MB, about 15 Mbps, AAC audio at 48 kHz (`ffprobe`), and every take behind it is a real 1920x1080 source.
- Loudness about -16 LUFS, true peak under -1 dBFS (`ffmpeg -af loudnorm=print_format=summary`).
- A contact sheet of the numbered file, and the frames around each hit.
- A cloud thread cannot listen. Say so in the reply and ask whether an effect is too loud or too quiet.
- Files go in the shared folder under `work/<issue>-<name>/current/`, never loose at the top level and never in git. The owner uploads the video.
