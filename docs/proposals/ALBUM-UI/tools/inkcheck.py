# Independent check of the sign from the picture: bright lettering pixels inside the plate, per line, left and right gaps.
import sys
from PIL import Image
png, x, y, w, h, z = sys.argv[1], *map(float, sys.argv[2:7])
im = Image.open(png).convert('RGB'); px = im.load()
X0, Y0, X1, Y1 = int(x * z), int(y * z), int((x + w) * z), int((y + h) * z)
rows = []
for yy in range(Y0 + 6, Y1 - 6):
    xs = [xx for xx in range(X0 + 6, X1 - 6) if sum(px[xx, yy]) > 600]
    rows.append((yy, xs))
ink = [r for r in rows if r[1]]
# split into two lines at the widest empty band
ys = [r[0] for r in ink]; gaps = [(ys[i + 1] - ys[i], ys[i]) for i in range(len(ys) - 1)]; g, cut = max(gaps)
for name, part in (('PaperFox', [r for r in ink if r[0] <= cut]), ('Jigsaw Puzzles', [r for r in ink if r[0] > cut])):
    l = min(min(r[1]) for r in part); rr = max(max(r[1]) for r in part)
    print(f"{name}: left {(l - X0) / z:.1f} right {(X1 - 1 - rr) / z:.1f} | top {(part[0][0] - Y0) / z:.1f} bottom {(Y1 - 1 - part[-1][0]) / z:.1f}")
print(f"gap between lines {g / z:.1f}")
