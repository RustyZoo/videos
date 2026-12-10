# Edits the game's two main menu themes into the 128-beat (90 BPM) score and adds the game's sounds.
# Run from the work folder: reads snd/*.wav, writes audio.wav.
import numpy as np, scipy.io.wavfile as w
from scipy.signal import resample_poly, resample
SR=44100; BEAT=0.66675
def ld(f):
    sr,x=w.read('snd/'+f); x=x.astype(np.float32)/32768
    if x.ndim==1: x=np.stack([x,x],1)
    return resample_poly(x,SR//sr,1,axis=0) if sr!=SR else x
def fit(x,beats):  # stretch to exactly n beats
    n=int(round(beats*BEAT*SR)); return resample(x,n,axis=0).astype(np.float32)
CC=fit(ld('mainmenu.wav'),32); BASE=fit(ld('mm-sounds.ztd.wav'),24)
DUR=128*BEAT+2.4; N=int(DUR*SR)+1
out=np.zeros((N,2),np.float32)
def put(x,beat,gain=1.0,fade_in=0.004,fade_out=0.004):
    x=x.copy(); a=int(fade_in*SR); c=int(fade_out*SR)
    if a: x[:a]*=np.linspace(0,1,a)[:,None]
    if c: x[-c:]*=np.linspace(1,0,c)[:,None]
    s=int(round(beat*BEAT*SR)); e=min(N,s+len(x)); out[s:e]+=gain*x[:e-s]
for seg,beat in [(CC,0),(BASE,32),(CC,56),(BASE,88)]: put(seg,beat,0.85)
put(CC[:int(round(16*BEAT*SR))],112,0.85)
end=CC[:int(3.6*BEAT*SR)]; end=end*np.r_[np.ones(int(1.0*BEAT*SR)),np.linspace(1,0,len(end)-int(1.0*BEAT*SR))**2][:,None]
put(end,128,0.85)
fx=[('animals_lion_cat_lgr.wav',0,0.9),('animals_elephant_ele1.wav',8,0.8),('animals_dolphin_surfjump.wav',45+11/3,0.6),
    ('helicopt.wav',45+22/3,0.35),('sounds_place.wav',13.75,0.6),('sounds_place.wav',85.5,0.7),('sounds_place.wav',97.5,0.7),
    ('sounds_smile.wav',112.5,0.6),('applsvs.wav',114.25,0.45),('sounds_place.wav',124,0.7)]
for n in (18.5,19,19.5,22,22.5,35,38,41,46,49,52,57,60,65,86.5,91.5,98.5,101.5,104.5,107): fx.append(('sounds_uiclick.wav',n,0.45))
for f,beat,g in fx:
    x=ld(f)
    if f=='helicopt.wav': x=x[:int(2.6*SR)]; x*=np.r_[np.linspace(0,1,int(.3*SR)),np.ones(len(x)-int(.9*SR)),np.linspace(1,0,int(.6*SR))][:,None]
    if f=='applsvs.wav': x=x[:int(3.2*SR)]; x[-int(1.0*SR):]*=np.linspace(1,0,int(1.0*SR))[:,None]
    put(x,beat,g,0.002,0.02)
pk=np.abs(out).max(); print('peak',pk); out*=0.89/pk
w.write('audio.wav',SR,(out*32767).astype(np.int16)); print('dur',N/SR)
