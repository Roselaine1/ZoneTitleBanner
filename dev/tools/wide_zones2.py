# Wide zone paintings, batch 2: Silverpine, Alterac, Arathi, Western & Eastern Plaguelands, The Barrens.
# Run from the repo root:  python3 dev/tools/wide_zones2.py   (helpers live in wide_zones1.py's header)
import sys, os; sys.path.insert(0, os.path.dirname(__file__))
src = open(os.path.join(os.path.dirname(__file__), 'wide_zones1.py')).read().split('# ======================= Dun Morogh')[0]
exec(src)
def cloud_flip(t, a, path, ymax, seed, rgb=(1, 0.97, 0.92), strength=0.55):
    h = hsv(t); lum = t.max(2)
    c = ((yy < ymax) & (lum > 0.6) & (h[..., 1] < 0.4)).astype(np.float32)
    cS = small(cv2.GaussianBlur(cv2.dilate(c, np.ones((9, 9), np.uint8)), (0, 0), 10) * a)
    nz = cv2.resize(pnoise(256, [(2, 1), (4, 0.6), (8, 0.3)], seed), (C*2, C))
    atlas2([np.array(rgb) * (ss(roll2(nz, f*C*2/32), 0.45, 0.95) * cS * strength)[..., None] for f in range(32)], path)
def dust_flip(a, path, y0, y1, rgb, seed, strength=0.6):
    d = small(a * ss(yy, y0, y1)); nz = cv2.resize(pnoise(256, [(2, 1), (4, 0.6), (8, 0.3)], seed), (C*2, C))
    atlas2([np.array(rgb) * (ss(roll2(nz, f*C*2/32), 0.5, 0.95) * d * strength)[..., None] for f in range(32)], path)

# Silverpine: waves breaking on the rocks, fog creeping through the pines
t, a = base('silverpine', 'sp')
water_flip(t, a, 'art_spW_water', (xx < P(480, 0)[0]) & (yy > P(0, 345)[1]), [0.85, 0.9, 1], hue=(160, 250), sat=0.06, seed=1102, lum=0.25)
mist_flip(a, 'art_spW_fog', [(P(700, 0)[0], P(0, 560)[1], 520, 70), (P(1100, 0)[0], P(0, 480)[1], 380, 70), (P(880, 0)[0], P(0, 300)[1], 160, 80)], [0.75, 0.8, 0.88], 1103, 0.8)
# Alterac: two frozen waterfalls, drifting snow
t, a = base('alterac', 'am')
falls_flip(t, a, 'art_amW_falls', [(P(290, 0)[0], P(0, 305)[1], P(340, 0)[0], P(0, 400)[1]), (P(1040, 0)[0], P(0, 275)[1], P(1090, 0)[0], P(0, 360)[1])], 1201, lmin=0.6)
mist_flip(a, 'art_amW_mist', [(P(700, 0)[0], P(0, 280)[1], 400, 60), (P(1060, 0)[0], P(0, 370)[1], 120, 40), (P(320, 0)[0], P(0, 400)[1], 120, 40)], [0.9, 0.95, 1], 1202, 0.6)
# Arathi: clouds drift across the big sky, sunlight on the grass
t, a = base('arathi', 'ah')
cloud_flip(t, a, 'art_ahW_clouds', P(0, 300)[1], 1301)
dust_flip(a, 'art_ahW_breeze', P(0, 420)[1], P(0, 560)[1], [1, 0.95, 0.7], 1302, 0.35)
# Western Plaguelands: the plague clouds roll
t, a = base('westernplaguelands', 'wpl')
mist_flip(a, 'art_wplW_plague', [(P(300, 0)[0], P(0, 300)[1], 300, 60), (P(1150, 0)[0], P(0, 330)[1], 330, 80), (P(500, 0)[0], P(0, 470)[1], 450, 60), (P(1000, 0)[0], P(0, 520)[1], 400, 60)], [0.6, 0.85, 0.45], 1401, 0.8)
# Eastern Plaguelands: Stratholme burns, plague mist below, the necropolis glows
t, a = base('easternplaguelands', 'epl')
lava_flip(t, a, 'art_eplW_fire', (yy > P(0, 300)[1]) & (yy < P(0, 470)[1]), rgb=(1, 0.6, 0.2), seed=1501, dirx=0, diry=-1)
mist_flip(a, 'art_eplW_plague', [(P(350, 0)[0], P(0, 540)[1], 450, 70), (P(1050, 0)[0], P(0, 520)[1], 450, 70), (P(700, 0)[0], P(0, 620)[1], 450, 60)], [0.45, 1, 0.5], 1502, 0.8)
mist_flip(a, 'art_eplW_smoke', [(P(700, 0)[0], P(0, 330)[1], 600, 80)], [0.35, 0.3, 0.35], 1503, 0.6)
# The Barrens: heat haze and dust over the savanna, clouds slide by
t, a = base('barrens', 'br')
cloud_flip(t, a, 'art_brW_clouds', P(0, 260)[1], 1601, rgb=(1, 0.9, 0.75))
dust_flip(a, 'art_brW_dust', P(0, 400)[1], P(0, 600)[1], [1, 0.8, 0.55], 1602, 0.5)
print('done')
# soft layers (mist, fog, smoke, clouds, dust, shafts) of both batches are halved to 1024x256: nothing is lost at banner size
import glob
from PIL import Image
for f in glob.glob('media/art_*W_*.tga'):
    if not any(k in f for k in ['_mist', '_fog', '_smoke', '_cloud', '_dust', '_breeze', '_plague', '_shafts']): continue
    if not any('art_%sW_' % k in f for k in ['dm', 'lm', 'wt', 'wf', 'dw', 'stv', 'sos', 'sg', 'bs', 'tf', 'sp', 'am', 'ah', 'wpl', 'epl', 'br']): continue
    im = Image.open(f)
    if im.size != (2048, 512): continue
    A = np.asarray(im.resize((1024, 256), Image.LANCZOS)).copy()
    for r in range(4): A[r*64:r*64+2] = 0; A[r*64+62:r*64+64] = 0
    for c in range(8): A[:, c*128:c*128+2] = 0; A[:, c*128+126:c*128+128] = 0
    Image.fromarray(A, 'RGBA').save(f)
