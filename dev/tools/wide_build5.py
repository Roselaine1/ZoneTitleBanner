# Wide paintings, batch 5: Badlands and the Dark Portal (Blasted Lands)
import sys; sys.path.insert(0,'/home/claude/tools')
from scene_common import *
C=256
def roll2(img,dx,dy=0): return np.roll(np.roll(img,int(round(dx)),axis=1),int(round(dy)),axis=0)
def atlas2(frames,path):
    ch,cw=frames[0].shape[:2]; A=np.zeros((4*ch,8*cw,3),np.float32)
    for f,fr in enumerate(frames):
        r,c=divmod(f,8); A[r*ch:(r+1)*ch,c*cw:(c+1)*cw]=fr
    save_add(A,path)
yy2,xx2=np.mgrid[0:1024,0:2048].astype(np.float32)
# ---- Badlands: dust blowing across the flats
t=load('bl.png'); a=base_alpha(t); save_rgba(t,a,'art_blW_base')
dust=cv2.resize(a*ss(yy2,520,720),(C*2,C),interpolation=cv2.INTER_AREA)
nz=cv2.resize(pnoise(C,[(2,1),(4,0.6),(8,0.3)],501),(C*2,C))
atlas2([np.dstack([v,v*0.62,v*0.4]) for v in [ss(roll2(nz,f*C*2/32),0.5,0.95)*dust*0.65 for f in range(32)]],'art_blW_dust')
# ---- Dark Portal: the vortex turns (the portal's own paint, rotated inside the gate), fel smoke drifts
t=load('dp.png'); a=base_alpha(t); save_rgba(t,a,'art_dpW_base')
x0,y0,x1,y1=930,326,1124,634; cx,cy=(x0+x1)/2,(y0+y1)/2
crop=t[y0:y1,x0:x1]; H,W=crop.shape[:2]
gy,gx=np.mgrid[0:H,0:W].astype(np.float32)
edge=ss(np.minimum.reduce([gx,W-1-gx,gy,H-1-gy]),0,14)
green=np.clip((crop[...,1]-crop[...,0])*3,0,1)
A=np.zeros((4*128,8*64,4),np.float32)
for f in range(32):
    ang=2*np.pi*f/32
    dx,dy=gx-W/2,(gy-H/2)*(W/H)
    r=np.sqrt(dx*dx+dy*dy)+1e-3; th=np.arctan2(dy,dx)
    tw=ang+ (1-np.clip(r/(W*0.6),0,1))*0.6   # inner part turns a little faster: a swirl
    sx=W/2+r*np.cos(th-tw); sy=H/2+r*np.sin(th-tw)*(H/W)
    o=cv2.remap(crop,sx.astype(np.float32),sy.astype(np.float32),cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT)
    al=edge*np.clip(green*1.4,0,1)
    rr_,cc_=divmod(f,8)
    A[rr_*128:(rr_+1)*128,cc_*64:(cc_+1)*64]=cv2.resize(np.dstack([o,al]),(64,128),interpolation=cv2.INTER_AREA)
save_rgba(A[...,:3],A[...,3],'art_dpW_vortex')
haze=np.zeros((1024,2048),np.float32)
cv2.ellipse(haze,(1026,560),(420,170),0,0,360,1.0,-1)
haze=cv2.GaussianBlur(haze,(0,0),45)*a
hS=cv2.resize(haze,(C*2,C),interpolation=cv2.INTER_AREA)
nzh=cv2.resize(pnoise(C,[(2,1),(4,0.6),(8,0.25)],502),(C*2,C))
atlas2([np.dstack([v*0.4,v*0.9,v*0.3]) for v in [ss(roll2(nzh,f*C*2/32*0.5,-f*C/32*0.5),0.45,0.95)*hS*0.7 for f in range(32)]],'art_dpW_haze')
print('done')
