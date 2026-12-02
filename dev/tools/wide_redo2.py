# Desolace redone (cropped out of its painted vignette). Run from the repo root, then to_blp.py.
import sys, os; sys.path.insert(0, os.path.dirname(__file__))
z3 = open(os.path.join(os.path.dirname(__file__), 'wide_zones3.py')).read()
exec(z3[:z3.index("t, a = base('mulgore'")])
t, a = base('desolace', 'ds')
cloud_flip(t, a, 'art_dsW_clouds', 330, 8201, rgb=(0.95, 0.93, 0.97), strength=0.45)
dust_flip(a, 'art_dsW_dust', 420, 760, [0.9, 0.88, 0.84], 8202, 0.55)
from PIL import Image
for n in ['dsW_clouds', 'dsW_dust']:
    f = 'media/art_%s.tga' % n; im = Image.open(f)
    A = np.asarray(im.resize((1024, 256), Image.LANCZOS)).copy()
    for r in range(4): A[r*64:r*64+2] = 0; A[r*64+62:r*64+64] = 0
    for c in range(8): A[:, c*128:c*128+2] = 0; A[:, c*128+126:c*128+128] = 0
    Image.fromarray(A, 'RGBA').save(f)
print('done')
