# How to rebuild the 88 s promo

These files rebuild `rustyzoo-promo-88s-landscape.mp4` and its poster from your own copy of the game. Nothing from the game is stored here. At build time, RustyZoo draws the game pictures headless and the scripts read the music and sounds from your install.

## What you need

- A RustyZoo binary from December 2026 or later: a release, or `cargo build --release` of the engine. It must have the `--profile enhanced` and `--ui-scale` options of `run`.
- Zoo Tycoon: Complete Collection (the base game with Dinosaur Digs and Marine Mania), English. The trials are not enough: the video uses scenario maps and both expansions.
- Python 3.12 or later, with numpy, scipy and Pillow.
- Node.js 20 or later and npm. The build installs `playwright-core` 1.64.1. Install its browser once with `npx playwright-core install --only-shell chromium`, or point `CHROME` at a Chromium binary.
- ffmpeg 6 or later, with an H.264 encoder. The build uses `libx264` when it is there, otherwise `libopenh264` at 8 Mb/s (the published file was made that way). Set `VCODEC_ARGS` to choose another encoder.
- Network access on the first run. The build downloads the comparison pair from the public screenshots repository, and the Jost and Crimson Pro fonts (SIL Open Font License) from the fontsource packages.

## Steps

```sh
./build.sh /path/to/rustyzoo "/path/to/Zoo Tycoon" /path/to/output
```

The video and the poster land in the output folder. The work files are in its `work` subfolder: frames, pictures, sounds and `audio.wav`. A second run skips the game captures when `work/clips` is already there. The whole build takes about half an hour, most of it the frame-by-frame render.

What each file does:

| File | Step |
|---|---|
| `capture.sh` | Runs RustyZoo headless with the input scripts of `scripts/`. Each run is a map, a fixed seed and a scripted clock, so the frames come out the same every time. It keeps the clips as JPEG frames and four stills: the main menu and the three interface scales. |
| `prepare.py` | Crops the menu art, enlarges the scale stills to 1920×1080 and fetches the comparison pair and the fonts. It also reads the game's sounds from your install: the two main menu themes, animal calls and interface sounds. |
| `music.py` | Edits the two menu themes into a 128-beat score at 90 BPM (about 85 s plus a 2.4 s ending), with the sounds placed on the beats of the cuts. |
| `video.html` | Every scene, in the website's style. `render(t)` draws the frame at time `t`; the beat grid and each scene's beats are at the top of its script. |
| `render.mjs` | Draws all 2632 frames (30 fps) in headless Chromium and encodes them with ffmpeg. `node render.mjs 12.5 40` writes stills at those seconds instead. |
| `build.sh` | Runs the steps above, then adds the music (loudness −14 LUFS, AAC 192 kb/s) and writes the poster from 10.9 s. |
| `assets/launcher.png` | A picture of RustyZoo's own launcher. |

## Timeline (one beat is 0.667 s)

| Beats | Seconds | Scene |
|---|---|---|
| 0–4 | 0–2.7 | Main menu, "Remember this?" |
| 4–12 | 2.7–8 | 4:3 to widescreen |
| 12–17 | 8–11.3 | Cover |
| 17–26 | 11.3–17.3 | Platforms |
| 26–34 | 17.3–22.7 | Original and RustyZoo, side by side |
| 34–45 | 22.7–30 | The original's bugs |
| 45–56 | 30–37.3 | The whole game |
| 56–64 | 37.3–42.7 | Made for today |
| 64–77 | 42.7–51.3 | Enhanced: the choice at start, then ultrawide |
| 77–85 | 51.3–56.7 | Interface scale |
| 85–97 | 56.7–64.7 | Coming next |
| 97–111 | 64.7–74 | Play together (planned) |
| 111–120 | 74–80 | Sister project zt1-engine |
| 120–128 + 2.4 s | 80–87.7 | Outro |

Zoo Tycoon logo, graphics and sounds (c) Microsoft. RustyZoo is not affiliated with Microsoft.
