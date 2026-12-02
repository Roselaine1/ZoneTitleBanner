# Wide paintings, batch 3: Thunder Bluff panorama, The Hinterlands (2048x1024 working canvas)
import sys; sys.path.insert(0,'/home/claude/tools')
from scene_common import *
C=256
def roll2(img,dx,dy=0): return np.roll(np.roll(img,int(round(dx)),axis=1),int(round(dy)),axis=0)
def atlas2(frames,path):
    ch,cw=frames[0].shape[:2]; A=np.zeros((4*ch,8*cw,3),np.float32)
    for f,fr in enumerate(frames):
        r,c=divmod(f,8); A[r*ch:(r+1)*ch,c*cw:(c+1)*cw]=fr
    save_add(A,path)
def grid(): return np.mgrid[0:1024,0:2048].astype(np.float32)
def flutter(t,box,path,amp,dirx=-1,cell=128):
    x0,y0,x1,y1=box; crop=t[y0:y1,x0:x1]; H,W=crop.shape[:2]
    gy,gx=np.mgrid[0:H,0:W].astype(np.float32)
    u=(gx/W) if dirx>0 else (1-gx/W)
    feather=ss(np.minimum.reduce([gx,W-1-gx,gy,H-1-gy]),0,10)
    A=np.zeros((4*cell,8*cell,4),np.float32)
    for f in range(32):
        ph=2*np.pi*f/32
        dy=amp*u**1.3*np.sin(2*np.pi*1.6*u-ph)
        o=cv2.remap(crop,gx,(gy-dy).astype(np.float32),cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT)
        r,c=divmod(f,8); A[r*cell:(r+1)*cell,c*cell:(c+1)*cell]=cv2.resize(np.dstack([o,feather]),(cell,cell),interpolation=cv2.INTER_AREA)
    save_rgba(A[...,:3],A[...,3],path)
# ---- Thunder Bluff
t=load('tb.png'); a=base_alpha(t); save_rgba(t,a,'art_tbW_base')
yy2,xx2=grid(); lum=t.max(2); h=cv2.cvtColor(t,cv2.COLOR_RGB2HSV)
cloud=((yy2>560)&(lum>0.55)&(h[...,1]<0.35)).astype(np.float32)
cloud=cv2.GaussianBlur(cv2.dilate(cloud,np.ones((15,15),np.uint8)),(0,0),12)*a
cS=cv2.resize(cloud,(C*2,C),interpolation=cv2.INTER_AREA)
nz=cv2.resize(pnoise(C,[(2,1),(4,0.6),(8,0.3)],401),(C*2,C)); nz2=cv2.resize(pnoise(C,[(3,1),(6,0.5)],402),(C*2,C))
atlas2([np.dstack([v,v*0.92,v*0.9]) for v in [ss(roll2(nz,f*C*2/32)*0.6+roll2(nz2,-f*C*2/32)*0.5,0.45,0.95)*cS*0.75 for f in range(32)]],'art_tbW_clouds')
flutter(t,(800,180,1000,300),'art_tbW_streamer_a',9)
flutter(t,(828,300,940,370),'art_tbW_streamer_b',6)
flutter(t,(1170,250,1250,320),'art_tbW_streamer_c',6)
# ---- The Hinterlands
t=load('hl.png'); a=base_alpha(t); save_rgba(t,a,'art_hlW_base')
yy2,xx2=grid(); lum=t.max(2); h=cv2.cvtColor(t,cv2.COLOR_RGB2HSV)
fall=((xx2>880)&(xx2<1000)&(yy2>490)&(yy2<680)&(lum>0.6)&(h[...,1]<0.3)).astype(np.float32)
fS=cv2.resize(cv2.GaussianBlur(fall,(0,0),1.5)*a,(C*2,C),interpolation=cv2.INTER_AREA)
rng=np.random.default_rng(411); st=np.zeros((C,C*2),np.float32)
for _ in range(1600):
    x=rng.random()*C*2; y=rng.random()*C; L=rng.integers(3,9)
    cv2.line(st,(int(x),int(y)),(int(x),int(y+L)),float(0.3+0.7*rng.random()),1)
st=cv2.GaussianBlur(st,(0,0),sigmaX=0.6,sigmaY=1.0)
# river: light sliding downstream
river=((yy2>600)&(lum>0.45)&(h[...,0]>170)&(h[...,0]<230)&(h[...,1]<0.45)).astype(np.float32)
rS=cv2.resize(cv2.GaussianBlur(river,(0,0),3)*a,(C*2,C),interpolation=cv2.INTER_AREA)
nzr=cv2.resize(pnoise(C,[(8,1),(16,0.6)],412),(C*2,C))
fr=[]
for f in range(32):
    v1=np.clip(roll2(st,0,f*C/32*2)*1.2,0,1)*fS
    v2=ss(roll2(nzr,0,f*C/32),0.6,0.9)*rS*0.7
    v=np.clip(v1+v2,0,1); fr.append(np.dstack([v*0.85,v*0.95,v]))
atlas2(fr,'art_hlW_water')
# valley mist drifting through the hills
mist=np.zeros((1024,2048),np.float32)
for (cx,cy,rx,ry) in [(500,560,520,90),(1300,520,600,80),(960,700,200,70)]:
    cv2.ellipse(mist,(cx,cy),(rx,ry),0,0,360,1.0,-1)
mist=cv2.GaussianBlur(mist,(0,0),40)*a
mS=cv2.resize(mist,(C*2,C),interpolation=cv2.INTER_AREA)
nzm=cv2.resize(pnoise(C,[(2,1),(4,0.6),(8,0.25)],413),(C*2,C))
atlas2([np.dstack([v*0.92,v*0.95,v]) for v in [ss(roll2(nzm,f*C*2/32*0.5),0.4,0.95)*mS*0.75 for f in range(32)]],'art_hlW_mist')
print('done')
