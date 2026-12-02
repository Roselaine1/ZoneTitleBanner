# Redone paintings after the duplicate check: Sunken Temple, Dire Maul, Blackfathom Deeps, Blackrock Spire,
# Ruins of Ahn'Qiraj (cropped out of its painted frame), Naxxramas. Run from the repo root, then to_blp.py.
import sys, os; sys.path.insert(0, os.path.dirname(__file__))
z3 = open(os.path.join(os.path.dirname(__file__), 'wide_zones3.py')).read()
exec(z3[:z3.index("t, a = base('mulgore'")])
def runes(t, a, path, region, hue, rgb, seed, sat=0.25, lum=0.45, dy=0, dx=1):
    L_ = t.max(2); hh = hsv(t)
    rm = (region & (hh[..., 0] > hue[0]) & (hh[..., 0] < hue[1]) & (hh[..., 1] > sat) & (L_ > lum)).astype(np.float32)
    rS = small(cv2.GaussianBlur(cv2.dilate(rm, np.ones((3, 3), np.uint8)), (0, 0), 1.2) * a)
    nzr = cv2.resize(pnoise(256, [(4, 1), (8, 0.5)], seed), (C*2, C))
    atlas2([np.array(rgb) * (ss(roll2(nzr, dx*f*C*2/32, dy*f*C/32), 0.4, 0.85) * rS)[..., None] for f in range(32)], path)

t, a = base('sunkentemple', 'st2')
water_flip(t, a, 'art_st2W_water', rg(150, 440, 1300, 704), [0.8, 1, 0.85], hue=(90, 200), sat=0.05, seed=7601, lum=0.2)
shafts_flip(a, 'art_st2W_shafts', [(P(700, 0)[0], P(0, 30)[1], 70, 520), (P(640, 0)[0], P(0, 30)[1], 40, 430), (P(760, 0)[0], P(0, 30)[1], 40, 430)], (0, 1), [0.75, 1, 0.75])
mist_flip(a, 'art_st2W_mist', [(P(700, 0)[0], P(0, 500)[1], 450, 50), (P(300, 0)[0], P(0, 450)[1], 200, 40), (P(1150, 0)[0], P(0, 450)[1], 200, 40)], [0.75, 0.95, 0.8], 7602, 0.7)

t, a = base('diremaul', 'dir')
runes(t, a, 'art_dirW_portal', rg(640, 220, 770, 490), (250, 320), [0.85, 0.6, 1], 7701, sat=0.2, lum=0.5, dy=-1, dx=0)
shafts_flip(a, 'art_dirW_shafts', [(P(700, 0)[0], P(0, 120)[1], 60, 500), (P(560, 0)[0], P(0, 120)[1], 36, 420), (P(860, 0)[0], P(0, 120)[1], 36, 420)], (0, 1), [1, 0.85, 0.6])

t, a = base('blackfathom', 'bfd')
falls_flip(t, a, 'art_bfdW_falls', [bx(295, 80, 380, 390), bx(640, 170, 690, 300), bx(1090, 200, 1160, 370)], 7801, lmin=0.55)
water_flip(t, a, 'art_bfdW_water', rg(200, 280, 1250, 680), [0.75, 0.95, 1], hue=(170, 230), sat=0.15, seed=7802, lum=0.35)
mist_flip(a, 'art_bfdW_mist', [(P(350, 0)[0], P(0, 380)[1], 120, 50), (P(1120, 0)[0], P(0, 360)[1], 120, 50), (P(700, 0)[0], P(0, 560)[1], 400, 40)], [0.75, 0.9, 1], 7803, 0.7)

t, a = base('brs', 'brs')
lava_flip(t, a, 'art_brsW_lava', rg(100, 350, 1300, 704) | rg(900, 200, 1300, 450), seed=7901, dirx=0, diry=1)
mist_flip(a, 'art_brsW_smoke', [(P(700, 0)[0], P(0, 90)[1], 600, 100), (P(1000, 0)[0], P(0, 330)[1], 120, 60)], [0.35, 0.28, 0.25], 7902, 0.6)

t, a = base('ruinsaq', 'raq')
dust_flip(a, 'art_raqW_sand', 250, 800, [1, 0.85, 0.6], 8001, 0.6)
mist_flip(a, 'art_raqW_storm', [(1100, 420, 250, 120), (300, 400, 250, 100), (1750, 420, 250, 100)], [1, 0.87, 0.65], 8002, 0.6)

t, a = base('naxxramas', 'nax')
runes(t, a, 'art_naxW_runes', rg(440, 490, 1010, 650), (80, 170), [0.45, 1, 0.45], 8101, sat=0.25, lum=0.45)
mist_flip(a, 'art_naxW_mist', [(P(350, 0)[0], P(0, 560)[1], 300, 50), (P(1050, 0)[0], P(0, 560)[1], 300, 50), (P(700, 0)[0], P(0, 630)[1], 400, 40)], [0.5, 0.9, 0.6], 8102, 0.8)

import glob
from PIL import Image
for f in glob.glob('media/art_*W_*.tga'):
    if not any(k in f for k in ['_mist', '_smoke', '_shafts', '_sand', '_storm']): continue
    im = Image.open(f)
    if im.size != (2048, 512): continue
    A = np.asarray(im.resize((1024, 256), Image.LANCZOS)).copy()
    for r in range(4): A[r*64:r*64+2] = 0; A[r*64+62:r*64+64] = 0
    for c in range(8): A[:, c*128:c*128+2] = 0; A[:, c*128+126:c*128+128] = 0
    Image.fromarray(A, 'RGBA').save(f)
print('done')
