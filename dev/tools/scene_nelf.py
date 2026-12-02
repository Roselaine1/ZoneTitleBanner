import sys; sys.path.insert(0,'/home/claude/tools')
from scene_common import *
from scipy import ndimage
C=256
t=load('town.png'); h=cv2.cvtColor(t,cv2.COLOR_RGB2HSV); lum=t.max(2)
box=np.zeros((1024,1024),bool); box[128:640,212:336]=True
ban=box&(h[...,0]>232)&(h[...,0]<275)&(h[...,1]>0.45)
ban=cv2.morphologyEx(ban.astype(np.uint8),cv2.MORPH_OPEN,np.ones((5,5),np.uint8))
ban=cv2.morphologyEx(ban,cv2.MORPH_CLOSE,np.ones((11,11),np.uint8))
n,lab,st,_=cv2.connectedComponentsWithStats(ban); ban=lab==(1+np.argmax(st[1:,4]))
ban=ndimage.binary_fill_holes(ban)
# include the gold fringe hanging under the cloth
fr=np.zeros_like(ban); ys,xs=np.nonzero(ban)
fr[ys.max()-5:ys.max()+35, xs.min()+4:xs.max()-3]=True
fr&=(h[...,0]>25)&(h[...,0]<60)&(h[...,1]>0.3)&(lum>0.35)
ban=ban|cv2.morphologyEx(fr.astype(np.uint8),cv2.MORPH_CLOSE,np.ones((3,3),np.uint8)).astype(bool)
ys,xs=np.nonzero(ban); print('banner',xs.min(),xs.max(),ys.min(),ys.max())
bx=(int(xs.min()-14),int(ys.min()-2),int(xs.max()+16),int(ys.max()+6))
tip=np.zeros((1024,1024),np.uint8)
pts=np.array([[xs.min()-4,560],[xs.max()+4,560],[int((xs.min()+xs.max())/2),ys.max()+42]],np.int32)
cv2.fillPoly(tip,[pts],1)
filled=banner_flip(t,ban,bx,'art_nelf_banner',amp=11,hole_extra=tip)
a=base_alpha(t)
save_rgba(filled,a,'art_nelf_base'); print('box',bx)
# waterfalls: streaks pouring down every bright, pale-blue fall
falls=(lum>0.55)&(h[...,1]<0.45)&(h[...,0]>180)&(h[...,0]<240)&(yy>380)&(yy<920)
pool=((xx-596)/195)**2+((yy-702)/42)**2<1
moon=((xx-715)/110)**2+((yy-165)/110)**2<1
falls&=~pool&~moon
falls=cv2.morphologyEx(falls.astype(np.uint8),cv2.MORPH_OPEN,np.ones((2,2),np.uint8)).astype(np.float32)
fS=cv2.resize(cv2.GaussianBlur(falls,(0,0),1.5)*a,(C,C),interpolation=cv2.INTER_AREA)
rng=np.random.default_rng(91); st_=np.zeros((C,C),np.float32)
for _ in range(1100):
    x=rng.random()*C; y=rng.random()*C; L=rng.integers(4,14)
    cv2.line(st_,(int(x),int(y)),(int(x),int(y+L)),float(0.3+0.7*rng.random()),1)
st_=cv2.GaussianBlur(st_,(0,0),sigmaX=0.6,sigmaY=1.2)
frames=[]
for f in range(32):
    v=np.clip(scroll(st_,0,f*C/32*2)*1.1,0,1)*fS
    frames.append(np.dstack([v*0.8,v*0.92,v]))
atlas_add(frames,'art_nelf_falls')
# moonwell: silver light rippling across the water
pm=cv2.GaussianBlur(pool.astype(np.float32),(0,0),4)*a
pS=cv2.resize(pm,(C,C),interpolation=cv2.INTER_AREA)
ys_,xs_=np.mgrid[0:C,0:C].astype(np.float32); k=C/1024
r=np.sqrt(((xs_-596*k)/1.0)**2+((ys_-702*k)*4.6)**2)
frames=[]
for f in range(32):
    u=2*np.pi*f/32
    ring=(0.5+0.5*np.cos(r*0.9-u*2))**4
    n_=scroll(pnoise(C,[(8,1),(16,0.5)],92),f*C/32,0)
    v=np.clip(ring*0.7+ss(n_,0.6,0.9)*0.5,0,1)*pS
    frames.append(np.dstack([v*0.7,v*0.85,v])*0.9)
atlas_add(frames,'art_nelf_well')
print('nelf done')
