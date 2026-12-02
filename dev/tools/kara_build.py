import numpy as np, cv2
from PIL import Image
M='/home/claude/build2/ZoneTitleBanner/media/'
t=np.asarray(Image.open('tower.png').convert('RGB')).astype(np.float32)/255
R,G,B=t[...,0],t[...,1],t[...,2]
lum=t.max(2)
def ss(x,a,b):
    x=np.clip((x-a)/(b-a),0,1); return x*x*(3-2*x)
def save_add(img,path,size=None):
    if size: img=cv2.resize(img,(size,size),interpolation=cv2.INTER_AREA)
    rgb=(np.clip(img,0,1)*255+.5).astype(np.uint8)
    Image.fromarray(np.dstack([rgb,rgb.max(2)]),'RGBA').save(path)
# ---- base: fade the black surround to transparent
alpha=cv2.GaussianBlur(ss(lum,0.025,0.12),(0,0),3)
alpha=np.maximum(alpha,ss(lum,0.04,0.10))
base=np.dstack([(t*255+.5).astype(np.uint8),(alpha*255+.5).astype(np.uint8)])
Image.fromarray(base,'RGBA').save(M+'art_kara_base.tga')
# ---- moon: bright low-saturation disc behind the tower
hsv=cv2.cvtColor(t,cv2.COLOR_RGB2HSV)
moon=(lum>0.55)&(hsv[...,1]<0.3)
moon[480:]=False
n,lab,st,cen=cv2.connectedComponentsWithStats(moon.astype(np.uint8))
order=1+np.argsort(st[1:,4])[::-1]; mm=np.isin(lab,order[:2])
mcx,mcy,mr=511.5,324.0,108.5
yy0,xx0=np.mgrid[0:1024,0:1024]; mm=mm&(np.sqrt((xx0-mcx)**2+(yy0-mcy)**2)<mr+2)
print('moon',mcx,mcy,mr)
yy,xx=np.mgrid[0:1024,0:1024]
disc=np.sqrt((xx-mcx)**2+(yy-mcy)**2)
mmask=cv2.GaussianBlur(mm.astype(np.float32),(0,0),2)
halo=np.exp(-np.maximum(disc-mr,0)/40.0)*(disc>mr-4)*0.35
moonL=t*mmask[...,None]*0.8+np.array([0.55,0.62,0.85])*halo[...,None]*(1-mmask[...,None])
# the tower blocks the halo
tower_dark=(lum<0.5)&(disc<mr+10)
moonL*=1-cv2.GaussianBlur(tower_dark.astype(np.float32),(0,0),1.5)[...,None]*(disc<mr)[...,None]
save_add(moonL,M+'art_kara_moon.tga',512)
# ---- windows, retinted fel green
gn=G-np.maximum(R,B*0.85)
wm=(gn>0.07)&(G>0.3)
n,lab,st,cen=cv2.connectedComponentsWithStats(wm.astype(np.uint8))
keep=[i for i in range(1,n) if st[i,4]>=6]
wins=[(float(cen[i][0]),float(cen[i][1])) for i in keep]
wmask=np.isin(lab,keep).astype(np.float32)
wmask=cv2.dilate(wmask,np.ones((3,3)))
core=cv2.GaussianBlur(wmask,(0,0),1.2)
glow=cv2.GaussianBlur(wmask,(0,0),7)*2.5
fel=np.array([0.35,1.0,0.25])
winL=fel*np.clip(core*1.0+glow*0.6,0,1)[...,None]+np.array([0.8,1,0.7])*core[...,None]*0.5
save_add(winL,M+'art_kara_windows.tga',512)
np.save('wins.npy',np.array(wins)); print('windows',[(round(x),round(y)) for x,y in wins])
# ---- ghost mist: periodic noise drifting up and swirling, shaped to where the mist lives
mist=((B-R)>0.1)&(B>0.38)&~(disc<mr+6)
mist[:420]=False
mistA=cv2.GaussianBlur(cv2.dilate(mist.astype(np.uint8),np.ones((9,9))).astype(np.float32),(0,0),16)
mistA=np.clip(mistA/ (mistA.max()*0.45),0,1)
S=256; k=S/1024
area=cv2.resize(mistA,(S,S),interpolation=cv2.INTER_AREA)
rng=np.random.default_rng(7)
def pnoise(n,octs):
    acc=np.zeros((n,n))
    for o,(f,w) in enumerate(octs):
        F=np.zeros((n,n),complex)
        for _ in range(40):
            u,v=rng.integers(-f,f+1,2)
            F[v%n,u%n]+=np.exp(2j*np.pi*rng.random())*w
        acc+=np.real(np.fft.ifft2(F))
    acc-=acc.min(); return acc/acc.max()
NZ=pnoise(S,[(3,1.0),(6,0.6),(11,0.3)])
NZ2=pnoise(S,[(4,1.0),(8,0.5)])
N=32
frames=[]
ys,xs=np.mgrid[0:S,0:S].astype(np.float32)
for f in range(N):
    p=f/N
    # scroll one full period upward + sideways: seamless by construction
    sx=(xs+np.sin(ys/S*2*np.pi)*6)%S; sy=(ys+p*S)%S
    a=cv2.remap(NZ.astype(np.float32),sx.astype(np.float32),sy.astype(np.float32),cv2.INTER_LINEAR,borderMode=cv2.BORDER_WRAP)
    sx2=(xs-p*S)%S; sy2=(ys+p*S*2)%S
    b=cv2.remap(NZ2.astype(np.float32),sx2.astype(np.float32),sy2.astype(np.float32),cv2.INTER_LINEAR,borderMode=cv2.BORDER_WRAP)
    v=ss(a*0.65+b*0.45,0.45,0.95)*area
    frames.append(np.array([0.62,0.72,0.95])*v[...,None]*0.9)
atlas=np.zeros((4*S,8*S,3),np.float32)
for f,fr in enumerate(frames):
    r,c=divmod(f,8); atlas[r*S:(r+1)*S,c*S:(c+1)*S]=fr
rgb=(np.clip(atlas,0,1)*255+.5).astype(np.uint8)
Image.fromarray(np.dstack([rgb,rgb.max(2)]),'RGBA').save(M+'art_kara_mist.tga')
print('mist mean',np.mean(frames))
