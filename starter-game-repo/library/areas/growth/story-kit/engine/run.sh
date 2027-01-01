#!/usr/bin/env bash
# One command from script to finished video, so the steps cost no model time once a story's shots.py is written:
#   run.sh <slug> --endcard card.png [--music track.ogg] [--out story.mp4] [--skip-voice] [--preview]
# 1. voice      ../src/kokoro_voice.py  (am_adam +4 st, light wobble)   -> videos/<slug>/audio/
# 2. cues       tools/render.py cues    (collects sound cues from shots.py)
# 3. frames     tools/render.py final   (resumes if it was cut off: run it again)
# 4. captions   tools/finish.py --no-music  (word captions, voice + cues mix)
# 5. assemble   ../tools/assemble.sh    (0.5 s lead-in, voice boost, end card, ducked music)
# --preview stops after one middle frame per shot (videos/<slug>/preview/), for checking before the long render.
# Python: $PY (default python3) must have bpy (pip install bpy) or set $BLENDER to a Blender executable.
# Quality: STORY_CYCLES=1 STORY_SAMPLES=6 STORY_PCT=50 is what the first game shipped with.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
SLUG=$1; shift
ENDCARD="" MUSIC="" OUT="" SKIP_VOICE=0 PREVIEW=0
while [ $# -gt 0 ]; do
  case "$1" in
    --endcard) ENDCARD=$2; shift ;;
    --music) MUSIC=$2; shift ;;
    --out) OUT=$2; shift ;;
    --skip-voice) SKIP_VOICE=1 ;;
    --preview) PREVIEW=1 ;;
    *) echo "unknown option: $1" >&2; exit 2 ;;
  esac
  shift
done
PY=${PY:-python3}
render() { if [ -n "${BLENDER:-}" ]; then "$BLENDER" -b --factory-startup -P "$HERE/tools/render.py" -- "$@"; else "$PY" "$HERE/tools/render.py" -- "$@"; fi; }
cd "$HERE"
[ "$SKIP_VOICE" = 1 ] || "$PY" "$HERE/../src/kokoro_voice.py" "$HERE" "$SLUG"
if [ "$PREVIEW" = 1 ]; then render "$SLUG" preview; echo "previews in videos/$SLUG/preview/"; exit 0; fi
render "$SLUG" cues
render "$SLUG" final
rm -rf "videos/$SLUG/out"
"$PY" "$HERE/tools/finish.py" "$SLUG" --no-music
[ -n "$ENDCARD" ] || { echo "no --endcard: stopping at videos/$SLUG/out/final.mp4"; exit 0; }
OUT=${OUT:-videos/$SLUG/$SLUG.mp4}
ARGS=(--main "videos/$SLUG/out/final.mp4" --voice "videos/$SLUG/audio/mix.m4a" --endcard "$ENDCARD" --out "$OUT")
[ -z "$MUSIC" ] || ARGS+=(--music "$MUSIC")
bash "$HERE/../tools/assemble.sh" "${ARGS[@]}"
