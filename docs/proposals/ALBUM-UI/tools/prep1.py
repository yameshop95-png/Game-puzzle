# Round 1 assets that the draft still uses: the fox seal and the two paper grain tiles.
# (The rest of the round 1 script made a hero image, a board and square thumbnails that no later round uses.)
# usage: python3 -I prep1.py <repo> <out>
# Reads the game repo (read-only) and writes <out>/img/fox.webp, paper.png and paper-light.png.
import math, os, random, sys
from PIL import Image, ImageFilter, ImageDraw, ImageChops

repo, out = sys.argv[1], sys.argv[2]
os.makedirs(out + '/img', exist_ok=True)

# the official fox art (assets/splash/card_fox.png), only resized
Image.open(repo + '/assets/splash/card_fox.png').convert('RGB').resize((400, 400), Image.LANCZOS).save(out + '/img/fox.webp', quality=86, method=6)

# paper grain tile, drawn by this script (no outside source): fine noise + a few fibres,
# stored as dark-on-transparent for multiply, and a light-on-transparent twin for dark surfaces.
# The two tiles in prototype/img/ came from a later run of this recipe with a lighter grain whose exact
# numbers were not kept. The strength and colour below are set to match them by measurement (alpha mean
# and maximum), so a rebuild gives a tile of the same kind and strength, not the same bytes.
random.seed(11); S = 256
n = Image.effect_noise((S, S), 22).filter(ImageFilter.GaussianBlur(0.6))
big = Image.effect_noise((S // 8, S // 8), 30).resize((S, S), Image.BICUBIC)
n = ImageChops.add(n, big, 2.0, 0)
fib = Image.new('L', (S, S), 0); d = ImageDraw.Draw(fib)
for _ in range(70):
    x, y = random.random() * S, random.random() * S; L = 4 + random.random() * 14; a = random.random() * 6.283
    d.line((x, y, x + L * math.cos(a), y + L * math.sin(a)), fill=int(40 + random.random() * 60), width=1)
fib = fib.filter(ImageFilter.GaussianBlur(0.5))
alpha = n.point(lambda v: max(0, min(255, int((128 - v) * 0.72))))
alpha = ImageChops.add(alpha, fib.point(lambda v: v // 5))
tile = Image.new('RGBA', (S, S), (96, 70, 42, 0)); tile.putalpha(alpha)
tile.save(out + '/img/paper.png', optimize=True)
light = n.point(lambda v: max(0, min(255, int((v - 128) * 0.72))))
t2 = Image.new('RGBA', (S, S), (255, 252, 244, 0)); t2.putalpha(light); t2.save(out + '/img/paper-light.png', optimize=True)
print('wrote fox.webp, paper.png, paper-light.png')
