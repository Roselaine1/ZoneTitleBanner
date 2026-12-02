# Wide zone paintings, batch 1 (Eastern Kingdoms): Dun Morogh, Loch Modan, Wetlands, Westfall, Duskwood,
# Stranglethorn, Swamp of Sorrows, Searing Gorge, Burning Steppes, Tirisfal.
# Sources: dev/art-src/wide_<zone>.png (2048x1024). Writes media/art_<key>W_*.tga straight into the repo.
# Run from the repo root:  python3 dev/tools/wide_zones1.py
import sys, os; sys.path.insert(0, os.path.dirname(__file__))
import scene_common as SCm
from scene_common import *
SCm.M = 'media/'
SRC = 'dev/art-src/wide_%s.png'
C = 128                                   # flip cells are 256x128 (atlas 2048x512)
yy, xx = np.mgrid[0:1024, 0:2048].astype(np.float32)
S = 2048 / 1408                           # coordinates below were read off the 1408-wide originals

def P(x, y): return int(round(x * S)), int(round(y * S))
def roll2(img, dx, dy=0): return np.roll(np.roll(img, int(round(dx)), axis=1), int(round(dy)), axis=0)
def clear_cells(A, ch, cw, b=2):
    for r in range(A.shape[0] // ch):
        A[r*ch:r*ch+b] = 0; A[(r+1)*ch-b:(r+1)*ch] = 0
    for c in range(A.shape[1] // cw):
        A[:, c*cw:c*cw+b] = 0; A[:, (c+1)*cw-b:(c+1)*cw] = 0
    return A
def atlas2(frames, path):
    ch, cw = frames[0].shape[:2]; A = np.zeros((4*ch, 8*cw, 3), np.float32)
    for f, fr in enumerate(frames):
        r, c = divmod(f, 8); A[r*ch:(r+1)*ch, c*cw:(c+1)*cw] = fr
    save_add(clear_cells(A, ch, cw), path)
def small(m): return cv2.resize(m.astype(np.float32), (C*2, C), interpolation=cv2.INTER_AREA)
def edge_fade():
    return ss(yy, 0, 170) * ss(1023 - yy, 0, 190) * ss(xx, 0, 120) * ss(2047 - xx, 0, 120)
EF = edge_fade()
def base(n, key, t=None):
    if t is None: t = load(SRC % n)
    a = base_alpha(t) * EF
    a[:2] = 0; a[-2:] = 0; a[:, :2] = 0; a[:, -2:] = 0
    save_rgba(t, a, 'art_%sW_base' % key)
    return t, a
def hsv(t): return cv2.cvtColor(t, cv2.COLOR_RGB2HSV)   # H 0..360, S/V 0..1

# ---------- flip builders ----------
def water_flip(t, a, path, region, rgb, hue=(170, 260), sat=0.1, seed=1, flow=0, lum=0.18):
    h = hsv(t)
    w = (region & (h[..., 0] > hue[0]) & (h[..., 0] < hue[1]) & (h[..., 1] > sat) & (t.max(2) > lum)).astype(np.float32)
    w = cv2.morphologyEx(w, cv2.MORPH_OPEN, np.ones((5, 5), np.uint8))
    wS = small(cv2.GaussianBlur(w, (0, 0), 3) * a)
    nz = cv2.resize(cv2.resize(pnoise(256, [(8, 1), (16, 0.6)], seed), (256, 85)), (C*2, C))
    fr = []
    for f in range(32):
        if flow: v = ss(roll2(nz, 0, f*C/32), 0.6, 0.9) * wS
        else: v = ss(roll2(nz, f*C*2/32)*0.5 + roll2(nz, -f*C*2/32, C//2)*0.5, 0.62, 0.9) * wS
        fr.append(np.array(rgb) * v[..., None] * 0.85)
    atlas2(fr, path)
def lava_flip(t, a, path, region, rgb=(1, 0.6, 0.2), seed=3, dirx=1, diry=0, hue=(-1, 50), lum=0.62, sat=0.45):
    h = hsv(t)
    m = (region & (h[..., 0] > hue[0]) & (h[..., 0] < hue[1]) & (h[..., 1] > sat) & (t.max(2) > lum)).astype(np.float32)
    mS = small(cv2.GaussianBlur(m, (0, 0), 2.5) * a)
    nz = cv2.resize(pnoise(256, [(6, 1), (12, 0.6), (24, 0.3)], seed), (C*2, C))
    atlas2([np.array(rgb) * (ss(roll2(nz, dirx*f*C*2/32, diry*f*C/32), 0.45, 0.9) * mS * 0.9)[..., None] for f in range(32)], path)
def mist_flip(a, path, blobs, rgb, seed, strength=0.7):
    m = np.zeros((1024, 2048), np.float32)
    for (cx, cy, rx, ry) in blobs: cv2.ellipse(m, (cx, cy), (rx, ry), 0, 0, 360, 1.0, -1)
    mS = small(cv2.GaussianBlur(m, (0, 0), 40) * a)
    nz = cv2.resize(pnoise(256, [(2, 1), (4, 0.6), (8, 0.25)], seed), (C*2, C))
    atlas2([np.array(rgb) * (ss(roll2(nz, f*C*2/32), 0.4, 0.95) * mS * strength)[..., None] for f in range(32)], path)
def falls_flip(t, a, path, boxes, seed, lmin=0.55):
    lum = t.max(2); h = hsv(t); m = np.zeros_like(lum)
    for (x0, y0, x1, y1) in boxes: m[y0:y1, x0:x1] = 1
    fall = (m > 0) & (lum > lmin) & (h[..., 1] < 0.35)
    fS = small(cv2.GaussianBlur(fall.astype(np.float32), (0, 0), 1.5) * a)
    rng = np.random.default_rng(seed); st = np.zeros((C, C*2), np.float32)
    for _ in range(900):
        x = rng.random()*C*2; y = rng.random()*C; L = rng.integers(2, 6)
        cv2.line(st, (int(x), int(y)), (int(x), int(y+L)), float(0.3+0.7*rng.random()), 1)
    st = cv2.GaussianBlur(st, (0, 0), sigmaX=0.5, sigmaY=0.8)
    atlas2([np.dstack([v*0.85, v*0.95, v]) for v in [np.clip(roll2(st, 0, f*C/32*2)*1.2, 0, 1)*fS for f in range(32)]], path)
def rain_flip(a, path, seed, rgb=(0.75, 0.8, 0.85), strength=0.55, slant=0.25):
    rng = np.random.default_rng(seed); st = np.zeros((C, C*2), np.float32)
    for _ in range(700):
        x = rng.random()*C*2; y = rng.random()*C; L = rng.integers(4, 9)
        cv2.line(st, (int(x), int(y)), (int(x - L*slant), int(y+L)), float(0.35+0.65*rng.random()), 1, cv2.LINE_AA)
    aS = small(a)
    # one loop = the streaks fall two cells' height; sideways drift matches the slant
    atlas2([np.array(rgb) * (np.clip(roll2(st, -f*C*2/32*slant, f*C*2/32), 0, 1) * aS * strength)[..., None] for f in range(32)], path)
def shafts_flip(a, path, beams, d, rgb):
    k = C / 1024; ys_, xs_ = np.mgrid[0:C, 0:C*2].astype(np.float32)
    d = np.array(d, np.float32); d /= np.linalg.norm(d); p = np.array([-d[1], d[0]])
    aS = small(a); rng = np.random.default_rng(7)
    ph = [(rng.integers(1, 3), rng.random()*6.28, rng.random()*6.28) for _ in beams]
    fr = []
    for f in range(32):
        u = 2*np.pi*f/32; acc = np.zeros((C, C*2), np.float32)
        for (bx, by, w, L), (n, p1, p2) in zip(beams, ph):
            rx, ry = xs_-(bx*k+np.sin(u*n+p2)*0.6), ys_-by*k
            al = rx*d[0]+ry*d[1]; pe = rx*p[0]+ry*p[1]
            acc += np.exp(-(pe/(w*k*0.5))**2)*ss(al, -8*k, 30*k)*(1-ss(al, L*k*0.5, L*k))*(0.55+0.45*np.sin(u*n+p1))
        fr.append(np.array(rgb)*(np.clip(acc*0.55, 0, 1)*aS)[..., None])
    atlas2(fr, path)
def flame_flip(t, box, path, cell=64, amp=3.5):
    """the painted flame licks upward: a warped copy of the flame laid over itself (the base keeps the flame)"""
    x0, y0, x1, y1 = box; crop = np.ascontiguousarray(t[y0:y1, x0:x1]); H, W = crop.shape[:2]
    gy, gx = np.mgrid[0:H, 0:W].astype(np.float32)
    hc = hsv(crop)
    fl = ((hc[..., 0] < 55) & (hc[..., 1] > 0.4) & (crop.max(2) > 0.78)).astype(np.float32)
    fl = cv2.GaussianBlur(cv2.dilate(fl, np.ones((3, 3), np.uint8)), (0, 0), 1.2)
    feather = ss(np.minimum.reduce([gx, W-1-gx, gy, H-1-gy]), 0, 4)
    nz = cv2.resize(pnoise(256, [(3, 1), (6, 0.5)], sum(map(ord, path))), (64, 64), interpolation=cv2.INTER_AREA)
    A = np.zeros((4*cell, 8*cell, 4), np.float32)
    up = 1 - gy / H                                     # tips move most
    for f in range(32):
        n1 = cv2.resize(roll2(nz, 0, -f*2), (W, H)) - 0.5
        n2 = cv2.resize(roll2(nz, f*2, -f*2), (W, H)) - 0.5
        dx = amp * up * n1 * 2; dy = amp * up * n2 * 2.5 + amp * 0.6 * up * np.sin(2*np.pi*f/32*2)
        mx, my = (gx - dx).astype(np.float32), (gy - dy).astype(np.float32)   # remap needs float32 maps
        o = np.dstack([cv2.remap(crop, mx, my, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE),
                       cv2.remap(fl, mx, my, cv2.INTER_LINEAR, borderMode=cv2.BORDER_CONSTANT, borderValue=0)])
        r, c = divmod(f, 8)
        A[r*cell:(r+1)*cell, c*cell:(c+1)*cell] = cv2.resize(np.dstack([o[..., :3], o[..., 3]*feather]), (cell, cell), interpolation=cv2.INTER_AREA)
    clear_cells(A, cell, cell)
    save_rgba(A[..., :3], A[..., 3], path)
    return box

# ======================= Dun Morogh =======================
t, a = base('dunmorogh', 'dm'); h = hsv(t)
water_flip(t, a, 'art_dmW_water', yy > 600, [0.85, 0.92, 1], hue=(165, 230), sat=0.12, seed=101, lum=0.22)
falls_flip(t, a, 'art_dmW_falls', [(P(350, 0)[0], P(0, 448)[1], P(482, 0)[0], P(0, 500)[1])], 102, lmin=0.6)
mist_flip(a, 'art_dmW_mist', [(1024, 470, 700, 70), (660, 720, 220, 60)], [0.85, 0.9, 1], 103, 0.55)
FL_DM = [flame_flip(t, (x-34, y-62, x+34, y+6), 'art_dmW_flame_%d' % i) for i, (x, y) in enumerate([(655, 760), (910, 818), (1070, 684), (1272, 698)])]

# ======================= Loch Modan =======================
t, a = base('lochmodan', 'lm')
falls_flip(t, a, 'art_lmW_falls', [(P(495, 0)[0], P(0, 318)[1], P(645, 0)[0], P(0, 362)[1])], 201, lmin=0.6)
water_flip(t, a, 'art_lmW_water', (yy > P(0, 362)[1]) & (yy < P(0, 530)[1]), [0.95, 0.97, 1], hue=(180, 240), sat=0.15, seed=202)
mist_flip(a, 'art_lmW_mist', [(P(570, 0)[0], P(0, 365)[1], 190, 40)], [0.95, 0.97, 1], 203, 0.6)

# ======================= Wetlands =======================
t, a = base('wetlands', 'wt')
water_flip(t, a, 'art_wtW_water', yy > P(0, 375)[1], [0.85, 0.9, 0.9], hue=(60, 260), sat=0.02, seed=301, lum=0.3)
rain_flip(a, 'art_wtW_rain', 302)
mist_flip(a, 'art_wtW_mist', [(P(380, 0)[0], P(0, 400)[1], 500, 70), (P(1000, 0)[0], P(0, 395)[1], 500, 70), (P(790, 0)[0], P(0, 470)[1], 260, 60)], [0.8, 0.85, 0.85], 303, 0.7)

# ======================= Westfall: the windmill turns =======================
t = load(SRC % 'westfall')
HX, HY = 922, 297; dx, dy = xx - HX, HY - yy; r = np.sqrt(dx*dx + dy*dy)
rect = np.zeros_like(r, bool)
for A_, L_ in ((70, 200), (148, 200), (250, 215), (325, 185)):
    an = np.radians(A_); ux, uy = np.cos(an), np.sin(an)
    along = dx*ux + dy*uy; perp = -dx*uy + dy*ux
    rect |= (along > 6) & (along < L_) & (np.abs(perp) < 50)
rect |= r < 20
rect &= ~((yy > 400) & (xx > 985))   # keep clear of the barn roof
hole = cv2.dilate(rect.astype(np.uint8), np.ones((5, 5), np.uint8))
# fill: coarse inpaint (smooth, no streaks) from a half-size copy, then detail from a fine one near the edges
u8 = (t*255).astype(np.uint8)
coarse = cv2.resize(cv2.inpaint(cv2.resize(u8, (1024, 512), interpolation=cv2.INTER_AREA), cv2.resize(hole, (1024, 512), interpolation=cv2.INTER_NEAREST), 15, cv2.INPAINT_TELEA), (2048, 1024), interpolation=cv2.INTER_CUBIC).astype(np.float32)/255
fine = cv2.inpaint(u8, hole, 7, cv2.INPAINT_TELEA).astype(np.float32)/255
dist = cv2.distanceTransform(hole, cv2.DIST_L2, 3)
bg = np.where((ss(dist, 2, 10))[..., None] > 0, fine*(1-ss(dist, 2, 10))[..., None] + coarse*ss(dist, 2, 10)[..., None], fine)
diff = np.abs(t - bg).max(2)
rs = cv2.GaussianBlur(rect.astype(np.float32), (0, 0), 0.8)
sA = np.minimum(cv2.morphologyEx(ss(diff, 0.05, 0.14)*rs, cv2.MORPH_CLOSE, np.ones((7, 7), np.uint8)), rs)
R0 = 230; cr = lambda im: im[HY-R0:HY+R0, HX-R0:HX+R0]
sl = np.dstack([cr(t), cr(sA)]); sl = cv2.resize(sl, (256, 256), interpolation=cv2.INTER_AREA)
sl[:2] = 0; sl[-2:] = 0; sl[:, :2] = 0; sl[:, -2:] = 0
save_rgba(sl[..., :3], sl[..., 3], 'art_wfW_sails')
t2 = np.where(hole[..., None] > 0, bg, t)
cv2.imwrite('/tmp/wf_fill.png', cv2.cvtColor((t2[0:600, 600:1250]*255).astype(np.uint8), cv2.COLOR_RGB2BGR))
t, a = base('westfall', 'wf', t2)
shafts_flip(a, 'art_wfW_shafts', [(P(240, 0)[0], P(0, 265)[1], 50, 600), (P(240, 0)[0]+80, P(0, 265)[1], 34, 500), (P(240, 0)[0]-60, P(0, 265)[1], 30, 420)], (0.75, 0.66), [1, 0.75, 0.45])

# ======================= Duskwood (night) =======================
t, a = base('duskwood', 'dw')
mist_flip(a, 'art_dwW_fog', [(P(300, 0)[0], P(0, 470)[1], 420, 70), (P(800, 0)[0], P(0, 500)[1], 500, 80), (P(1150, 0)[0], P(0, 470)[1], 330, 60)], [0.7, 0.78, 0.95], 501, 0.8)
mist_flip(a, 'art_dwW_cloud', [(P(720, 0)[0], P(0, 150)[1], 600, 90)], [0.75, 0.8, 0.95], 502, 0.45)
FL_DW = []

# ======================= Stranglethorn =======================
t, a = base('stranglethorn', 'stv')
falls_flip(t, a, 'art_stvW_falls', [(P(820, 0)[0], P(0, 455)[1], P(935, 0)[0], P(0, 570)[1])], 601, lmin=0.6)
water_flip(t, a, 'art_stvW_water', ((yy > P(0, 560)[1]) & (xx > P(700, 0)[0]) & (xx < P(1180, 0)[0])) | ((yy > P(0, 360)[1]) & (yy < P(0, 460)[1]) & (xx > P(1000, 0)[0]) & (xx < P(1180, 0)[0])), [0.85, 1, 0.95], hue=(140, 220), sat=0.12, seed=602, flow=1)
mist_flip(a, 'art_stvW_mist', [(P(880, 0)[0], P(0, 570)[1], 200, 50), (P(560, 0)[0], P(0, 470)[1], 260, 50)], [0.9, 1, 0.95], 603, 0.7)
shafts_flip(a, 'art_stvW_shafts', [(P(560, 0)[0], P(0, 90)[1], 40, 520), (P(660, 0)[0], P(0, 70)[1], 30, 480), (P(770, 0)[0], P(0, 90)[1], 26, 420)], (-0.45, 1), [1, 0.95, 0.65])

# ======================= Swamp of Sorrows =======================
t, a = base('swampsorrows', 'sos')
water_flip(t, a, 'art_sosW_water', yy > P(0, 400)[1], [0.8, 0.9, 0.8], hue=(50, 200), sat=0.05, seed=701, lum=0.25)
mist_flip(a, 'art_sosW_mist', [(P(350, 0)[0], P(0, 420)[1], 450, 70), (P(1050, 0)[0], P(0, 420)[1], 450, 70), (P(700, 0)[0], P(0, 560)[1], 400, 60)], [0.75, 0.85, 0.75], 702, 0.75)

# ======================= Searing Gorge =======================
t, a = base('searinggorge', 'sg')
lava_flip(t, a, 'art_sgW_lava', yy > P(0, 300)[1], seed=801, dirx=0, diry=-1)
mist_flip(a, 'art_sgW_smoke', [(P(700, 0)[0], P(0, 200)[1], 700, 120)], [0.45, 0.38, 0.35], 802, 0.6)

# ======================= Burning Steppes =======================
t, a = base('burningsteppes', 'bs')
lava_flip(t, a, 'art_bsW_lava', (yy > P(0, 345)[1]) | ((yy > P(0, 120)[1]) & (np.abs(xx - P(700, 0)[0]) < 70)), seed=901, dirx=1, diry=0)
mist_flip(a, 'art_bsW_smoke', [(P(700, 0)[0], P(0, 130)[1], 800, 120), (P(300, 0)[0], P(0, 300)[1], 200, 80), (P(1120, 0)[0], P(0, 300)[1], 200, 80)], [0.5, 0.35, 0.3], 902, 0.6)

# ======================= Tirisfal =======================
t, a = base('tirisfal', 'tf')
mist_flip(a, 'art_tfW_fog', [(P(400, 0)[0], P(0, 430)[1], 450, 70), (P(1000, 0)[0], P(0, 420)[1], 450, 70), (P(700, 0)[0], P(0, 560)[1], 500, 60)], [0.6, 0.95, 0.65], 1001, 0.8)
print('flames DM', FL_DM)
print('done')
