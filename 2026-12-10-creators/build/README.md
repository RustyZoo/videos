# Building the video for creators

`build.sh` rebuilds `rustyzoo-for-creators-75s-landscape.mp4` and its poster from scratch. The repository holds only the scripts, the page that draws the cards and the launcher picture. Everything from the game (gameplay, music, sounds, the menu) is drawn or read at build time from your own copy of the game.

## What you need

- A `rustyzoo` binary built from RustyZoo commit `a525fe7a` or later (the enhanced profile and the headless `--png-every` frames). See the RustyZoo README to build it.
- The full game with both expansions (Zoo Tycoon: Complete Collection): the folder that holds `zoo.ini`.
- The free Zoo Tycoon trial: the folder the RustyZoo launcher unpacks it to, or the one `ci/fetch-trials.sh` makes in the RustyZoo repository.
- Node.js 18 or later and npm, Python 3 with numpy and scipy, ffmpeg (with libx264 or libopenh264, and AAC), `unzip`, `curl`.
- A network connection: the script fetches the website's fonts (Jost, Crimson Pro) from Google Fonts, two pictures from the public screenshots repository and the walk-through script `ci/playable.txt` from the RustyZoo repository, each at a pinned version.

## Steps

```sh
cd 2026-12-10-creators/build
npm install
npx playwright-core install chromium-headless-shell
RUSTYZOO=/path/to/rustyzoo \
ZT_DATA="/path/to/Zoo Tycoon" \
ZT_TRIAL=/path/to/base-trial \
OUT=/path/to/rustyzoo-for-creators-75s-landscape \
./build.sh
```

`WORK` sets the scratch folder (a new temporary folder by default; about 1 GB at its peak). `CHROME` points to another Chromium if you do not want the one Playwright installs. The build takes about 15 minutes on 16 cores, most of it drawing the 2271 frames.

## How it works

1. **Sounds.** The menu themes of Zoo Tycoon and Dinosaur Digs, the elephant and lion calls and two interface sounds are unpacked from the game's `.ztd` archives.
2. **Gameplay.** The engine plays seven runs without a window and writes every frame: scenario zoos (`scn01a`, `scn19`, `scn25`, `med_kids`) in the enhanced profile at 1536x864 and in the faithful profile at 1024x768, the trial walk-through `ci/playable.txt` (a zoo built from a bare map), and the main menu. The scripts in `scripts/` set the size, close the scenario messages and skip the intro movies. Every run has a fixed seed, so the frames are the same each time.
3. **Music.** `music.py` puts the two themes end to end (Zoo Tycoon, Dinosaur Digs, Zoo Tycoon, Dinosaur Digs: 112 beats at 90 BPM), adds the game sounds of `cues.json` on their beats and writes `beats.json`, the time of every beat.
4. **Cards and cuts.** `video.html` draws each frame in the website's style (paper, ink, jungle green, brass, the Jost and Crimson Pro fonts) with the gameplay crops placed over it. Every scene starts on a beat of `beats.json`. `render.mjs` steps it at 30 frames a second in headless Chromium and pipes the frames to ffmpeg.
5. **Mix.** ffmpeg adds the music at -14 LUFS and takes the poster at 12.5 s.

The launcher picture `assets/launcher.png` is the one on the website (Fig. 3).
