# tojpg.py SRC DST [FROM [TO]]: the engine's PNG frames, in order, as DST/0000.jpg ...
import sys, os
from PIL import Image
src, dst = sys.argv[1], sys.argv[2]
a = int(sys.argv[3]) if len(sys.argv) > 3 else 0
b = int(sys.argv[4]) if len(sys.argv) > 4 else 10**9
os.makedirs(dst, exist_ok=True)
k = 0
for i, f in enumerate(sorted(os.listdir(src))):
    if a <= i < b:
        Image.open(os.path.join(src, f)).convert('RGB').save(os.path.join(dst, '%04d.jpg' % k), quality=92)
        k += 1
print(dst, k)
