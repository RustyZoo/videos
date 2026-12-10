// Renders video.html frame by frame (window.render(t)) and encodes the frames with ffmpeg.
// Usage: node render.mjs <video.html> <out.mp4>; next to video.html: beats.json, beats.js, clips.js, clips/, fonts/, img/.
import { chromium } from 'playwright-core';
import { spawn, execFileSync } from 'child_process';
import fs from 'fs';
import path from 'path';
const [html, out] = process.argv.slice(2).map(p => path.resolve(p));
const FPS = 30, DUR = JSON.parse(fs.readFileSync(path.join(path.dirname(html), 'beats.json'))).dur, N = Math.round(FPS * DUR);
const encoders = execFileSync('ffmpeg', ['-hide_banner', '-encoders']).toString();
const venc = encoders.includes('libx264') ? ['-c:v', 'libx264', '-preset', 'slow', '-crf', '14']
  : ['-c:v', 'libopenh264', '-b:v', '14M', '-maxrate', '20M', '-profile:v', 'high'];
const b = await chromium.launch({ executablePath: process.env.CHROME || undefined, args: ['--allow-file-access-from-files'] });
const p = await b.newPage({ viewport: { width: 1920, height: 1080 } });
p.on('pageerror', e => console.log('page error:', e.message));
await p.goto('file://' + html); await p.evaluate(() => window.ready);
const ff = spawn('ffmpeg', ['-loglevel', 'error', '-y', '-f', 'image2pipe', '-framerate', String(FPS), '-c:v', 'png', '-i', '-',
  ...venc, '-g', '60', '-pix_fmt', 'yuv420p', out], { stdio: ['pipe', 'inherit', 'inherit'] });
for (let i = 0; i < N; i++) {
  await p.evaluate(t => window.render(t), i / FPS);
  const buf = await p.screenshot({ type: 'png' });
  if (!ff.stdin.write(buf)) await new Promise(r => ff.stdin.once('drain', r));
  if (i % 300 === 0) console.log('frame', i, 'of', N);
}
ff.stdin.end(); await new Promise(r => ff.on('close', r)); await b.close(); console.log('frames', N);
