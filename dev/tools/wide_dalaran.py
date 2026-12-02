# Dalaran (outside the dome) and the City of Dalaran (inside). Run from the repo root, then to_blp.py.
import sys, os; sys.path.insert(0, os.path.dirname(__file__))
z3 = open(os.path.join(os.path.dirname(__file__), 'wide_zones3.py')).read()
exec(z3[:z3.index("t, a = base('mulgore'")])

t, a = base('dalaran', 'dl')
# the dome's violet light ripples; arcane runes shimmer on its surface
lava_flip(t, a, 'art_dlW_dome', rg(330, 60, 1090, 500), rgb=(0.85, 0.6, 1), seed=3601, dirx=1, diry=-1, hue=(240, 330), lum=0.62, sat=0.15)
water_flip(t, a, 'art_dlW_water', rg(200, 480, 1300, 704), [0.95, 0.85, 1], hue=(0, 360), sat=0.0, seed=3602, lum=0.45)
mist_flip(a, 'art_dlW_mist', [(P(700, 0)[0], P(0, 490)[1], 450, 30), (P(1200, 0)[0], P(0, 440)[1], 150, 40), (P(330, 0)[0], P(0, 420)[1], 150, 40)], [0.9, 0.85, 1], 3603, 0.6)

t, a = base('dalaran_city', 'dlc')
falls_flip(t, a, 'art_dlcW_fountain', [bx(690, 460, 815, 565)], 3701, lmin=0.6)
# the rune ring in the sky: only the runes themselves (brighter than the sky around them), glinting as light runs round
L_ = t.max(2); hh = hsv(t); hi = L_ - cv2.GaussianBlur(L_, (0, 0), 6)
rm = (rg(250, 0, 1200, 210) & (hi > 0.05) & (hh[..., 0] > 230) & (hh[..., 0] < 340) & (hh[..., 1] > 0.12)).astype(np.float32)
rS = small(cv2.GaussianBlur(cv2.dilate(rm, np.ones((3, 3), np.uint8)), (0, 0), 1.2) * a)
nzr = cv2.resize(pnoise(256, [(4, 1), (8, 0.5)], 3702), (C*2, C))
atlas2([np.array([0.9, 0.7, 1]) * (ss(roll2(nzr, f*C*2/32), 0.45, 0.85) * rS)[..., None] for f in range(32)], 'art_dlcW_runes')
lava_flip(t, a, 'art_dlcW_crystal', rg(700, 360, 840, 470), rgb=(0.9, 0.65, 1), seed=3703, dirx=0, diry=-1, hue=(230, 330), lum=0.55, sat=0.25)

from PIL import Image
for n in ['dlW_mist']:
    f = 'media/art_%s.tga' % n; im = Image.open(f)
    A = np.asarray(im.resize((1024, 256), Image.LANCZOS)).copy()
    for r in range(4): A[r*64:r*64+2] = 0; A[r*64+62:r*64+64] = 0
    for c in range(8): A[:, c*128:c*128+2] = 0; A[:, c*128+126:c*128+128] = 0
    Image.fromarray(A, 'RGBA').save(f)
print('done')
