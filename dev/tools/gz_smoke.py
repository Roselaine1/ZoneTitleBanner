import numpy as np, cv2
from PIL import Image
M='/home/claude/build2/ZoneTitleBanner/media/'
BX,BY,BS=690,250,180          # crop: x, y, size in source pixels
C=128; k=C/BS
stacks=[((730,388),1.0),((763,428),0.75)]
rng=np.random.default_rng(5)
NP=9
puffs=[[(rng.random()*1000, rng.uniform(0.8,1.2), rng.uniform(-1,1)) for _ in range(NP)] for _ in stacks]
yy,xx=np.mgrid[0:C,0:C].astype(np.float32)
def noise(seed):
    r=np.random.default_rng(int(seed)); n=r.random((16,16)).astype(np.float32)
    return cv2.resize(n,(64,64),interpolation=cv2.INTER_CUBIC)
NZ=[[noise(p[0]) for p in pl] for pl in puffs]
frames=[]
for f in range(32):
    A=np.zeros((C,C),np.float32)
    for si,((sx,sy),sc) in enumerate(stacks):
        for i,(seed,rs,wob) in enumerate(puffs[si]):
            s=((i+f/32.0)/NP)%1.0
            px=(sx-BX+ (s*22+s*s*70)*sc + wob*6*s)*k
            py=(sy-BY- (s*125)*sc)*k
            rad=(5+30*s)*sc*rs*k
            a=(np.clip(s/0.08,0,1))*(1-s)**1.3*0.85
            d=np.sqrt((xx-px)**2+(yy-py)**2)/max(rad,0.5)
            blob=np.clip(1-d,0,1)**1.5
            nz=cv2.resize(NZ[si][i],(C,C))
            # rotate the noise sampling with the puff so it doesn't swim
            blob*=0.6+0.6*np.roll(np.roll(nz,int(px),1),int(py),0)
            A=1-(1-A)*(1-np.clip(blob*a,0,1))
    A=cv2.GaussianBlur(A,(0,0),1.0)
    rgb=np.dstack([np.full_like(A,0.24),np.full_like(A,0.19),np.full_like(A,0.17)])
    frames.append(np.dstack([rgb,A]))
At=np.zeros((4*C,8*C,4),np.float32)
for f,fr in enumerate(frames):
    r,c=divmod(f,8); At[r*C:(r+1)*C,c*C:(c+1)*C]=fr
Image.fromarray((np.clip(At,0,1)*255+.5).astype(np.uint8),'RGBA').save(M+'art_gz_smoke.tga')
print('smoke',At.shape, float(At[...,3].max()))
