# Shared live-weather layers laid over any painting: art_wx_rain (rain and storms) and art_wx_sand (sandstorms).
# Full-canvas 8x4 atlases (2048x512); run to_blp.py afterwards.   python3 dev/tools/wx_layers.py
import sys, os; sys.path.insert(0, os.path.dirname(__file__))
exec(open(os.path.join(os.path.dirname(__file__), 'wide_zones1.py')).read().split('# ======================= Dun Morogh')[0])
z2 = open(os.path.join(os.path.dirname(__file__), 'wide_zones2.py')).read()
exec(z2[z2.index('def cloud_flip'):z2.index('# Silverpine')])
fade = EF * (0.55 + 0.45 * ss(yy, 0, 500))           # a little lighter high up, where it reads against the sky
rain_flip(fade, 'art_wx_rain', 4001, rgb=(0.8, 0.85, 0.92), strength=0.75, slant=0.3)
# sandstorm: two layers of blowing dust at different speeds, thickest near the ground
d = small(EF * (0.35 + 0.65 * ss(yy, 150, 700)))
nz = cv2.resize(pnoise(256, [(2, 1), (4, 0.6), (8, 0.3)], 4002), (C*2, C))
nz2 = cv2.resize(pnoise(256, [(3, 1), (8, 0.5), (16, 0.3)], 4003), (C*2, C))
atlas2([np.array([1, 0.82, 0.58]) * (np.clip(ss(roll2(nz, f*C*2/32), 0.35, 0.9) * 0.7 + ss(roll2(nz2, 2*f*C*2/32), 0.5, 0.95) * 0.5, 0, 1) * d * 0.8)[..., None] for f in range(32)], 'art_wx_sand')
print('done')
