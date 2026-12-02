# Dungeon paintings, batch 1. Run from the repo root, then dev/tools/to_blp.py.
import sys, os; sys.path.insert(0, os.path.dirname(__file__))
z3 = open(os.path.join(os.path.dirname(__file__), 'wide_zones3.py')).read()
exec(z3[:z3.index("t, a = base('mulgore'")])
def fl_at(t, key, pts, w=26, h=48, tag='flame'):
    return [flame_flip(t, (x-w, y-h, x+w, y+6), 'art_%sW_%s_%d' % (key, tag, i)) for i, (x, y) in enumerate(pts)]
OUT = {}

t, a = base('ragefire', 'rfc')
lava_flip(t, a, 'art_rfcW_lava', rg(100, 350, 1300, 704), seed=4101, dirx=1, diry=0)
lava_flip(t, a, 'art_rfcW_falls', rg(340, 100, 1220, 600) & ~rg(100, 450, 1300, 704), seed=4102, dirx=0, diry=1)
mist_flip(a, 'art_rfcW_smoke', [(P(700, 0)[0], P(0, 200)[1], 600, 80), (P(480, 0)[0], P(0, 420)[1], 150, 60)], [0.5, 0.35, 0.3], 4103, 0.55)

t, a = base('wailing', 'wc')
falls_flip(t, a, 'art_wcW_falls', [bx(515, 230, 665, 450), bx(325, 445, 415, 505), bx(1005, 450, 1085, 565), bx(595, 500, 660, 550), bx(1115, 360, 1165, 395)], 4201, lmin=0.6)
water_flip(t, a, 'art_wcW_water', rg(250, 400, 1300, 704), [0.85, 1, 0.95], hue=(140, 220), sat=0.08, seed=4202, lum=0.3)
shafts_flip(a, 'art_wcW_shafts', [(P(540, 0)[0], P(0, 30)[1], 50, 520), (P(600, 0)[0], P(0, 30)[1], 34, 450), (P(480, 0)[0], P(0, 40)[1], 30, 400)], (0.3, 1), [0.85, 1, 0.75])
mist_flip(a, 'art_wcW_mist', [(P(600, 0)[0], P(0, 450)[1], 250, 50), (P(1050, 0)[0], P(0, 540)[1], 120, 40), (P(650, 0)[0], P(0, 180)[1], 150, 80)], [0.8, 1, 0.9], 4203, 0.65)

t, a = base('deadmines', 'dmn')
water_flip(t, a, 'art_dmnW_water', rg(420, 420, 1250, 704), [0.85, 0.95, 1], hue=(150, 240), sat=0.05, seed=4301, lum=0.2)
mist_flip(a, 'art_dmnW_haze', [(P(1150, 0)[0], P(0, 280)[1], 200, 100)], [0.85, 0.92, 1], 4302, 0.5)
OUT['dmn'] = fl_at(t, 'dmn', [P(195, 290), P(272, 270), P(1268, 358)], 16, 30)

t, a = base('shadowfang', 'sfk')
mist_flip(a, 'art_sfkW_fog', [(P(1000, 0)[0], P(0, 560)[1], 400, 90), (P(300, 0)[0], P(0, 300)[1], 250, 60), (P(1200, 0)[0], P(0, 300)[1], 200, 60), (P(700, 0)[0], P(0, 620)[1], 300, 50)], [0.75, 0.82, 0.95], 4401, 0.8)
mist_flip(a, 'art_sfkW_cloud', [(P(700, 0)[0], P(0, 120)[1], 700, 90)], [0.75, 0.8, 0.95], 4402, 0.45)

t, a = base('blackfathom', 'bfd')
water_flip(t, a, 'art_bfdW_water', rg(420, 370, 1300, 704), [0.85, 0.95, 1], hue=(150, 250), sat=0.04, seed=4501, lum=0.25)
mist_flip(a, 'art_bfdW_mist', [(P(400, 0)[0], P(0, 400)[1], 300, 50), (P(900, 0)[0], P(0, 360)[1], 350, 40)], [0.75, 0.85, 1], 4502, 0.7)
shafts_flip(a, 'art_bfdW_shafts', [(P(650, 0)[0], P(0, 110)[1], 40, 380), (P(1120, 0)[0], P(0, 130)[1], 34, 330)], (-0.15, 1), [0.75, 0.9, 1])

t, a = base('stockade', 'stk')
OUT['stk'] = fl_at(t, 'stk', [P(493, 290), P(913, 290), P(560, 338), P(847, 338)], 30, 52)
mist_flip(a, 'art_stkW_haze', [(P(703, 0)[0], P(0, 400)[1], 200, 120)], [1, 0.8, 0.55], 4601, 0.4)

t, a = base('gnomeregan', 'gn')
lava_flip(t, a, 'art_gnW_sludge', rg(100, 350, 1300, 704), rgb=(0.5, 1, 0.3), seed=4701, dirx=0, diry=1, hue=(70, 150), lum=0.45)
mist_flip(a, 'art_gnW_haze', [(P(700, 0)[0], P(0, 300)[1], 600, 120), (P(700, 0)[0], P(0, 600)[1], 600, 60)], [0.5, 1, 0.45], 4702, 0.5)

t, a = base('razorfenkraul', 'rfk')
shafts_flip(a, 'art_rfkW_shafts', [(P(700, 0)[0], P(0, 40)[1], 50, 500), (P(450, 0)[0], P(0, 40)[1], 36, 420), (P(1000, 0)[0], P(0, 40)[1], 36, 420)], (0.1, 1), [1, 0.85, 0.6])
dust_flip(a, 'art_rfkW_dust', P(0, 400)[1], P(0, 600)[1], [1, 0.8, 0.55], 4801, 0.45)
OUT['rfk'] = fl_at(t, 'rfk', [P(382, 535), P(810, 455)], 26, 40)

t, a = base('scarlet', 'sm')
cloud_flip(t, a, 'art_smW_clouds', P(0, 230)[1], 4901, rgb=(0.9, 0.92, 0.95), strength=0.45)
mist_flip(a, 'art_smW_fog', [(P(1080, 0)[0], P(0, 560)[1], 260, 50), (P(300, 0)[0], P(0, 560)[1], 220, 50)], [0.85, 0.85, 0.9], 4902, 0.6)

t, a = base('razorfendowns', 'rfd')
mist_flip(a, 'art_rfdW_mist', [(P(300, 0)[0], P(0, 480)[1], 300, 60), (P(1000, 0)[0], P(0, 460)[1], 300, 60), (P(700, 0)[0], P(0, 600)[1], 400, 50)], [0.8, 0.88, 0.9], 5001, 0.75)
cloud_flip(t, a, 'art_rfdW_clouds', P(0, 250)[1], 5002, rgb=(0.9, 0.92, 0.95), strength=0.4)
lava_flip(t, a, 'art_rfdW_glow', rg(250, 280, 1100, 450), rgb=(0.5, 1, 0.9), seed=5003, dirx=1, diry=0, hue=(150, 210), lum=0.4, sat=0.15)

t, a = base('uldaman', 'ul')
L_ = t.max(2); hh = hsv(t); hi = L_ - cv2.GaussianBlur(L_, (0, 0), 6)
rm = (rg(380, 50, 860, 420) & (hh[..., 0] > 190) & (hh[..., 0] < 250) & (hh[..., 1] > 0.25) & (L_ > 0.45)).astype(np.float32)
rS = small(cv2.GaussianBlur(cv2.dilate(rm, np.ones((3, 3), np.uint8)), (0, 0), 1.2) * a)
nzr = cv2.resize(pnoise(256, [(4, 1), (8, 0.5)], 5101), (C*2, C))
atlas2([np.array([0.55, 0.8, 1]) * (ss(roll2(nzr, 0, f*C/32), 0.4, 0.85) * rS)[..., None] for f in range(32)], 'art_ulW_runes')
shafts_flip(a, 'art_ulW_shafts', [(P(1150, 0)[0], P(0, 60)[1], 50, 500), (P(1080, 0)[0], P(0, 60)[1], 34, 420)], (-0.55, 1), [1, 0.9, 0.7])
dust_flip(a, 'art_ulW_dust', P(0, 380)[1], P(0, 650)[1], [1, 0.8, 0.6], 5102, 0.6)

t, a = base('zulfarrak', 'zf')
water_flip(t, a, 'art_zfW_pool', rg(560, 440, 1000, 600), [1, 1, 0.95], hue=(150, 230), sat=0.1, seed=5201, lum=0.35)
dust_flip(a, 'art_zfW_sand', P(0, 300)[1], P(0, 560)[1], [1, 0.88, 0.62], 5202, 0.55)

import glob
from PIL import Image
for f in glob.glob('media/art_*W_*.tga'):
    if not any(k in f for k in ['_mist', '_fog', '_smoke', '_cloud', '_dust', '_haze', '_shafts', '_sand']): continue
    im = Image.open(f)
    if im.size != (2048, 512): continue
    A = np.asarray(im.resize((1024, 256), Image.LANCZOS)).copy()
    for r in range(4): A[r*64:r*64+2] = 0; A[r*64+62:r*64+64] = 0
    for c in range(8): A[:, c*128:c*128+2] = 0; A[:, c*128+126:c*128+128] = 0
    Image.fromarray(A, 'RGBA').save(f)
print(OUT)
