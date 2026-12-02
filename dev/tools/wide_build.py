# Builds the wide (2:1) paintings: Stormwind and Orgrimmar panoramas, and Durotar.
# Sources: dev/art-src/wide_*.png (resized to a 2048x1024 working canvas).
import sys; sys.path.insert(0,'/home/claude/tools')
from scene_common import *
from scipy import ndimage
C=256
def wide_src(f): return load(f)  # already 2048x1024
def banners(t, boxes, prefix, test):
    out=[]
    h=cv2.cvtColor(t,cv2.COLOR_RGB2HSV)
    for i,(x0,y0,x1,y1) in enumerate(boxes):
        reg=np.zeros(t.shape[:2],bool); reg[y0:y1,x0:x1]=True
        m=reg&test(t,h)
        m=cv2.morphologyEx(m.astype(np.uint8),cv2.MORPH_CLOSE,np.ones((7,7),np.uint8))
        n,lab,st,_=cv2.connectedComponentsWithStats(m); m=lab==(1+np.argmax(st[1:,4]))
        m=ndimage.binary_fill_holes(m)
        ys,xs=np.nonzero(m); bx=(int(xs.min()-10),int(ys.min()-2),int(xs.max()+12),int(ys.max()+6))
        w=bx[2]-bx[0]
        t=banner_flip(t,m,bx,'%s_%d'%(prefix,i),amp=9 if w>70 else 6,cell=(128,256) if w>70 else (64,128))
        out.append(bx)
    return t,out
# ---- Stormwind
t=wide_src('sw.png')
blue=lambda t,h:((h[...,0]>200)&(h[...,0]<245)&(h[...,1]>0.5)&(t[...,2]>0.3))|((h[...,0]>25)&(h[...,0]<55)&(h[...,1]>0.4)&(t.max(2)>0.35))
t,b=banners(t,[(631,405,730,725),(1308,416,1402,700),(1186,508,1243,712),(799,516,859,718)],'art_swW_banner',blue)
save_rgba(t,base_alpha(t),'art_swW_base'); print('sw',b)
# ---- Orgrimmar
t=wide_src('og.png')
red=lambda t,h:((h[...,0]<16)|(h[...,0]>344))&(h[...,1]>0.5)&(t[...,0]>0.3)|((t.max(2)<0.2))
t,b=banners(t,[(724,526,790,694),(1408,551,1460,690),(1529,641,1566,744)],'art_ogW_banner',red)
a=base_alpha(t); save_rgba(t,a,'art_ogW_base'); print('og',b)
H_,W_=t.shape[:2]; yy2,xx2=np.mgrid[0:H_,0:W_].astype(np.float32)
dust=cv2.resize(a*ss(yy2,560,760),(C*2,C),interpolation=cv2.INTER_AREA)
nz=pnoise(C,[(2,1),(4,0.6),(8,0.3)],221); nz=cv2.resize(nz,(C*2,C))
def scroll2(img,dx):
    return np.roll(img,int(round(dx)),axis=1)
frames=[]
for f in range(32):
    v=ss(scroll2(nz,f*C*2/32),0.5,0.95)*dust*0.6
    frames.append(np.dstack([v,v*0.6,v*0.4]))
atlas_add(frames,'art_ogW_dust')
# ---- Durotar
t=wide_src('du.png'); a=base_alpha(t)
save_rgba(t,a,'art_duW_base')
# the tattered flag on the tower flutters (free end to the left)
x0,y0,x1,y1=995,236,1190,430
crop=t[y0:y1,x0:x1]; H,W=crop.shape[:2]
gy,gx=np.mgrid[0:H,0:W].astype(np.float32)
u=1-gx/W
feather=ss(np.minimum.reduce([gx,W-1-gx,gy,H-1-gy]),0,12)
frames=[]
for f in range(32):
    ph=2*np.pi*f/32
    dy=8*u**1.3*np.sin(2*np.pi*1.4*u-ph)
    dx=3*u**1.5*np.sin(2*np.pi*1.1*u-ph+1)
    o=cv2.remap(crop,(gx-dx).astype(np.float32),(gy-dy).astype(np.float32),cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT)
    frames.append(np.dstack([o,feather]))
A=np.zeros((4*128,8*128,4),np.float32)
for f,fr in enumerate(frames):
    r,c=divmod(f,8); A[r*128:(r+1)*128,c*128:(c+1)*128]=cv2.resize(fr,(128,128),interpolation=cv2.INTER_AREA)
save_rgba(A[...,:3],A[...,3],'art_duW_flag')
H_,W_=t.shape[:2]; yy2,xx2=np.mgrid[0:H_,0:W_].astype(np.float32)
dust=cv2.resize(a*ss(yy2,520,700),(C*2,C),interpolation=cv2.INTER_AREA)
nz=cv2.resize(pnoise(C,[(2,1),(4,0.6),(8,0.3)],231),(C*2,C))
frames=[]
for f in range(32):
    v=ss(scroll2(nz,-f*C*2/32),0.5,0.95)*dust*0.65
    frames.append(np.dstack([v,v*0.65,v*0.42]))
atlas_add(frames,'art_duW_dust')
print('done')
