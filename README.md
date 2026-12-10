# RustyZoo videos

Short videos about [RustyZoo](https://rustyzoo.com), an open-source engine for Zoo Tycoon (2001) written in Rust. Bring your own copy of Zoo Tycoon (full game or the free official trial). Not affiliated with Microsoft.

| Date | Video | Format | Length |
|---|---|---|---|
| 2026-10-19 | [Same zoo, new engine](2026-10-19/rustyzoo-same-zoo-20s-landscape.mp4) | 1920×1080 | 20.5 s |
| 2026-10-19 | [The manual](2026-10-19/rustyzoo-the-manual-21s-landscape.mp4) | 1920×1080 | 21 s |
| 2026-11-02 | [Promo, landscape](2026-11-02/rustyzoo-promo-30s-landscape.mp4) | 1920×1080 | 30 s |
| 2026-11-02 | [Promo, portrait](2026-11-02/rustyzoo-promo-30s-portrait.mp4) | 1080×1920 | 30 s |
| 2026-12-10 | [For creators](2026-12-10-creators/rustyzoo-for-creators-75s-landscape.mp4) | 1920×1080 | 75.5 s |
| 2026-12-10 | [What RustyZoo is, and what comes next](2026-12-10/rustyzoo-promo-88s-landscape.mp4) | 1920×1080 | 88 s |

## Captions

**Same zoo, new engine:** Same zoo. Same lion. New engine. RustyZoo is an open-source reimplementation of Zoo Tycoon (2001), written in Rust, that runs your own copy of the game on Windows, macOS and Linux, checked against the original picture against picture. Pre-alpha, built milestone by milestone, and every step is in the gallery: https://rustyzoo.com

**The manual:** Spot the difference: one side is Zoo Tycoon (2001), the other is RustyZoo, an open-source engine written in Rust that runs your own copy of the game on Windows, macOS and Linux. Pre-alpha and not playable yet, but every step is dated in the gallery: https://rustyzoo.com

**Promo (30 s):** Remember this? Zoo Tycoon (2001), now on RustyZoo, an open-source engine written in Rust. Free play works today if you build it from source; saving games, research, scenarios and awards are on the way. Bring your own copy of the game (full game or free trial). Pre-alpha, GPL-3.0, Windows, macOS and Linux: https://rustyzoo.com

The pictures come from the public [screenshots](https://github.com/RustyZoo/screenshots) gallery and the website; the music is synthesized.

**For creators (75 s):** a pitch for streamers, YouTubers, retro and sim-game channels: why Zoo Tycoon (2001) on RustyZoo makes a good episode, what to show on stream (with the planned Enhanced mode and multiplayer marked as coming), and how to try it in three steps. The email blurb is in [outreach.txt](2026-12-10-creators/outreach.txt).

**For creators credits:** gameplay drawn by RustyZoo, headless, from the game's own files (scenario and freeform maps, the main menu); the comparison and launcher pictures from the website. Music: the main menu themes of Zoo Tycoon and Dinosaur Digs, edited to 75 s with the cuts on the beat (90 BPM); the elephant, lion and interface sounds are the game's own. Zoo Tycoon logo, graphics and sounds (c) Microsoft; RustyZoo is not affiliated with Microsoft.

**Promo credits:** pictures from the public screenshots gallery (the original game and RustyZoo), music and animal calls from the original game. Zoo Tycoon logo, graphics and sounds (c) Microsoft; RustyZoo is not affiliated with Microsoft.

**How the promo was made:** each scene is an HTML page in the website's style, rendered frame by frame with Playwright and encoded with ffmpeg.
The music is the game's own main menu theme, edited to 30 s in Python with numpy, with the cuts timed to its beat (90 BPM).

**What RustyZoo is (88 s, 10 December 2026):** Zoo Tycoon (2001), on a new engine. RustyZoo is a free, open-source engine written in Rust that runs your own copy of the game natively on Windows, macOS and Linux, x64 and ARM, checked against the original. The first public release is out. Enhanced, next to the Original version, already lets the game fill wide and ultrawide screens with an interface scale; a choice between the two in the launcher, multiplayer and more are planned. With thanks to our sister project zt1-engine. Bring your own copy of Zoo Tycoon (full game or free trial). Not affiliated with Microsoft. https://rustyzoo.com

How it was made: the game pictures are RustyZoo's own headless captures (the wide ones in Enhanced), the comparison pair comes from the website, each scene is an HTML page in the website's style rendered frame by frame with Playwright, and the music is the game's two main menu themes, edited in Python with numpy at 90 BPM so the cuts land on the beat, with animal calls and sounds from the game. Zoo Tycoon logo, graphics and sounds (c) Microsoft; RustyZoo is not affiliated with Microsoft. The scripts that rebuild it from your own copy of the game are in [2026-12-10/build](2026-12-10/build/).
