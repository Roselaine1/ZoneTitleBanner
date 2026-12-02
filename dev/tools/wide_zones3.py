# Wide zone paintings, batch 3: the rest of Kalimdor and the four ports.
# Run from the repo root after wide_zones1.py's helpers:  python3 dev/tools/wide_zones3.py
import sys, os; sys.path.insert(0, os.path.dirname(__file__))
exec(open(os.path.join(os.path.dirname(__file__), 'wide_zones1.py')).read().split('# ======================= Dun Morogh')[0])
z2 = open(os.path.join(os.path.dirname(__file__), 'wide_zones2.py')).read()
exec(z2[z2.index('def cloud_flip'):z2.index('# Silverpine')])
def aurora_flip(a, path, ymax, rgb=(0.35, 1, 0.75)):
    k = C / 1024; ys_, xs_ = np.mgrid[0:C, 0:C*2].astype(np.float32)
    sky = small(a * (1 - ss(yy, ymax - 120, ymax)))
    fr = []
    for f in range(32):
        u = 2*np.pi*f/32; band = 0
        for (yc, amp, frq, n_, ph, w) in [(20, 4, 3, 1, 0.0, 5), (28, 3, 4, 2, 1.7, 4), (15, 3, 5, 1, 3.1, 3)]:
            ycur = yc + amp*np.sin(xs_/(C*2)*2*np.pi*frq/2 + u*n_ + ph); dyy = ys_ - ycur
            band = band + np.exp(-np.maximum(dyy, 0)/(w*2.2))*np.exp(-np.maximum(-dyy, 0)/(w*0.5))*(0.6+0.4*np.sin(xs_*0.7+u*n_*2+ph)**2)
        v = np.clip(band*0.5, 0, 1)*sky
        fr.append(np.array(rgb)*v[..., None])
    atlas2(fr, path)
def rg(x0, y0, x1, y1): return (xx >= P(x0, 0)[0]) & (xx < P(x1, 0)[0]) & (yy >= P(0, y0)[1]) & (yy < P(0, y1)[1])
def bx(x0, y0, x1, y1): return (P(x0, 0)[0], P(0, y0)[1], P(x1, 0)[0], P(0, y1)[1])
ALL = yy >= 0

t, a = base('mulgore', 'mg')
water_flip(t, a, 'art_mgW_water', rg(150, 390, 1100, 704), [0.95, 1, 1], hue=(170, 240), sat=0.12, seed=1701, flow=0)
cloud_flip(t, a, 'art_mgW_clouds', P(0, 260)[1], 1702)
mist_flip(a, 'art_mgW_mist', [(P(700, 0)[0], P(0, 280)[1], 300, 40), (P(1050, 0)[0], P(0, 250)[1], 200, 40)], [1, 1, 1], 1703, 0.5)

t, a = base('stonetalon', 'st')
falls_flip(t, a, 'art_stW_falls', [bx(400, 325, 485, 505)], 1801, lmin=0.6)
water_flip(t, a, 'art_stW_water', rg(410, 490, 600, 704), [0.9, 0.97, 1], hue=(160, 240), sat=0.05, seed=1802, flow=1, lum=0.35)
mist_flip(a, 'art_stW_mist', [(P(470, 0)[0], P(0, 500)[1], 120, 40), (P(700, 0)[0], P(0, 300)[1], 400, 60), (P(1100, 0)[0], P(0, 230)[1], 300, 60), (P(380, 0)[0], P(0, 250)[1], 250, 50)], [0.92, 0.95, 0.95], 1803, 0.65)

t, a = base('thousandneedles', 'tn')
dust_flip(a, 'art_tnW_dust', P(0, 420)[1], P(0, 560)[1], [1, 0.82, 0.6], 1901, 0.5)
mist_flip(a, 'art_tnW_haze', [(P(760, 0)[0], P(0, 520)[1], 170, 120)], [1, 0.9, 0.8], 1902, 0.7)

t, a = base('desolace', 'ds')
dust_flip(a, 'art_dsW_dust', P(0, 320)[1], P(0, 480)[1], [0.9, 0.87, 0.82], 2001, 0.55)
cloud_flip(t, a, 'art_dsW_clouds', P(0, 230)[1], 2002, rgb=(0.95, 0.92, 0.95), strength=0.45)

t, a = base('dustwallow', 'dsw')
water_flip(t, a, 'art_dswW_water', rg(150, 300, 1300, 704), [0.85, 0.92, 0.92], hue=(60, 230), sat=0.05, seed=2101, lum=0.3)
rain_flip(a, 'art_dswW_rain', 2102, strength=0.4)
mist_flip(a, 'art_dswW_mist', [(P(350, 0)[0], P(0, 430)[1], 330, 60), (P(800, 0)[0], P(0, 350)[1], 400, 50), (P(1050, 0)[0], P(0, 390)[1], 200, 40)], [0.85, 0.9, 0.9], 2103, 0.75)

t, a = base('ungoro', 'ug')
falls_flip(t, a, 'art_ugW_falls', [bx(1110, 360, 1175, 470), bx(1035, 480, 1090, 545), bx(310, 495, 360, 570), bx(755, 570, 800, 640), bx(540, 500, 580, 545)], 2201, lmin=0.6)
water_flip(t, a, 'art_ugW_water', rg(350, 400, 1200, 680), [0.85, 1, 0.95], hue=(150, 210), sat=0.12, seed=2202, lum=0.3)
lava_flip(t, a, 'art_ugW_lava', rg(760, 120, 900, 260), seed=2203, dirx=0, diry=1)
mist_flip(a, 'art_ugW_steam', [(P(450, 0)[0], P(0, 400)[1], 60, 60), (P(590, 0)[0], P(0, 470)[1], 60, 60), (P(770, 0)[0], P(0, 480)[1], 60, 60), (P(890, 0)[0], P(0, 440)[1], 60, 60), (P(1150, 0)[0], P(0, 400)[1], 70, 60), (P(720, 0)[0], P(0, 250)[1], 300, 40)], [1, 1, 1], 2204, 0.75)

t, a = base('felwood', 'fw')
lava_flip(t, a, 'art_fwW_fel', rg(100, 300, 1300, 704), rgb=(0.5, 1, 0.25), seed=2301, dirx=1, diry=0, hue=(70, 150), lum=0.5)
mist_flip(a, 'art_fwW_mist', [(P(350, 0)[0], P(0, 500)[1], 330, 60), (P(1050, 0)[0], P(0, 520)[1], 330, 60), (P(700, 0)[0], P(0, 380)[1], 400, 50)], [0.55, 0.95, 0.45], 2302, 0.75)

t, a = base('winterspring', 'ws')
aurora_flip(a, 'art_wsW_aurora', P(0, 230)[1])
water_flip(t, a, 'art_wsW_ice', rg(380, 420, 1150, 610), [0.75, 0.9, 1], hue=(170, 250), sat=0.1, seed=2401, lum=0.3)
mist_flip(a, 'art_wsW_mist', [(P(700, 0)[0], P(0, 400)[1], 500, 40)], [0.85, 0.9, 1], 2402, 0.5)

t, a = base('azshara', 'az')
water_flip(t, a, 'art_azW_sea', rg(450, 260, 1300, 704), [0.9, 1, 1], hue=(150, 230), sat=0.05, seed=2501, lum=0.35)
falls_flip(t, a, 'art_azW_surf', [bx(500, 400, 950, 640)], 2502, lmin=0.75)
shafts_flip(a, 'art_azW_shafts', [(P(1150, 0)[0], P(0, 240)[1], 40, 450), (P(1150, 0)[0] - 60, P(0, 240)[1], 26, 380)], (-0.6, 0.8), [1, 0.75, 0.45])

t, a = base('silithus', 'si')
dust_flip(a, 'art_siW_sand', P(0, 280)[1], P(0, 460)[1], [1, 0.85, 0.6], 2601, 0.65)
mist_flip(a, 'art_siW_storm', [(P(450, 0)[0], P(0, 220)[1], 400, 60), (P(1050, 0)[0], P(0, 300)[1], 300, 60)], [1, 0.85, 0.65], 2602, 0.55)

t, a = base('darkspear', 'dk')
water_flip(t, a, 'art_dkW_sea', rg(250, 230, 1300, 704), [0.95, 1, 1], hue=(150, 230), sat=0.05, seed=2701, lum=0.4)
FL_DK = [flame_flip(t, (x-26, y-48, x+26, y+6), 'art_dkW_flame_%d' % i) for i, (x, y) in enumerate([P(320, 482), P(468, 582), P(962, 585)])]

t, a = base('bootybay', 'bb')
water_flip(t, a, 'art_bbW_water', rg(250, 300, 1150, 704), [0.95, 1, 1], hue=(150, 220), sat=0.15, seed=2801, lum=0.35)
mist_flip(a, 'art_bbW_haze', [(P(1000, 0)[0], P(0, 230)[1], 300, 40)], [1, 0.9, 0.75], 2802, 0.5)

t, a = base('ratchet', 'rt')
water_flip(t, a, 'art_rtW_sea', rg(600, 230, 1300, 704), [0.95, 1, 1], hue=(150, 220), sat=0.15, seed=2901, lum=0.35)
cloud_flip(t, a, 'art_rtW_clouds', P(0, 200)[1], 2902)

t, a = base('menethil', 'mh')
water_flip(t, a, 'art_mhW_water', rg(250, 260, 1250, 704), [0.92, 0.95, 1], hue=(170, 260), sat=0.03, seed=3001, lum=0.35)
mist_flip(a, 'art_mhW_mist', [(P(1100, 0)[0], P(0, 420)[1], 200, 60), (P(700, 0)[0], P(0, 500)[1], 400, 50)], [0.9, 0.92, 0.95], 3002, 0.6)

t, a = base('theramore', 'th')
water_flip(t, a, 'art_thW_water', rg(100, 250, 1300, 704), [0.92, 0.95, 1], hue=(170, 260), sat=0.05, seed=3101, lum=0.35)
mist_flip(a, 'art_thW_mist', [(P(220, 0)[0], P(0, 450)[1], 200, 60), (P(1200, 0)[0], P(0, 450)[1], 150, 60), (P(400, 0)[0], P(0, 650)[1], 300, 50)], [0.9, 0.93, 0.97], 3102, 0.65)
shafts_flip(a, 'art_thW_shafts', [(P(1100, 0)[0], P(0, 100)[1], 40, 500), (P(1170, 0)[0], P(0, 110)[1], 28, 420)], (-0.35, 1), [1, 0.97, 0.85])

t, a = base('hyjal', 'hj')
falls_flip(t, a, 'art_hjW_falls', [bx(235, 420, 300, 470), bx(315, 480, 400, 545), bx(410, 575, 545, 645)], 3201, lmin=0.6)
water_flip(t, a, 'art_hjW_water', rg(230, 430, 760, 704), [0.8, 0.85, 1], hue=(180, 280), sat=0.06, seed=3202, flow=1, lum=0.3)
mist_flip(a, 'art_hjW_mist', [(P(650, 0)[0], P(0, 390)[1], 350, 45), (P(900, 0)[0], P(0, 400)[1], 200, 40)], [0.75, 0.75, 1], 3204, 0.6)

# soft layers halved like batches 1-2
import glob
from PIL import Image
for f in glob.glob('media/art_*W_*.tga'):
    if not any(k in f for k in ['_mist', '_fog', '_smoke', '_cloud', '_dust', '_breeze', '_plague', '_shafts', '_haze', '_steam', '_storm', '_sand']): continue
    im = Image.open(f)
    if im.size != (2048, 512): continue
    A = np.asarray(im.resize((1024, 256), Image.LANCZOS)).copy()
    for r in range(4): A[r*64:r*64+2] = 0; A[r*64+62:r*64+64] = 0
    for c in range(8): A[:, c*128:c*128+2] = 0; A[:, c*128+126:c*128+128] = 0
    Image.fromarray(A, 'RGBA').save(f)
print('DK', FL_DK)
print('done')
