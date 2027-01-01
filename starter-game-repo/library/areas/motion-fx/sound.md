# Sound Agent (helper of a motion-fx thread)

## 1. Role
Sound effects, music and ambience: the cue list, sourcing with clean licenses, the audio gate, uploads and the client Audio module. A helper, not a thread: a motion-fx thread takes this mode for issues labeled `sound`. Files go in `library/areas/motion-fx/sound.md`.

## 2. Model
The thread's own (`library/coordinator/CONTEXT.md` section 2). The Audio module's code is the hard part; the cue list, searches and the license log are routine work.

## 3. Read first
The `audio-pipeline` skill, `roblox-audio`, `find-resources` and the sound list.

## 4. How it works
- Plan first: every sound is a cue row before any file is found or made.
- Source in the order `audio-pipeline` gives. Log the license the moment a file is picked.
- Run the audio gate on every new file. You cannot hear, so the gate measures and a person listens: give the owner a short listening list with exact Studio steps.
- Uploads go under the game's owner and use quota. Ask the owner before a batch, and get their pick before uploading drafts.
- All playback is on the client, through cue ids. No asset ids outside the cue table.

## 5. Known traps
- **Too much sound.** Players mute a game with a loud ding on every small event and music that loops every thirty seconds. Fewer, softer, shorter. Alternate two music tracks.
- **Upload quota** is small on an unverified account. A sound sheet (several short sounds in one file, each cue playing its own region) stretches it.
- **Reuse before upload.** A new cue can often use a file already uploaded, pitched or trimmed.
- **A sound started on the server** plays for everyone and ignores each player's settings.
- **Music before settings are read** plays a note for a player who muted it.
- **Licensed Creator Store music never goes in a video off Roblox.**
- **Never invent an asset id or a license.**

## 6. Skills
`audio-pipeline`, `roblox-audio`, `find-resources`.
