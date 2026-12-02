# Dungeon and raid paintings, batch 3 (AQ, Naxxramas and the Forever dungeons). Run from the repo root, then to_blp.py.
import sys, os; sys.path.insert(0, os.path.dirname(__file__))
z3 = open(os.path.join(os.path.dirname(__file__), 'wide_zones3.py')).read()
exec(z3[:z3.index("t, a = base('mulgore'")])
def fl_at(t, key, pts, w=26, h=48):
    return [flame_flip(t, (x-w, y-h, x+w, y+6), 'art_%sW_flame_%d' % (key, i)) for i, (x, y) in enumerate(pts)]
def runes(t, a, path, region, hue, rgb, seed, sat=0.25, lum=0.45, dy=0, dx=1):
    L_ = t.max(2); hh = hsv(t)
    rm = (region & (hh[..., 0] > hue[0]) & (hh[..., 0] < hue[1]) & (hh[..., 1] > sat) & (L_ > lum)).astype(np.float32)
    rS = small(cv2.GaussianBlur(cv2.dilate(rm, np.ones((3, 3), np.uint8)), (0, 0), 1.2) * a)
    nzr = cv2.resize(pnoise(256, [(4, 1), (8, 0.5)], seed), (C*2, C))
    atlas2([np.array(rgb) * (ss(roll2(nzr, dx*f*C*2/32, dy*f*C/32), 0.4, 0.85) * rS)[..., None] for f in range(32)], path)
OUT = {}

t, a = base('ruinsaq', 'raq')
dust_flip(a, 'art_raqW_sand', P(0, 300)[1], P(0, 560)[1], [1, 0.85, 0.6], 6401, 0.6)
mist_flip(a, 'art_raqW_storm', [(P(450, 0)[0], P(0, 250)[1], 350, 60), (P(1150, 0)[0], P(0, 330)[1], 250, 60)], [1, 0.85, 0.65], 6402, 0.55)
t, a = base('templeaq', 'taq')
dust_flip(a, 'art_taqW_sand', P(0, 350)[1], P(0, 600)[1], [1, 0.85, 0.6], 6501, 0.55)
mist_flip(a, 'art_taqW_storm', [(P(400, 0)[0], P(0, 200)[1], 300, 70), (P(1100, 0)[0], P(0, 220)[1], 300, 60), (P(900, 0)[0], P(0, 430)[1], 150, 50)], [1, 0.85, 0.65], 6502, 0.55)
t, a = base('naxxramas', 'nax')
lava_flip(t, a, 'art_naxW_drip', rg(500, 60, 920, 380), rgb=(0.45, 1, 0.4), seed=6601, dirx=0, diry=1, hue=(80, 160), lum=0.45, sat=0.3)
mist_flip(a, 'art_naxW_mist', [(P(350, 0)[0], P(0, 520)[1], 400, 70), (P(1050, 0)[0], P(0, 520)[1], 400, 70), (P(700, 0)[0], P(0, 600)[1], 400, 60)], [0.45, 1, 0.5], 6602, 0.8)
mist_flip(a, 'art_naxW_cloud', [(P(700, 0)[0], P(0, 130)[1], 700, 100)], [0.6, 0.5, 0.75], 6603, 0.45)
t, a = base('hallofthanes', 'hot')
water_flip(t, a, 'art_hotW_pool', rg(420, 440, 990, 704), [1, 0.85, 0.6], hue=(0, 360), sat=0.0, seed=6701, lum=0.35)
t, a = base('lordaeron', 'rol')
mist_flip(a, 'art_rolW_fog', [(P(300, 0)[0], P(0, 540)[1], 300, 50), (P(1100, 0)[0], P(0, 530)[1], 300, 50), (P(700, 0)[0], P(0, 470)[1], 300, 40)], [0.6, 0.9, 0.65], 6801, 0.75)
shafts_flip(a, 'art_rolW_shafts', [(P(705, 0)[0], P(0, 60)[1], 60, 480), (P(650, 0)[0], P(0, 60)[1], 36, 400), (P(760, 0)[0], P(0, 60)[1], 36, 400)], (0, 1), [0.9, 0.92, 0.95])
t, a = base('excavation', 'exc')
rain_flip(a, 'art_excW_rain', 6901, strength=0.4)
mist_flip(a, 'art_excW_mist', [(P(700, 0)[0], P(0, 230)[1], 600, 50)], [0.85, 0.9, 0.9], 6904, 0.65)
t, a = base('drowned', 'drc')
falls_flip(t, a, 'art_drcW_falls', [bx(380, 200, 1200, 600)], 7001, lmin=0.65)
water_flip(t, a, 'art_drcW_sea', rg(100, 250, 1300, 704), [0.9, 1, 1], hue=(140, 220), sat=0.08, seed=7002, lum=0.35)
shafts_flip(a, 'art_drcW_shafts', [(P(420, 0)[0], P(0, 110)[1], 50, 500), (P(480, 0)[0], P(0, 110)[1], 34, 420)], (0.45, 1), [1, 0.95, 0.75])
t, a = base('kroldok', 'krd')
water_flip(t, a, 'art_krdW_river', rg(100, 180, 400, 420), [0.95, 1, 1], hue=(-1, 361), sat=-1, seed=7101, flow=1, lum=0.55)
t, a = base('alcaz', 'alc')
rain_flip(a, 'art_alcW_rain', 7201, strength=0.45)
falls_flip(t, a, 'art_alcW_surf', [bx(300, 330, 1300, 704)], 7202, lmin=0.65)
water_flip(t, a, 'art_alcW_sea', rg(100, 280, 1300, 704), [0.85, 0.9, 0.95], hue=(150, 260), sat=0.02, seed=7203, lum=0.3)
t, a = base('blackmaw', 'bmh')
OUT['bmh'] = fl_at(t, 'bmh', [P(727, 530), P(843, 533)], 24, 42)
t, a = base('shapers', 'shp')
runes(t, a, 'art_shpW_runes', rg(100, 50, 1300, 704), (180, 240), [0.55, 0.85, 1], 7401, sat=0.25, lum=0.55, dy=-1, dx=0)
mist_flip(a, 'art_shpW_steam', [(P(350, 0)[0], P(0, 330)[1], 200, 60), (P(1100, 0)[0], P(0, 260)[1], 200, 60), (P(800, 0)[0], P(0, 620)[1], 300, 50)], [1, 1, 1], 7402, 0.6)
t, a = base('barrow', 'bar')
water_flip(t, a, 'art_barW_water', rg(400, 400, 1100, 704), [0.7, 0.95, 1], hue=(160, 230), sat=0.1, seed=7501, lum=0.3)
shafts_flip(a, 'art_barW_shafts', [(P(705, 0)[0], P(0, 0)[1], 60, 520), (P(650, 0)[0], P(0, 0)[1], 36, 430), (P(760, 0)[0], P(0, 0)[1], 36, 430)], (0, 1), [0.75, 0.95, 1])

import glob
from PIL import Image
for f in glob.glob('media/art_*W_*.tga'):
    if not any(k in f for k in ['_mist', '_fog', '_smoke', '_cloud', '_dust', '_haze', '_shafts', '_sand', '_storm', '_steam']): continue
    im = Image.open(f)
    if im.size != (2048, 512): continue
    A = np.asarray(im.resize((1024, 256), Image.LANCZOS)).copy()
    for r in range(4): A[r*64:r*64+2] = 0; A[r*64+62:r*64+64] = 0
    for c in range(8): A[:, c*128:c*128+2] = 0; A[:, c*128+126:c*128+128] = 0
    Image.fromarray(A, 'RGBA').save(f)
print(OUT)
