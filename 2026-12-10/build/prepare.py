# prepare.py ENGINE GAME_DIR WORK: page pictures, fonts and the game's sounds for the work folder.
import sys, os, subprocess, zipfile, urllib.request
from PIL import Image
engine, game, work = sys.argv[1:4]
here = os.path.dirname(os.path.abspath(__file__))
img, snd, fonts = (os.path.join(work, d) for d in ('img', 'snd', 'fonts'))
for d in (img, snd, fonts): os.makedirs(d, exist_ok=True)
raw = os.path.join(work, 'raw-img')

# the menu art (800x600 in the middle of the 1024x768 frame)
Image.open(os.path.join(raw, 'menu.png')).convert('RGB').crop((112, 84, 912, 684)).save(os.path.join(img, 'menu-art.png'))
# interface scale stills, enlarged to 1920x1080 as the window would show them
for n in ('small', 'auto', 'large'):
    im = Image.open(os.path.join(raw, 'scale-%s.png' % n)).convert('RGB')
    w, h = im.size
    if w < 1920: im = im.resize((w * 2, h * 2), Image.NEAREST)
    im.resize((1920, 1080), Image.BILINEAR).save(os.path.join(img, 'scale-%s.jpg' % n), quality=93)
# RustyZoo's own launcher
Image.open(os.path.join(here, 'assets', 'launcher.png')).save(os.path.join(img, 'launcher.png'))

def get(url, path):
    if not os.path.exists(path):
        urllib.request.urlretrieve(url, path)
# the comparison pair from the public screenshots repository
SHOTS = 'https://raw.githubusercontent.com/RustyZoo/screenshots/main/'
get(SHOTS + 'original/2026-10-16-pr366-animal-panel.png', os.path.join(img, 'cmp-original.png'))
get(SHOTS + 'm6/2026-10-16-pr366-animal-panel.png', os.path.join(img, 'cmp-rustyzoo.png'))
# Jost and Crimson Pro (SIL Open Font License), the website's fonts
FS = 'https://cdn.jsdelivr.net/npm/@fontsource-variable/'
get(FS + 'jost@5.2.5/files/jost-latin-wght-normal.woff2', os.path.join(fonts, 'jost.woff2'))
get(FS + 'crimson-pro@5.2.5/files/crimson-pro-latin-wght-normal.woff2', os.path.join(fonts, 'crimson.woff2'))
get(FS + 'crimson-pro@5.2.5/files/crimson-pro-latin-wght-italic.woff2', os.path.join(fonts, 'crimson-italic.woff2'))

# the game's sounds, read from the player's own copy
def cat(member, out):
    with open(os.path.join(snd, out), 'wb') as f:
        subprocess.run([engine, '--data', game, 'cat', member], stdout=f, check=True)
cat('sounds/mainmenu.wav', 'mainmenu.wav')  # the Complete Collection menu theme
for m in ('animals/lion/cat_lgr.wav', 'animals/elephant/ele1.wav', 'animals/dolphin/surfjump.wav',
          'sounds/place.wav', 'sounds/smile.wav', 'sounds/uiclick.wav'):
    cat(m, m.replace('/', '_'))
cat('sounds/helicopt.wav', 'helicopt.wav')
cat('sounds/applsvs.wav', 'applsvs.wav')
# the 2001 menu theme, the copy in the base game's sounds.ztd (the expansions replace it)
ztd = next(os.path.join(game, f) for f in os.listdir(game) if f.lower() == 'sounds.ztd')
with zipfile.ZipFile(ztd) as z:
    name = next(n for n in z.namelist() if n.lower() == 'sounds/mainmenu.wav')
    open(os.path.join(snd, 'mm-sounds.ztd.wav'), 'wb').write(z.read(name))
print('prepared', work)
