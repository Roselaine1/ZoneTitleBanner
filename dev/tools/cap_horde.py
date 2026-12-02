import sys; sys.path.insert(0,'/home/claude/tools')
from scene_common import *
from scipy import ndimage
C=256; k=C/1024
ys_,xs_=np.mgrid[0:C,0:C].astype(np.float32)
# ===== ORGRIMMAR =====
t=load('og.png'); h=cv2.cvtColor(t,cv2.COLOR_RGB2HSV)
red=((h[...,0]<14)|(h[...,0]>346))&(h[...,1]>0.55)&(t[...,0]>0.35)
dark=t.max(2)<0.22
boxes=[]
for (x,y,w,hh),name in [((276,526,46,123),'a'),((822,548,56,104),'b')]:
    reg=np.zeros((1024,1024),bool); reg[y-2:y+hh+8,x-4:x+w+4]=True
    m=reg&(red|dark)
    m=cv2.morphologyEx(m.astype(np.uint8),cv2.MORPH_CLOSE,np.ones((5,5),np.uint8))
    n,lab,st,_=cv2.connectedComponentsWithStats(m); m=lab==(1+np.argmax(st[1:,4]))
    m=ndimage.binary_fill_holes(m)
    ys,xs=np.nonzero(m); bx=(int(xs.min()-10),int(ys.min()-2),int(xs.max()+12),int(ys.max()+6))
    t=banner_flip(t,m,bx,'art_og_banner_'+name,amp=6,cell=(64,128))
    boxes.append((name,bx))
a=base_alpha(t); save_rgba(t,a,'art_og_base'); print('og',boxes)
# dust drifting through the valley
dust=cv2.resize(a*ss(yy,420,620),(C,C),interpolation=cv2.INTER_AREA)
nz=pnoise(C,[(2,1),(4,0.6),(8,0.3)],121)
frames=[]
for f in range(32):
    v=ss(scroll(nz,f*C/32,0),0.5,0.95)*dust*0.6
    frames.append(np.dstack([v*1.0,v*0.6,v*0.4]))
atlas_add(frames,'art_og_dust')
# ===== THUNDER BLUFF =====
t=load('tb.png'); a=base_alpha(t)
save_rgba(t,a,'art_tb_base')
lum=t.max(2); hh_=cv2.cvtColor(t,cv2.COLOR_RGB2HSV)
cloud=((yy>540)&(lum>0.55)&(hh_[...,1]<0.35)).astype(np.float32)
cloud=cv2.GaussianBlur(cv2.dilate(cloud,np.ones((15,15),np.uint8)),(0,0),12)*a
cS=cv2.resize(cloud,(C,C),interpolation=cv2.INTER_AREA)
nz=pnoise(C,[(2,1),(4,0.6),(8,0.3)],131); nz2=pnoise(C,[(3,1),(6,0.5)],132)
frames=[]
for f in range(32):
    v=ss(scroll(nz,f*C/32,0)*0.6+scroll(nz2,-f*C/32,0)*0.5,0.45,0.95)*cS*0.75
    frames.append(np.dstack([v*1.0,v*0.92,v*0.9]))
atlas_add(frames,'art_tb_clouds')
# streamers fluttering from the totems: warp a soft-edged patch of the painting
def flutter(box,path,amp,dirx=-1):
    x0,y0,x1,y1=box
    crop=t[y0:y1,x0:x1]; H,W=crop.shape[:2]
    gy,gx=np.mgrid[0:H,0:W].astype(np.float32)
    u=(gx/W) if dirx>0 else (1-gx/W)        # 0 at the pole, 1 at the free end
    feather=ss(np.minimum.reduce([gx,W-1-gx,gy,H-1-gy]),0,10)
    frames=[]
    for f in range(32):
        ph=2*np.pi*f/32
        dy=amp*u**1.3*np.sin(2*np.pi*1.6*u-ph)
        o=cv2.remap(crop,gx,(gy-dy).astype(np.float32),cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT)
        frames.append(np.dstack([o,feather]))
    CW,CH=128,128
    A=np.zeros((4*CH,8*CW,4),np.float32)
    for f,fr in enumerate(frames):
        r,c=divmod(f,8); A[r*CH:(r+1)*CH,c*CW:(c+1)*CW]=cv2.resize(fr,(CW,CH),interpolation=cv2.INTER_AREA)
    save_rgba(A[...,:3],A[...,3],path)
flutter((355,280,500,372),'art_tb_streamer_a',7)
flutter((585,325,685,395),'art_tb_streamer_b',5)
# ===== UNDERCITY =====
t=load('uc.png'); a=base_alpha(t); h=cv2.cvtColor(t,cv2.COLOR_RGB2HSV)
save_rgba(t,a,'art_uc_base')
slime=((yy>600)&(h[...,0]>55)&(h[...,0]<100)&(h[...,1]>0.45)&(t[...,1]>0.3)).astype(np.float32)
slime=cv2.GaussianBlur(slime,(0,0),2)*a
sS=cv2.resize(slime,(C,C),interpolation=cv2.INTER_AREA)
# flow toward the viewer: sample in perspective so ripples spread and speed up as they near
vp=(512*k,590*k)
dyp=np.maximum(ys_-vp[1],1); depth=40.0/dyp
nz=pnoise(C,[(4,1),(8,0.6),(16,0.3)],141)
frames=[]
for f in range(32):
    U=((xs_-vp[0])*depth*6)%C; V=(depth*C*1.5 - f*C/32)%C
    n_=cv2.remap(nz,U.astype(np.float32),V.astype(np.float32),cv2.INTER_LINEAR,borderMode=cv2.BORDER_WRAP)
    v=ss(n_,0.5,0.9)*sS
    frames.append(np.dstack([v*0.6,v*1.0,v*0.25])*1.1)
atlas_add(frames,'art_uc_slime')
mist=cv2.resize(a*np.exp(-((yy-640)/90)**2)+a*ss(yy,700,1000)*0.6,(C,C),interpolation=cv2.INTER_AREA)
nz2=pnoise(C,[(2,1),(4,0.6),(8,0.25)],142)
frames=[]
for f in range(32):
    v=ss(scroll(nz2,f*C/32*0.5,-f*C/32),0.45,0.95)*mist*0.7
    frames.append(np.dstack([v*0.55,v*0.85,v*0.35]))
atlas_add(frames,'art_uc_mist')
print('horde capitals done')
