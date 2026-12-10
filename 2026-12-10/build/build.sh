#!/usr/bin/env bash
# build.sh ENGINE GAME_DIR OUT_DIR: rebuilds rustyzoo-promo-88s-landscape.mp4 and its poster in OUT_DIR.
# ENGINE: the rustyzoo binary. GAME_DIR: the folder of a Zoo Tycoon Complete Collection install (the one with zoo.ini).
set -euo pipefail
ENGINE=$(realpath "${1:?engine binary}") GAME=$(realpath "${2:?game folder}") OUT=${3:?output folder}
HERE=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$OUT"; OUT=$(realpath "$OUT"); WORK="$OUT/work"; mkdir -p "$WORK"
cp "$HERE/video.html" "$HERE/render.mjs" "$HERE/music.py" "$HERE/package.json" "$WORK/"
[ -d "$WORK/clips/heli" ] || "$HERE/capture.sh" "$ENGINE" "$GAME" "$WORK"
python3 "$HERE/prepare.py" "$ENGINE" "$GAME" "$WORK"
cd "$WORK"
python3 music.py
[ -d node_modules/playwright-core ] || npm install --silent
if ffmpeg -hide_banner -encoders 2>/dev/null | grep -q libx264; then export VCODEC_ARGS="${VCODEC_ARGS:--c:v libx264 -preset slow -crf 18 -g 60}"; fi
node render.mjs
ffmpeg -loglevel error -y -i video.mp4 -i audio.wav -map 0:v -map 1:a -c:v copy \
  -af "loudnorm=I=-14:TP=-1.5:LRA=11" -ar 48000 -c:a aac -b:a 192k -movflags +faststart -shortest \
  "$OUT/rustyzoo-promo-88s-landscape.mp4"
ffmpeg -loglevel error -y -ss 10.9 -i video.mp4 -frames:v 1 -q:v 2 "$OUT/rustyzoo-promo-88s-landscape.jpg"
echo "done: $OUT/rustyzoo-promo-88s-landscape.mp4"
