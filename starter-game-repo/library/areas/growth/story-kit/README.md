# story-kit: the animated story video

The story format: a short narrated story about one player, in the style of a current trend, with every scene built from the game's own art, word-by-word captions and an end card. The rules for the format are in `../playbooks/short-video-format.md`. This folder holds the voice and assemble tools, and `engine/`, the scene kit that draws the story.

| File | What it does |
|---|---|
| `src/kokoro_voice.py` | Voices a script with Kokoro (a free text-to-speech model that runs locally) and writes word timings for captions |
| `src/revoice.py` | Changes the voice of a finished story without re-rendering, keeping every timing |
| `tools/assemble.sh` | Joins the rendered story, an optional gameplay tail and the end card, and ducks music under the voice |

## The engine (draws the scenes)
`engine/` is the Blender scene kit the first game used for every story. It is plain Python on top of `bpy`:

| Path | What it does |
|---|---|
| `engine/rbx/core.py` | Scene, materials, primitives, lights, the camera rig (push, orbit, crash zoom, handheld) and sound cues |
| `engine/rbx/chars.py` | Blocky R6-style characters: hair, extras, poses, walks. `cozy_me()` is the narrator the first game settled on: cat-ear beanie, jumper, scarf |
| `engine/rbx/acting.py` | Layered faces (eyes and mouth atlases), blinks, talking, expressions by name (`bored`, `joy`, `gasp`, `determined`...) |
| `engine/rbx/zone.py` | Bright day worlds: `day()` sky, sun and colour, `townsfolk()`, `clear_stage()`, and `stand_in_town()` for before the game has maps |
| `engine/rbx/story.py`, `world.py`, `world2.py`, `sets.py`, `locs.py`, `fx.py` | Story helpers, crowds, clouds, rooms and effects from the original kit |
| `engine/tools/render.py` | Renders `videos/<slug>/shots.py`: `preview`, `cues`, `final` (resumes if cut off) |
| `engine/tools/finish.py`, `mix.py` | Word captions, the voice and sound-cue mix, the mp4 |
| `engine/tools/make_faces_layered.py` | Draws the face atlases. The `cozy` style is the simple face set (small dark eyes, a lid line for bored, ^ ^ with a red open smile for joy) |
| `engine/run.sh` | The whole run in one command: voice, cues, frames, captions, assemble |
| `engine/videos/example/` | A three-shot test story. Copy it to start a new one |

Run the example to check a machine: `KOKORO_DIR=... PY=<python with bpy> engine/run.sh example --endcard card.png`. Add `--preview` to get one frame per shot first.

### Bring in the game's own world
The biggest step up in the first game's videos was filming inside the game's real maps instead of plain ground. Write a small bridge (a Python file in `engine/rbx/`) that imports the game repo's Blender generators (`assets/<game>/blender/`), builds one set, and places it so the spot you want is at (0, 0). Then call `zone.day()`, `zone.townsfolk()` and `zone.clear_stage(objects)`. Until the game has maps, `zone.stand_in_town()` gives a pastel town.

### The look that worked (owner's notes from the first game)
- **Narrator:** one cute, cosy character in every video, with simple faces that change with the line (bored on a flat line, ^ ^ and a big red smile on a win, a gasp on a surprise). No blush.
- **World:** a deep blue sky, clouds, a busy town or the game's own map, a few townsfolk standing about. No grey sky, no empty flat ground.
- **Voice:** `am_adam` +4 semitones with a light wobble, a little louder than the music, and half a second before the first word so the opening line is heard.

## The folder layout the tools expect
```
<workspace>/videos/<slug>/
  script.txt              the narration, one sentence or more per line
  audio/voice.wav         written by kokoro_voice.py
  audio/words.json        word timings, for word-by-word captions
  audio/sentences.json    sentence timings in seconds and frames, for timing shots to the voice
  audio/mix.m4a           voice plus sound cues, made by your render step
  out/final.mp4           the rendered, captioned story, made by your render step
```

## A run, start to end
1. Write `script.txt` by the script rules in the playbook. Open with the current trend's line.
2. `python3 src/kokoro_voice.py <workspace> <slug>` to voice it. Options: `--voice`, `--pitch`, `--wobble`, `--speed`, `--wpm`.
3. Write `videos/<slug>/shots.py` (copy `engine/videos/example/`), preview it, then render, mix and caption: `engine/run.sh <slug> --skip-voice` does all of it.
4. `tools/assemble.sh --main .../out/final.mp4 --voice .../audio/mix.m4a --endcard endcard.png --out story.mp4 --music track.ogg` (run.sh calls it when given `--endcard`). It adds a 0.5 s lead-in and lifts the voice; `--lead 0 --voice-boost 0` turns both off.
5. Check the whole video on a phone, then give it to the owner. Nothing is posted without their say.

To change the voice later: `python3 src/revoice.py <workspace> <slug>` (the narrator voice by default, or `--voice <name> --pitch <semitones> --wobble <depth>`), re-mix, then assemble again. `--replace "old words=new words"` swaps a phrase, for example when the trend's opening line changes.

## The end card
One picture, 1080x1920: the game icon plus a join line. Nothing else. No gameplay clip after the story by default, so the viewer goes to the game page to see more. a model thread makes it once and it is reused on every video.

## Needs
- `ffmpeg` and `ffprobe` on PATH.
- Python with `numpy`, `soundfile` and `kokoro-onnx`, and the Kokoro model files in `KOKORO_DIR`.
- For the engine: Blender 5.x (tested on 5.3), either as `pip install bpy` in that Python or a `BLENDER` executable, and `Pillow` to redraw faces.
- Installing anything on the owner's PC needs the owner's say. Free tools are fine; a paid voice needs their OK and a plan that allows commercial use.

## Tips
- Pick one voice and keep it for every line and every video.
- A long background render can be killed by a time limit. Render in chunks that can resume.
- After changing a shot, preview every shot you touched before the final render.
- Keep finals only in the library, under 95 MB each.

## Status
Tested end to end on the example story (voice, preview, cues, frames, captions, assemble) after the move into this repo. `kokoro_voice.py` and `assemble.sh` gained the voice and lead-in defaults above. `revoice.py` now has the same voice defaults and effect (`--voice`, `--pitch`, `--wobble`), so a re-voiced story sounds like a new one; its filter chain was checked to keep the timing.
