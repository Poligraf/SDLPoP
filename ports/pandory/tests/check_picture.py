# check_picture.py <window.ppm> <source.src> <integer|fit|stretch>
# integer: every source pixel is an exact n x n block, the picture is centred, the rest is black.
# fit/stretch: the picture has the right aspect box, centred, and is not empty.
import sys
def ppm(p):
    d = open(p, 'rb').read(); parts = d.split(b'\n', 3)
    w, h = map(int, parts[1].split()); return w, h, parts[3]
try:
    W, H, win = ppm(sys.argv[1]); src = open(sys.argv[2], 'rb').read(); mode = sys.argv[3]
except Exception as e:
    print('  FAIL: no picture written (%s)' % e); sys.exit(1)
S = lambda x, y: src[(y * 320 + x) * 3:(y * 320 + x) * 3 + 3]
distinct = len(set(S(x, y) for y in range(0, 200, 5) for x in range(0, 320, 5)))
if distinct < 3: print('  FAIL: the source frame looks empty (%d colours); try a later FRAME' % distinct); sys.exit(1)
P = lambda x, y: win[(y * W + x) * 3:(y * W + x) * 3 + 3]
bad = 0
if mode == 'integer':
    n = min(W // 320, H // 200); ox = (W - 320 * n) // 2; oy = (H - 200 * n) // 2
    for y in range(H):
        for x in range(W):
            sx, sy = x - ox, y - oy
            exp = S(sx // n, sy // n) if 0 <= sx < 320 * n and 0 <= sy < 200 * n else b'\0\0\0'
            if P(x, y) != exp:
                bad += 1
    print('  %s %dx%d: integer %dx at (%d,%d), %d wrong pixels, %d source colours' % ('ok  ' if not bad else 'FAIL', W, H, n, ox, oy, bad, distinct))
else:
    # fit: 16:10 box, stretch: 4:3 box (320x200 shown as 320x240), both the largest that fits, centred.
    asp = 1.6 if mode == 'fit' else 4 / 3.0
    vw = min(float(W), H * asp); vh = vw / asp
    ox = (W - vw) / 2.0; oy = (H - vh) / 2.0; fx = vw / 320.0; fy = vh / 200.0
    total = 0
    for y in range(H):
        for x in range(W):
            sx, sy = (x + 0.5 - ox) / fx, (y + 0.5 - oy) / fy
            exp = S(int(sx), int(sy)) if 0 <= sx < 320 and 0 <= sy < 200 else b'\0\0\0'
            if P(x, y) != exp: bad += 1
            total += 1
    # a non-integer scale puts block edges one pixel off now and then: allow 4% of the window, never more
    ok = bad <= total * 0.04
    print('  %s %dx%d: %s box %.0fx%.0f at (%.0f,%.0f), scale %.2fx%.2f, %.2f%% edge pixels differ' % ('ok  ' if ok else 'FAIL', W, H, mode, vw, vh, ox, oy, fx, fy, 100.0 * bad / total))
    bad = 0 if ok else 1
sys.exit(1 if bad else 0)
