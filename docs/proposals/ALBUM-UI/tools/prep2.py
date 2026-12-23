# Round 2 assets for the PaperFox draft. Reads the game repo (read-only) and writes into the draft folder.
# usage: python3 -I prep2.py <repo> <out>
# Order for a rebuild from an empty folder: prep1.py, prep2.py, prep4.py (each can also run alone).
import json, sys, os, random, math
from PIL import Image, ImageFilter, ImageChops, ImageDraw

repo, out = sys.argv[1], sys.argv[2]
m = json.load(open(repo + '/content/manifest.json'))
by = {p['image_id']: p for p in m}
sp = repo + '/assets/splash/'
os.makedirs(out + '/img', exist_ok=True); os.makedirs(out + '/js', exist_ok=True)

def path(i):
    p = by[i]; return f"{repo}/content/packs/{p['theme']}/1/{i}/play.webp"

# ---- paintings: wall images in their true proportions, larger ones for the open paintings ----
pos, cnt, data = {}, {}, {}
for p in m:
    cnt[p['theme']] = cnt.get(p['theme'], 0) + 1; pos[p['image_id']] = cnt[p['theme']]
FREE = 2
for p in m:
    i = p['image_id']; im = Image.open(path(i)).convert('RGB'); w, h = im.size
    H = 264; W = max(1, round(w * H / h))
    im.resize((W, H), Image.LANCZOS).save(f"{out}/img/w-{i}.webp", quality=76, method=6)
    if pos[i] <= FREE:
        k = 1100 / max(w, h)
        im.resize((round(w * k), round(h * k)), Image.LANCZOS).save(f"{out}/img/l-{i}.webp", quality=82, method=6)
    data[i] = dict(id=i, theme=p['theme'], pos=pos[i], title=p['title'], creator=(p.get('creator') or {}).get('name'),
                   year=p.get('creation_year'), inst=p['source']['institution'], mp=bool(p.get('masterpiece')), ar=round(w / h, 4))
HERO = 'landscapes_1_02'
data[HERO]['story'] = by[HERO]['text']['en']
js = '/* Titles, makers, years and the story come from the game\'s content/manifest.json (main, 23 Dec 2026). */\nwindow.PF_DATA = ' + json.dumps(data, ensure_ascii=False, indent=1) + ';\n'
open(out + '/js/data.js', 'w').write(js)

# ---- the official fox: its 14 parts placed as splash_v11.json places them, and its puzzle piece as a separate layer ----
j = json.load(open(sp + 'splash_v11.json'))
can = Image.new('RGBA', (1024, 1216), (0, 0, 0, 0))
for pc in j['pieces']:
    can.alpha_composite(Image.open(sp + os.path.basename(pc['file'])).convert('RGBA'), (pc['x'], pc['y']))
cx, cy = j['cardFox']['x'], j['cardFox']['y']
body = can.crop((cx, cy, cx + 800, cy + 800))
body.resize((640, 640), Image.LANCZOS).save(out + '/img/fox-body.webp', quality=90, method=6)
leaf = Image.open(sp + 'leaf_whole.png').convert('RGBA'); leaf.save(out + '/img/leaf.webp', quality=92, method=6)
for s in j['leaf']['wholeShadows']:
    Image.open(sp + os.path.basename(s['file'])).convert('RGBA').save(f"{out}/img/leaf-sh{s['sigma']}.webp", quality=80, method=6)
meta = dict(leaf=dict(x=j['leaf']['x'] - cx, y=j['leaf']['y'] - cy, w=leaf.width, h=leaf.height),
            shadows={str(s['sigma']): dict(dx=s['dx'], dy=s['dy'], w=Image.open(sp + os.path.basename(s['file'])).width, h=Image.open(sp + os.path.basename(s['file'])).height) for s in j['leaf']['wholeShadows']})
print('fox meta', json.dumps(meta))

# ---- the back of a piece: brown bookcloth, colour taken from the official piece ----
px = [c for c in leaf.resize((58, 66)).getdata() if c[3] > 250]
avg = tuple(sum(c[k] for c in px) // len(px) for k in range(3))
print('leaf colour', avg)
random.seed(5); S = 256
base = Image.new('RGB', (S, S), avg)
n1 = Image.effect_noise((S, S), 26).filter(ImageFilter.GaussianBlur(.5))
blot = Image.effect_noise((S // 16, S // 16), 34).resize((S, S), Image.BICUBIC)
weave = Image.new('L', (S, S), 128); d = ImageDraw.Draw(weave)
for k in range(-S, S * 2, 4):            # fine diagonal threads both ways, seamless because the step divides the tile
    d.line((k, 0, k + S, S), fill=112, width=1); d.line((k, S, k + S, 0), fill=144, width=1)
tex = ImageChops.add(ImageChops.add(n1, blot, 2.0, 0), weave, 2.0, 0)
def tone(v): return (v - 128) * .34
r, g, b = base.split(); t = tex
r = Image.eval(ImageChops.add(r, t.point(lambda v: int(128 + tone(v))), 1, -128), lambda v: v)
g = ImageChops.add(g, t.point(lambda v: int(128 + tone(v) * .9)), 1, -128)
b = ImageChops.add(b, t.point(lambda v: int(128 + tone(v) * .75)), 1, -128)
Image.merge('RGB', (r, g, b)).save(out + '/img/back.webp', quality=88, method=6)
print('done', len(data), 'open', sum(1 for v in data.values() if v['pos'] <= FREE), 'mp', [k for k, v in data.items() if v['mp']])
