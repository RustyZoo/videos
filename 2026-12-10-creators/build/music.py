# Edit the game's own menu themes (Dinosaur Digs, base, Dinosaur Digs) to the video, add game sounds on beats.
import json, numpy as np
from scipy.io import wavfile
from scipy.signal import resample_poly
SR = 48000
def load(p):
    sr, x = wavfile.read(p); x = x.astype(np.float32) / 32768
    if x.ndim == 1: x = np.stack([x, x], 1)
    return resample_poly(x, 320, 147, axis=0).astype(np.float32)  # 22050 -> 48000
base, dd = load('raw/base-mainmenu.wav'), load('raw/dd-mainmenu.wav')
PH = 0.07                      # first beat after the start of each loop
segs = [(base, 24), (dd, 32), (base, 24), (dd, 32)]
TRIM = int(PH * SR)            # start on the first beat
out, beats, pos = [], [], 0
for i, (s, nb) in enumerate(segs):
    P = len(s) / SR / nb
    beats += [ (pos + PH * SR) / SR - PH + j * P for j in range(nb)]
    out.append(s); pos += len(s)
# tail: the start of the next loop of the Dinosaur Digs theme, faded out
tail = dd[: int(1.2 * SR)].copy(); tail *= np.linspace(1, 0, len(tail))[:, None] ** 1.6
out.append(tail)
# 12 ms crossfades at the seams
mix = out[0]
for s in out[1:]:
    n = int(0.012 * SR); r = np.linspace(0, 1, n)[:, None]
    s = s.copy(); s[:n] = s[:n] * r + mix[-n:] * (1 - r); mix = np.concatenate([mix[:-n], s])
mix = mix[TRIM:]
beats = [b for b in beats]   # beat k at beats[k] seconds in the trimmed track (beat 0 = 0)
beats = [round(b - beats[0], 4) for b in beats]
mix *= 0.8
def sfx(name, k, gain, off=0.0):
    s = load('raw/sfx/' + name); t0 = int((beats[k] + off) * SR)
    end = min(len(mix), t0 + len(s)); mix[t0:end] += gain * s[: end - t0]
CUES = json.load(open('cues.json'))
for c in CUES: sfx(c['s'], c['b'], c['g'], c.get('o', 0.0))
mix = np.tanh(mix * 1.1) / np.tanh(1.1)
wavfile.write('audio-raw.wav', SR, (mix * 32767).astype(np.int16))
json.dump({'beats': beats, 'dur': round(len(mix) / SR, 3)}, open('beats.json', 'w'))
print('dur', len(mix) / SR, 'beats', len(beats), 'last beat', beats[-1])
