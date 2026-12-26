import json, sys
from PIL import Image, ImageFilter

if len(sys.argv) < 2:
    print(json.dumps({"x": 0.12, "y": 0.14, "luminance": 0.35, "token": "primary"}))
    sys.exit(0)

path = sys.argv[1]
rel_w = float(sys.argv[2]) if len(sys.argv) > 2 else 0.22
rel_h = float(sys.argv[3]) if len(sys.argv) > 3 else 0.18
scr_w = float(sys.argv[4]) if len(sys.argv) > 4 and float(sys.argv[4]) > 0 else 1920.0
scr_h = float(sys.argv[5]) if len(sys.argv) > 5 and float(sys.argv[5]) > 0 else 1080.0

im = Image.open(path).convert("RGB")
sw, sh = 320, 180
small = im.resize((sw, sh), Image.Resampling.BILINEAR)
edges = small.convert("L").filter(ImageFilter.FIND_EDGES)
px = small.load()
epx = edges.load()

box_w = max(16, min(sw - 16, int(sw * rel_w)))
box_h = max(14, min(sh - 24, int(sh * rel_h)))

def patch_stats(gx, gy):
    gx = max(4, min(sw - box_w - 4, gx))
    gy = max(4, min(sh - box_h - 18, gy))
    l_sum = e_sum = 0.0
    n = 0
    for y in range(gy, gy + box_h, 3):
        for x in range(gx, gx + box_w, 3):
            r, g, b = px[x, y]
            l_sum += (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255.0
            e_sum += epx[x, y] / 255.0
            n += 1
    return gx / sw, gy / sh, l_sum / max(1, n), e_sum / max(1, n)

best = None
for gy in range(6, sh - box_h - 22, 6):
    for gx in range(6, sw - box_w - 6, 8):
        rx, ry, mean_l, mean_e = patch_stats(gx, gy)
        # Reserve bottom bar (~10% height) and top-right calendar zone
        if ry > 0.70:
            continue
        if rx > 0.68 and ry < 0.36:
            continue
        calmness = 1.0 - min(1.0, mean_e * 2.4)
        mid_tone = 1.0 - min(1.0, abs(mean_l - 0.34) * 1.9)
        score = calmness * 0.70 + mid_tone * 0.30
        if best is None or score > best[0]:
            best = (score, rx, ry, mean_l)

_, bx, by, _ = best if best else (0.0, 0.12, 0.55, 0.35)
# Re-sample the exact final screen-clamped patch so color always matches where the clock lands
clamped_x = max(24.0, min(scr_w - scr_w * rel_w - 24.0, bx * scr_w))
clamped_y = max(24.0, min(scr_h - scr_h * rel_h - 110.0, by * scr_h))
fx, fy, final_l, _ = patch_stats(int((clamped_x / scr_w) * sw), int((clamped_y / scr_h) * sh))

if final_l > 0.58:
    token = "surface"
elif final_l < 0.22:
    token = "onSurface"
else:
    token = "primary"

print(json.dumps({
    "x": round(fx, 3),
    "y": round(fy, 3),
    "luminance": round(final_l, 3),
    "token": token
}))
