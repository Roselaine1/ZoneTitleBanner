# Wide towns, inns, Caverns of Time, Hyjal Summit (cropped out of their painted frames).
# Coordinates here are straight 2048x1024. Run from the repo root, then dev/tools/to_blp.py.
import sys, os; sys.path.insert(0, os.path.dirname(__file__))
z3 = open(os.path.join(os.path.dirname(__file__), 'wide_zones3.py')).read()
exec(z3[:z3.index("t, a = base('mulgore'")])
def R(x0, y0, x1, y1): return (xx >= x0) & (xx < x1) & (yy >= y0) & (yy < y1)

t, a = base('allitown', 'at')
mist_flip(a, 'art_atW_haze', [(1024, 120, 800, 90)], [1, 0.9, 0.7], 8301, 0.45)
t, a = base('hordetown', 'ht')
F_HT = [flame_flip(t, (1000, 540, 1104, 690), 'art_htW_flame_0')]
t, a = base('nelftown', 'nt')
water_flip(t, a, 'art_ntW_well', R(780, 720, 1110, 860), [0.75, 0.9, 1], hue=(160, 260), sat=0.05, seed=8401, lum=0.45)
mist_flip(a, 'art_ntW_mist', [(1000, 760, 400, 60), (400, 700, 300, 50), (1700, 700, 300, 50)], [0.7, 0.75, 1], 8402, 0.6)
t, a = base('allinn', 'ai')
F_AI = [flame_flip(t, (570, 540, 700, 680), 'art_aiW_flame_0')]
t, a = base('hordeinn', 'hi')
F_HI = [flame_flip(t, (985, 680, 1130, 820), 'art_hiW_flame_0')]
shafts_flip(a, 'art_hiW_shafts', [(1040, 40, 80, 560), (980, 40, 40, 480), (1100, 40, 40, 480)], (0, 1), [1, 0.9, 0.75])
t, a = base('caverns', 'cot')
lava_flip(t, a, 'art_cotW_sand', R(150, 0, 1900, 1024), rgb=(1, 0.85, 0.45), seed=8501, dirx=0, diry=-1, hue=(25, 65), lum=0.72, sat=0.2)
t, a = base('hyjalsummit', 'hs')
mist_flip(a, 'art_hsW_mist', [(300, 700, 350, 80), (1800, 650, 250, 70), (1024, 900, 600, 60)], [0.7, 0.72, 0.95], 8602, 0.65)

from PIL import Image
for n in ['atW_haze', 'ntW_mist', 'hiW_shafts', 'hsW_mist']:
    f = 'media/art_%s.tga' % n; im = Image.open(f)
    A = np.asarray(im.resize((1024, 256), Image.LANCZOS)).copy()
    for r in range(4): A[r*64:r*64+2] = 0; A[r*64+62:r*64+64] = 0
    for c in range(8): A[:, c*128:c*128+2] = 0; A[:, c*128+126:c*128+128] = 0
    Image.fromarray(A, 'RGBA').save(f)
print('done')
