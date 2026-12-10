import { chromium } from 'playwright-core';
import { spawn } from 'child_process';
// Run from the work folder (it holds video.html, fonts/, img/, clips/).
// CHROME may point at a Chromium binary; otherwise the one installed by playwright-core is used.
const exe = process.env.CHROME || undefined;
const enc = process.env.VCODEC_ARGS ? process.env.VCODEC_ARGS.split(' ') : ['-c:v', 'libopenh264', '-profile:v', 'high', '-b:v', '8M', '-maxrate', '14M', '-g', '60'];
const FPS = 30, DUR = 128 * 0.66675 + 2.4, N = Math.round(FPS * DUR);
const stills = process.argv.slice(2).map(Number);
const b = await chromium.launch({ executablePath: exe, args: ['--allow-file-access-from-files'] });
const p = await b.newPage({ viewport: { width: 1920, height: 1080 } });
p.on('pageerror', e => console.log('err:', e.message));
await p.goto('file://' + process.cwd() + '/video.html'); await p.evaluate(() => window.ready);
if (stills.length) {
  for (const t of stills) { await p.evaluate(t => window.render(t), t); await p.screenshot({ path: `still-${t.toFixed(2)}.png` }); }
} else {
  const ff = spawn('ffmpeg', ['-loglevel', 'error', '-y', '-f', 'image2pipe', '-framerate', String(FPS), '-c:v', 'png', '-i', '-',
    '-pix_fmt', 'yuv420p', ...enc, 'video.mp4'], { stdio: ['pipe', 'inherit', 'inherit'] });
  for (let i = 0; i < N; i++) {
    await p.evaluate(t => window.render(t), i / FPS);
    const buf = await p.screenshot({ type: 'png' });
    if (!ff.stdin.write(buf)) await new Promise(r => ff.stdin.once('drain', r));
    if (i % 300 === 0) console.log('frame', i, '/', N);
  }
  ff.stdin.end(); await new Promise(r => ff.on('close', r));
}
await b.close(); console.log('done');
