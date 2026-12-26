# Large copies (img/l-<id>.webp, 1100 px on the long side) of every painting, for the one-painting screen and the
# finished screen of the draft page. Made exactly as prep2.py makes its large copies, from the game's own
# content/packs/<theme>/1/<id>/play.webp (read-only). The PR keeps only the copies prep2.py writes, so the public repo
# does not grow; the private draft page carries all of them.
# usage: python3 -I prep_large.py <repo> <out>     (writes <out>/img/l-*.webp, skips copies that already exist)
import json, os, sys
from PIL import Image

repo, out = sys.argv[1], sys.argv[2]
m = json.load(open(repo + '/content/manifest.json'))
os.makedirs(out + '/img', exist_ok=True)
made = 0
for p in m:
    i = p['image_id']; dst = f"{out}/img/l-{i}.webp"
    if os.path.exists(dst):
        continue
    im = Image.open(f"{repo}/content/packs/{p['theme']}/1/{i}/play.webp").convert('RGB'); w, h = im.size
    k = 1100 / max(w, h)
    im.resize((round(w * k), round(h * k)), Image.LANCZOS).save(dst, quality=82, method=6)
    made += 1
print('large copies made', made, 'of', len(m))
