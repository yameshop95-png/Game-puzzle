# Sheet of tablet pictures: tabsheet.py DIR SIZE SKIN out.png [w] [per_row]
import sys
from PIL import Image, ImageDraw
d, size, skin, out = sys.argv[1:5]; w = int(sys.argv[5]) if len(sys.argv) > 5 else 220; per = int(sys.argv[6]) if len(sys.argv) > 6 else 6
names = ['intro1', 'intro2', 'boot', 'home0', 'home1', 'hmenu', 'wall', 'view', 'play', 'pmenu', 'pset', 'done']
ims = [(n, Image.open(f'{d}/{n}-{size}-{skin}.png').convert('RGB')) for n in names]
h = round(w * ims[0][1].height / ims[0][1].width); rows = (len(ims) + per - 1) // per
o = Image.new('RGB', (per * (w + 6), rows * (h + 20)), 'white'); dr = ImageDraw.Draw(o)
for k, (n, im) in enumerate(ims):
    x = (k % per) * (w + 6); y = (k // per) * (h + 20); o.paste(im.resize((w, h)), (x, y + 18)); dr.text((x + 3, y + 3), n, fill='black')
o.save(out)
