# Dungeon and raid paintings, batch 2. Run from the repo root, then dev/tools/to_blp.py.
import sys, os; sys.path.insert(0, os.path.dirname(__file__))
z3 = open(os.path.join(os.path.dirname(__file__), 'wide_zones3.py')).read()
exec(z3[:z3.index("t, a = base('mulgore'")])
def fl_at(t, key, pts, w=26, h=48):
    return [flame_flip(t, (x-w, y-h, x+w, y+6), 'art_%sW_flame_%d' % (key, i)) for i, (x, y) in enumerate(pts)]
OUT = {}

t, a = base('maraudon', 'mar')
falls_flip(t, a, 'art_marW_falls', [bx(385, 205, 475, 425), bx(1005, 380, 1065, 455), bx(895, 515, 995, 595), bx(535, 515, 690, 575), bx(1005, 270, 1065, 315), bx(180, 455, 220, 545), bx(560, 365, 630, 420)], 5301, lmin=0.55)
water_flip(t, a, 'art_marW_water', rg(400, 400, 1250, 704), [0.85, 1, 0.9], hue=(110, 200), sat=0.08, seed=5302, lum=0.3)
shafts_flip(a, 'art_marW_shafts', [(P(450, 0)[0], P(0, 40)[1], 50, 450), (P(520, 0)[0], P(0, 40)[1], 34, 380)], (0.35, 1), [0.85, 0.6, 1])
mist_flip(a, 'art_marW_mist', [(P(450, 0)[0], P(0, 420)[1], 150, 50), (P(950, 0)[0], P(0, 560)[1], 150, 50), (P(600, 0)[0], P(0, 560)[1], 150, 40)], [0.85, 0.75, 1], 5303, 0.65)

t, a = base('sunkentemple', 'st2')
water_flip(t, a, 'art_st2W_water', rg(150, 380, 1300, 704), [0.8, 0.9, 0.8], hue=(40, 200), sat=0.04, seed=5401, lum=0.25)
mist_flip(a, 'art_st2W_mist', [(P(350, 0)[0], P(0, 400)[1], 330, 60), (P(1050, 0)[0], P(0, 400)[1], 330, 60), (P(700, 0)[0], P(0, 520)[1], 400, 50)], [0.75, 0.85, 0.75], 5402, 0.75)

t, a = base('brd', 'brd')
lava_flip(t, a, 'art_brdW_lava', rg(100, 330, 1300, 704), seed=5501, dirx=0, diry=1)

t, a = base('diremaul', 'dir')
mist_flip(a, 'art_dirW_mist', [(P(350, 0)[0], P(0, 420)[1], 300, 50), (P(1150, 0)[0], P(0, 420)[1], 250, 60), (P(800, 0)[0], P(0, 380)[1], 300, 40)], [0.8, 0.82, 0.95], 5601, 0.7)
OUT['dir'] = fl_at(t, 'dir', [P(268, 518), P(464, 490), P(697, 578)])

t, a = base('brs', 'brs')
lava_flip(t, a, 'art_brsW_lava', rg(100, 120, 1300, 704) & ~rg(100, 0, 1300, 280), seed=5701, dirx=0, diry=1)
mist_flip(a, 'art_brsW_smoke', [(P(700, 0)[0], P(0, 120)[1], 700, 110), (P(250, 0)[0], P(0, 280)[1], 150, 80), (P(1100, 0)[0], P(0, 280)[1], 150, 80)], [0.45, 0.3, 0.25], 5702, 0.6)

t, a = base('stratholme', 'sth')
lava_flip(t, a, 'art_sthW_fire', rg(100, 120, 1300, 600), seed=5801, dirx=0, diry=-1, lum=0.7)
mist_flip(a, 'art_sthW_plague', [(P(300, 0)[0], P(0, 560)[1], 300, 60), (P(1100, 0)[0], P(0, 450)[1], 250, 70), (P(700, 0)[0], P(0, 640)[1], 400, 40)], [0.5, 1, 0.45], 5802, 0.75)
mist_flip(a, 'art_sthW_smoke', [(P(700, 0)[0], P(0, 120)[1], 700, 100)], [0.3, 0.25, 0.3], 5803, 0.6)

t, a = base('scholomance', 'sch')
water_flip(t, a, 'art_schW_water', rg(100, 370, 1300, 704), [0.85, 0.95, 0.8], hue=(40, 220), sat=0.03, seed=5901, lum=0.3)
mist_flip(a, 'art_schW_mist', [(P(250, 0)[0], P(0, 330)[1], 250, 60), (P(1100, 0)[0], P(0, 420)[1], 300, 60), (P(700, 0)[0], P(0, 480)[1], 300, 40)], [0.6, 0.95, 0.5], 5902, 0.75)
cloud_flip(t, a, 'art_schW_clouds', P(0, 230)[1], 5903, rgb=(0.85, 0.9, 0.7), strength=0.4)

t, a = base('moltencore', 'mc')
lava_flip(t, a, 'art_mcW_lava', rg(80, 200, 1320, 704), seed=6001, dirx=1, diry=0)
lava_flip(t, a, 'art_mcW_falls', rg(80, 200, 1320, 600), seed=6002, dirx=0, diry=1, lum=0.8)

t, a = base('onyxia', 'ony')
lava_flip(t, a, 'art_onyW_lava', rg(80, 100, 1320, 704), seed=6101, dirx=1, diry=0, lum=0.55)
mist_flip(a, 'art_onyW_smoke', [(P(700, 0)[0], P(0, 200)[1], 600, 100), (P(250, 0)[0], P(0, 100)[1], 200, 80), (P(1200, 0)[0], P(0, 120)[1], 200, 80)], [0.5, 0.35, 0.3], 6102, 0.6)

t, a = base('bwl', 'bwl')
lava_flip(t, a, 'art_bwlW_vats', rg(150, 200, 1300, 600), rgb=(0.55, 1, 0.35), seed=6201, dirx=0, diry=-1, hue=(70, 160), lum=0.5)
lava_flip(t, a, 'art_bwlW_grates', rg(700, 420, 1000, 704), seed=6202, dirx=0, diry=1, lum=0.45, sat=0.5)
mist_flip(a, 'art_bwlW_fumes', [(P(380, 0)[0], P(0, 360)[1], 120, 60), (P(720, 0)[0], P(0, 340)[1], 140, 60), (P(950, 0)[0], P(0, 400)[1], 160, 60), (P(1100, 0)[0], P(0, 500)[1], 150, 60)], [0.55, 1, 0.45], 6203, 0.6)

t, a = base('zulgurub', 'zg')
falls_flip(t, a, 'art_zgW_falls', [bx(760, 500, 880, 640)], 6301, lmin=0.55)
mist_flip(a, 'art_zgW_mist', [(P(800, 0)[0], P(0, 590)[1], 150, 40), (P(1000, 0)[0], P(0, 420)[1], 250, 40), (P(400, 0)[0], P(0, 560)[1], 200, 40)], [1, 0.9, 0.85], 6303, 0.6)
OUT['zg'] = fl_at(t, 'zg', [P(240, 528), P(425, 512)], 24, 44)

import glob
from PIL import Image
for f in glob.glob('media/art_*W_*.tga'):
    if not any(k in f for k in ['_mist', '_fog', '_smoke', '_cloud', '_dust', '_haze', '_shafts', '_sand', '_plague', '_fumes']): continue
    im = Image.open(f)
    if im.size != (2048, 512): continue
    A = np.asarray(im.resize((1024, 256), Image.LANCZOS)).copy()
    for r in range(4): A[r*64:r*64+2] = 0; A[r*64+62:r*64+64] = 0
    for c in range(8): A[:, c*128:c*128+2] = 0; A[:, c*128+126:c*128+128] = 0
    Image.fromarray(A, 'RGBA').save(f)
print(OUT)
