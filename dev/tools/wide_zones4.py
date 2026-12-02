# Wide zone paintings, batch 4 (Forever zones): the Riverglades, Shen'dralas, Zephras Isle.
# Run from the repo root, then dev/tools/to_blp.py:   python3 dev/tools/wide_zones4.py
import sys, os; sys.path.insert(0, os.path.dirname(__file__))
z3 = open(os.path.join(os.path.dirname(__file__), 'wide_zones3.py')).read()
exec(z3[:z3.index("t, a = base('mulgore'")])

t, a = base('riverglades', 'rg')
water_flip(t, a, 'art_rgW_water', rg(150, 290, 1300, 704), [0.95, 1, 1], hue=(170, 250), sat=0.1, seed=3301, flow=0, lum=0.3)
cloud_flip(t, a, 'art_rgW_clouds', P(0, 190)[1], 3302)

t, a = base('shendralas', 'shd')
water_flip(t, a, 'art_shdW_water', rg(430, 370, 1300, 704), [0.85, 0.85, 1], hue=(150, 300), sat=0.04, seed=3401, lum=0.25)
mist_flip(a, 'art_shdW_mist', [(P(350, 0)[0], P(0, 420)[1], 300, 60), (P(800, 0)[0], P(0, 400)[1], 450, 50), (P(1200, 0)[0], P(0, 380)[1], 200, 50)], [0.8, 0.82, 0.95], 3402, 0.75)
FL_SHD = [flame_flip(t, (x-26, y-48, x+26, y+6), 'art_shdW_flame_%d' % i) for i, (x, y) in enumerate([P(268, 515), P(464, 488), P(697, 553)])]

t, a = base('zephras', 'zi')
cloud_flip(t, a, 'art_ziW_clouds', 1024, 3501, rgb=(1, 0.95, 0.88), strength=0.5)
mist_flip(a, 'art_ziW_wind', [(P(400, 0)[0], P(0, 330)[1], 250, 40), (P(700, 0)[0], P(0, 470)[1], 350, 40), (P(1050, 0)[0], P(0, 300)[1], 200, 40), (P(980, 0)[0], P(0, 500)[1], 200, 35)], [1, 1, 1], 3502, 0.6)

# soft layers halved like the other batches
from PIL import Image
for n in ['rgW_clouds', 'shdW_mist', 'ziW_clouds', 'ziW_wind']:
    f = 'media/art_%s.tga' % n; im = Image.open(f)
    A = np.asarray(im.resize((1024, 256), Image.LANCZOS)).copy()
    for r in range(4): A[r*64:r*64+2] = 0; A[r*64+62:r*64+64] = 0
    for c in range(8): A[:, c*128:c*128+2] = 0; A[:, c*128+126:c*128+128] = 0
    Image.fromarray(A, 'RGBA').save(f)
print('SHD', FL_SHD)
