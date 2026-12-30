# Round 4: assets for the paintings that take turns on the home screen.
# usage: python3 -I prep4.py <repo> <out_dir> [preview.jpg [id ...]]
import json, os, sys
from PIL import Image, ImageDraw, ImageFont
repo, out = sys.argv[1], sys.argv[2]
m = json.load(open(repo + '/content/manifest.json')); by = {p['image_id']: p for p in m}
# hero = (y0%, y1%, centre x%, x min%, x max%): a square cut from the original, inside any paper margin;
# rect = (x0%, y0%, x1%, y1%) for a tall sheet. hx, hy: which part of that cut a tall home frame keeps.
PICKS = {
 'a1p5':            dict(hx=.53, hy=.5, hero=(1.2, 98.8, 60, 1.2, 98.8)),
 'a1p18':           dict(hx=.50, hy=.5, hero=(2.3, 96.8, 48, 2, 98.5), short='Rooster, Hen and Chicken'),
 'landscapes_1_13': dict(hx=.40, hy=.5, hero=(2.2, 97.6, 48.5, 1.7, 98), short='Under the Wave off Kanagawa'),
 'landscapes_1_21': dict(hx=.60, hy=.5, hero=(1.2, 99.3, 63, 1, 99.4)),
 'space_1_11':      dict(hx=.50, hy=.5, rect=(3.5, 4, 96.5, 96.5), short='Chart of the Signs of the Zodiac'),
 'space_1_25':      dict(hx=.50, hy=.5, hero=(14.5, 84, 49.5, 0, 100)),
 'maps_1_21':       dict(hx=.50, hy=.5, hero=(6.5, 93.5, 48, 0, 100)),
 'maps_1_16':       dict(hx=.62, hy=.5, hero=(6.5, 91, 49.5, 0, 100)),
 'landmarks_1_11':  dict(hx=.717, hy=.5, hero=(2.6, 96.8, 65.45, 2.3, 97.7), short='South Wind, Clear Sky (Red Fuji)'),
 'landmarks_1_02':  dict(hx=.50, hy=.5, hero=(.3, 99.7, 38, .3, 98.7)),
 # 24 Dec: a player who has not bought the Level 1 Pack sees only free paintings on the home screen ("khách chưa mua gói
 # thì em random 2 tấm free thôi"); landmarks_1_02 is the one free painting of the ten, this is the second. The game's
 # file has a thin pale frame edge, about 16 to 22 px of 1600x1216, so the cut stays 2% inside it on every side.
 'landscapes_1_02': dict(hx=.50, hy=.5, hero=(2.0, 97.8, 45, 1.8, 98.2)),
 # 29 Dec: on the home screen only short or middling names ("chỉ chọn tên ngắn hoặc vừa thôi"), so five of the ten
 # were replaced ("1 B còn lại A"); the five they replace stay above, for the tests of a game in progress with a long
 # name, and take no turn. Indian Summer is upright: the cut keeps it whole inside its thin gold frame edge; the two
 # Cellarius plates are cut square inside the plate's ruled border.
 'landscapes_1_19': dict(hx=.45, hy=.5, rect=(1.0, 0.9, 99.0, 99.2)),
 'landmarks_1_19':  dict(hx=.12, hy=.5, hero=(1.9, 98.4, 30, 1.6, 98.6)),
 'space_1_12':      dict(hx=.50, hy=.5, hero=(12.4, 85.2, 50, 13.3, 87.5)),
 'a1p13':           dict(hx=.45, hy=.5, hero=(0.6, 99.4, 55, 0.4, 99.6)),
 'space_1_23':      dict(hx=.50, hy=.5, hero=(12.6, 85.0, 50, 12.9, 86.6)),
}
# James's rule (23 Dec): a Masterpiece never takes a turn on the home screen
for _i in PICKS: assert not by[_i].get('masterpiece'), 'Masterpiece not allowed on the home screen: ' + _i
def play(i): p = by[i]; return Image.open(f"{repo}/content/packs/{p['theme']}/1/{i}/play.webp").convert('RGB')
def crop_box(im, ar, focal):   # where the square board is cut from the print, in pixels
    w, h = im.size; fx, fy = (focal or [0, 0])
    if w / h > ar: cw, ch = h * ar, h
    else: cw, ch = w, w / ar
    x = (w - cw) / 2 * (1 + fx); y = (h - ch) / 2 * (1 + fy)
    return (int(x), int(y), int(x + cw), int(y + ch))
def crop(im, ar, focal):   # the square board, as in round 1
    return im.crop(crop_box(im, ar, focal))
CAP = 1.5   # prints of the full group (no jigsaw_framing): long side at most 1.5 times the short side (chat, 23 Dec)
def board_box(im, i):   # focal_crop: the square board, as in round 1; the full group: the whole print, cut by focal only past CAP
    p = by[i]; w, h = im.size
    if p.get('jigsaw_framing') == 'focal_crop': return crop_box(im, 1.0, p.get('focal'))
    if w / h > CAP: return crop_box(im, CAP, p.get('focal'))
    if h / w > CAP: return crop_box(im, 1 / CAP, p.get('focal'))
    return (0, 0, w, h)
def board(i):
    im = play(i); im = im.crop(board_box(im, i)); k = 1200 / max(im.size)
    return im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS)
def hero_src(i, spec):
    im = play(i); w, hh = im.size
    if spec.get('rect'):
        x0, y0, x1, y1 = spec['rect']; im = im.crop((round(w * x0 / 100), round(hh * y0 / 100), round(w * x1 / 100), round(hh * y1 / 100)))
        k = min(1, 1000 / im.width); return im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS)
    y0, y1, cx, xa, xb = spec['hero']; a, b = hh * y0 / 100, hh * y1 / 100; s = b - a
    x = min(max(w * cx / 100 - s / 2, w * xa / 100), w * xb / 100 - s)
    im = im.crop((round(x), round(a), round(x + s), round(b))); k = min(1200, im.width); return im.resize((k, k), Image.LANCZOS)
def cover(src, wr, hx, hy):
    SW, SH = src.size
    if SW / SH > wr: sh, sw = SH, SH * wr
    else: sw, sh = SW, SW / wr
    x, y = (SW - sw) * hx, (SH - sh) * hy
    return src.crop((round(x), round(y), round(x + sw), round(y + sh)))
if len(sys.argv) > 3:   # preview sheet: each id at 5:7, 5:8 and 5:5 with the plates and the gap marked
    ids = sys.argv[4:] or list(PICKS); f = ImageFont.truetype(out + '/fonts/AtkinsonHyperlegible-Bold.ttf', 13)
    tw = 200; cols = len(ids); sh = Image.new('RGB', (cols * (tw + 8), 280 + 320 + 200 + 3 * 8 + 20), '#15100b'); d = ImageDraw.Draw(sh, 'RGBA')
    for k, i in enumerate(ids):
        spec = PICKS[i]; src = hero_src(i, spec); x = k * (tw + 8); y = 0
        for rows in (7, 8, 5):
            th = tw * rows // 5; im = cover(src, 5 / rows, spec['hx'], spec['hy']).resize((tw, th), Image.LANCZOS); sh.paste(im, (x, y)); c = tw / 5
            d.rectangle((x, y, x + 2 * c, y + c), fill=(116, 67, 31, 240)); d.rectangle((x + 4 * c, y, x + tw, y + c), fill=(116, 67, 31, 240)); d.rectangle((x + 3 * c, y + th - c, x + 4 * c, y + th), fill=(20, 12, 6, 240)); y += th + 8
        d.text((x + 2, y), i, fill='#ffd27a', font=f)
    sh.save(sys.argv[3], quality=86); print(sh.size); sys.exit()
os.makedirs(out + '/img', exist_ok=True); os.makedirs(out + '/js', exist_ok=True); rows = []
# ONLY=id,id writes the pictures of those ids alone (the others keep their bytes); picks.js is still written whole
ONLY = [x for x in os.environ.get('ONLY', '').split(',') if x]
for i, spec in PICKS.items():
    p = by[i]
    if not ONLY or i in ONLY: board(i).save(f'{out}/img/b-{i}.webp', quality=84, method=6)
    lp = f'{out}/img/l-{i}.webp'
    if not os.path.exists(lp): im = play(i); k = 1100 / max(im.size); im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS).save(lp, quality=82, method=6)
    if not ONLY or i in ONLY: hero_src(i, spec).save(f'{out}/img/h-{i}.webp', quality=84, method=6)
    r = dict(id=i, hx=spec['hx'], hy=spec['hy'], story=p['text']['en'])
    im = play(i); w, h = im.size; x0, y0, x1, y1 = board_box(im, i)
    r['ar'] = round(w / h, 5); r['bar'] = round((x1 - x0) / (y1 - y0), 5)   # the print's shape, and the board's
    r['crop'] = [round(x0 / w, 5), round(y0 / h, 5), round(x1 / w, 5), round(y1 / h, 5)]   # where the board sits in the print, for the whole painting at 100%
    if spec.get('short'): r['short'] = spec['short']
    rows.append(r)
open(out + '/js/picks.js', 'w').write("/* The paintings of the home screen. One per fresh open takes its turn there: with the Level 1 Pack, the ten of TURN in app.js, two from\n   each of the game's five themes; without it, the two free ones (landmarks_1_02 and landscapes_1_02). The five long names that the ten had\n   before 29 Dec stay here for the tests of a game in progress with a long name (?pick=id), and take no turn.\n   img/h-<id>.webp is the picture cut inside its paper margin; hx, hy say which part of it the tall home frame keeps;\n   short is the title cut at a natural break for the narrow home label. Stories come from content/manifest.json (text.en). */\nwindow.PF_PICKS = " + json.dumps(rows, ensure_ascii=False, indent=1) + ";\n")
print('wrote', len(rows))
