#!/usr/bin/env bash
# capture.sh ENGINE GAME_DIR WORK: game pictures drawn by RustyZoo, headless, into WORK/clips and WORK/raw-img.
set -euo pipefail
ENGINE=$1 GAME=$2 WORK=$3
HERE=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$WORK/clips" "$WORK/raw-img" "$WORK/tmp"
export RUSTYZOO_ENGLISH_DATES=1
run() { # name keep_from keep_to -- run arguments
  local n=$1 a=$2 z=$3; shift 4
  rm -rf "$WORK/tmp/$n"
  RUSTYZOO_USER_DIR="$WORK/tmp/user-$n" "$ENGINE" --data "$GAME" run "$@" --headless --png-every 1 --out "$WORK/tmp/$n" > "$WORK/tmp/$n.log" 2>&1
  python3 "$HERE/tojpg.py" "$WORK/tmp/$n" "$WORK/clips/$n" "$a" "$z"
  rm -rf "$WORK/tmp/$n"
}
S="$HERE/scripts"
run c43    110 230 -- maps/scn19.zoo --passes 230 --clock 67 --seed 2 --script "$S/s19f.txt"
run cwide  110 250 -- maps/scn19.zoo --passes 250 --clock 67 --seed 2 --script "$S/s19wide.txt" --profile enhanced
run cultra 110 260 -- maps/scn19.zoo --passes 260 --clock 67 --seed 2 --script "$S/s19ultra.txt" --profile enhanced
run lion   0 100000 -- maps/scn01a.zoo --passes 401 --clock 67 --seed 1 --script "$S/lion.txt"
run dolphin 0 100000 -- maps/scn28.zoo --passes 330 --clock 200 --seed 1 --script "$S/dolphin.txt"
run heli   0 100000 -- maps/sm_aqua.zoo --passes 200 --clock 67 --seed 1 --cash 75000 --script "$S/heli.txt"
# stills: the last frame of each run
still() { # name -- run arguments
  local n=$1; shift 2
  rm -rf "$WORK/tmp/$n"
  RUSTYZOO_USER_DIR="$WORK/tmp/user-$n" "$ENGINE" --data "$GAME" run "$@" --headless --png-every 1 --out "$WORK/tmp/$n" > "$WORK/tmp/$n.log" 2>&1
  cp "$WORK/tmp/$n/$(ls "$WORK/tmp/$n" | tail -1)" "$WORK/raw-img/$n.png"
  rm -rf "$WORK/tmp/$n"
}
still menu -- --passes 50 --clock 67 --script "$S/menu.txt"
still scale-small -- maps/med_kids.zoo --profile enhanced --ui-scale 1 --passes 14 --clock 67 --seed 3 --script "$S/sc-small.txt"
still scale-auto -- maps/med_kids.zoo --profile enhanced --ui-scale auto --passes 14 --clock 67 --seed 3 --script "$S/sc-auto.txt"
still scale-large -- maps/med_kids.zoo --profile enhanced --ui-scale max --passes 14 --clock 67 --seed 3 --script "$S/sc-large.txt"
