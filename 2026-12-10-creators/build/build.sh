#!/usr/bin/env bash
# Builds the 75 s video for creators from a RustyZoo binary and the player's own game data.
# See README.md next to this file.
#
#   RUSTYZOO   the rustyzoo binary (required)
#   ZT_DATA    the Zoo Tycoon folder of the full game with both expansions, the one with zoo.ini (required)
#   ZT_TRIAL   the folder of the free Zoo Tycoon trial, the one with zoodemo.ini or zoo.ini (required)
#   WORK       a scratch folder (default: a new temporary folder); about 1 GB at its peak
#   OUT        the output path without extension (default: $WORK/rustyzoo-for-creators-75s-landscape)
#   CHROME     a Chromium or headless shell binary (default: the one Playwright installed)
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
: "${RUSTYZOO:?set RUSTYZOO to the rustyzoo binary}"
: "${ZT_DATA:?set ZT_DATA to the Zoo Tycoon folder}"
: "${ZT_TRIAL:?set ZT_TRIAL to the Zoo Tycoon trial folder}"
WORK=${WORK:-$(mktemp -d)}
OUT=${OUT:-$WORK/rustyzoo-for-creators-75s-landscape}
ENGINE_REF=a525fe7a      # RustyZoo commit of the walk-through script ci/playable.txt
SHOTS_REF=b68b85fb6a825162aa66cdccad59f83ac0d55582   # screenshots commit of the comparison pair
mkdir -p "$WORK"/{raw/sfx,fonts,img,clips,png}
cd "$WORK"
echo "work folder: $WORK"

# 1. Sounds and music, read from the player's game data (never stored in the repository).
ztd() { find "$1" -maxdepth 2 -iname "$2" | head -1; }
get() { unzip -C -p "$(ztd "$ZT_DATA" "$1")" "$2" > "$3"; }
get sounds.ztd sounds/mainmenu.wav raw/base-mainmenu.wav          # Zoo Tycoon menu theme
get sounds3.ztd sounds/mainmenu.wav raw/dd-mainmenu.wav           # Dinosaur Digs menu theme
for f in uiclick place; do get sounds.ztd "sounds/$f.wav" "raw/sfx/$f.wav"; done
for f in elephant/ele4 elephant/ele8 lion/lion1; do get animals2.ztd "animals/$f.wav" "raw/sfx/${f#*/}.wav"; done

# 2. Fonts (Jost, Crimson Pro: the website's), the comparison pair and the walk-through script.
UA="Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0 Safari/537.36"
curl -fsS -A "$UA" "https://fonts.googleapis.com/css2?family=Jost:wght@100..900&family=Crimson+Pro:ital,wght@0,200..900;1,200..900" > fonts/fonts.css
python3 - <<'PY'
import re, urllib.request
css = open('fonts/fonts.css').read()
want = {('Jost', 'normal'): 'jost', ('Crimson Pro', 'normal'): 'crimson', ('Crimson Pro', 'italic'): 'crimson-italic'}
for block in re.findall(r'/\* latin \*/\s*@font-face\s*{([^}]*)}', css):
    fam = re.search(r"font-family: '([^']+)'", block)[1]; sty = re.search(r'font-style: (\w+)', block)[1]
    if (fam, sty) in want:
        urllib.request.urlretrieve(re.search(r'url\(([^)]+)\)', block)[1], f'fonts/{want.pop((fam, sty))}.woff2')
assert not want, want
PY
RAW=https://raw.githubusercontent.com/RustyZoo
curl -fsS -o img/cmp-original.png "$RAW/screenshots/$SHOTS_REF/original/2026-10-16-pr366-animal-panel.png"
curl -fsS -o img/cmp-rusty.png "$RAW/screenshots/$SHOTS_REF/m6/2026-10-16-pr366-animal-panel.png"
curl -fsS "$RAW/RustyZoo/$ENGINE_REF/ci/playable.txt" | grep -v '^#' > playable.txt
cp "$HERE/assets/launcher.png" img/
cp "$HERE/video.html" "$HERE/cues.json" "$HERE/music.py" .

# 3. Gameplay, drawn headless by the engine: frames FIRST..FIRST+COUNT-1 of each run, kept as JPEG.
#    capture NAME DATA PROFILE SCRIPT FIRST COUNT CLOCK SEED [MAP and flags...]
capture() {
  local name=$1 data=$2 profile=$3 script=$4 first=$5 count=$6 clock=$7 seed=$8; shift 8
  local png=png/$name user; user=$(mktemp -d -p "$WORK")
  rm -rf "$png"; mkdir -p "$png" "clips/$name"
  RUSTYZOO_USER_DIR=$user ZT_DATA_DIR=$data "$RUSTYZOO" run "$@" --headless --profile "$profile" \
    --passes $((first + count)) --clock "$clock" --seed "$seed" --png-every 1 --script "$script" --out "$png" > "$png.log" 2>&1
  for f in "$png"/frame-*.png; do n=${f##*/frame-}; n=$((10#${n%.png})); if [ "$n" -lt "$first" ]; then rm -f "$f"; fi; done
  ffmpeg -loglevel error -y -pattern_type glob -i "$png/*.png" -q:v 2 -start_number 0 "clips/$name/%04d.jpg"
  rm -rf "$png" "$user"
  echo "$name: $(ls "clips/$name" | wc -l) frames"
}
S=$HERE/scripts
capture wide-scn01a  "$ZT_DATA"  enhanced "$S/wide.txt"    4 100 67 3 maps/scn01a.zoo
capture f43-scn01a   "$ZT_DATA"  faithful "$S/none.txt"    4 100 67 3 maps/scn01a.zoo
capture wide-scn19   "$ZT_DATA"  enhanced "$S/wide-ok.txt" 56 80 67 3 maps/scn19.zoo
capture wide-scn25   "$ZT_DATA"  enhanced "$S/wide-ok.txt" 56 80 67 3 maps/scn25.zoo
capture wide-medkids "$ZT_DATA"  enhanced "$S/wide.txt"    4  70 67 3 maps/med_kids.zoo
capture build        "$ZT_TRIAL" faithful playable.txt     0 250 200 9 maps/default.zoo --cash 75000
capture menu         "$ZT_DATA"  faithful "$S/skip.txt"    0 160 20 3
python3 - <<'PY'
import os, json
print('const CLIPS=' + json.dumps({d: len(os.listdir('clips/' + d)) for d in sorted(os.listdir('clips'))}) + ';', file=open('clips.js', 'w'))
PY

# 4. Music edit on the beat, then the frames, then the mix.
python3 music.py
python3 -c "import json;print('const BEATS='+json.dumps(json.load(open('beats.json')))+';')" > beats.js
node "$HERE/render.mjs" "$WORK/video.html" "$WORK/video-noaudio.mp4"
ffmpeg -loglevel error -y -i video-noaudio.mp4 -i audio-raw.wav -map 0:v -map 1:a -c:v copy \
  -af "loudnorm=I=-14:TP=-1.5:LRA=11" -ar 48000 -c:a aac -b:a 192k -movflags +faststart -shortest "$OUT.mp4"
ffmpeg -loglevel error -y -ss 12.5 -i "$OUT.mp4" -frames:v 1 -q:v 2 "$OUT.jpg"
echo "done: $OUT.mp4 ($(ffprobe -v error -show_entries format=duration -of csv=p=0 "$OUT.mp4") s), $OUT.jpg"
