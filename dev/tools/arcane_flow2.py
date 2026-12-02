import numpy as np, cv2
from PIL import Image
D='/home/claude/art/arcane/'
src=np.asarray(Image.open(D+'src.png').convert('RGB')).astype(np.float32)/255
if src.shape[0]!=1024: src=cv2.resize(src,(1024,1024),interpolation=cv2.INTER_AREA)
soft=np.load(D+'wisp_soft.npy')
cy,cx=np.load(D+'centre.npy')
S=512; k=S/1024
layer=cv2.resize(src*soft[...,None],(S,S),interpolation=cv2.INTER_AREA)
# boost the tendril glow a little
layer=np.clip(layer*1.35,0,1)
ys,xs=np.mgrid[0:S,0:S].astype(np.float32)
dx,dy=xs-cx*k,ys-cy*k
r=np.sqrt(dx*dx+dy*dy)+1e-3; th=np.arctan2(dy,dx)
# radial window: fade in at the outer edge, fade out into the crystal
rin,rout=150*k,470*k
win=np.clip((r-rin)/(60*k),0,1)*np.clip((rout-r)/(90*k),0,1)
win=win*win*(3-2*win)
N=32; STRETCH=np.log(1.9); TWIST=0.55
def sample(p):
    rr=r*np.exp(STRETCH*p); tt=th-TWIST*p
    mx=(cx*k+rr*np.cos(tt)).astype(np.float32); my=(cy*k+rr*np.sin(tt)).astype(np.float32)
    return cv2.remap(layer,mx,my,cv2.INTER_LINEAR,borderMode=cv2.BORDER_CONSTANT,borderValue=0)
frames=[]
for f in range(N):
    acc=np.zeros_like(layer)
    for j in range(3):
        p=(f/N+j/3)%1.0
        acc+=sample(p)*(np.sin(np.pi*p)**2)/1.5
    frames.append(np.clip(acc*win[...,None]*3.2,0,1))
frames=np.array(frames)
np.save(D+'flow_frames32.npy',frames)
# atlas 8x4 of 256 cells -> 2048x1024
C=256; atlas=np.zeros((4*C,8*C,4),np.uint8)
for f,fr in enumerate(frames):
    c=cv2.resize(fr,(C,C),interpolation=cv2.INTER_AREA)
    rgb=(c*255+0.5).astype(np.uint8)
    a=rgb.max(axis=2)
    row,col=divmod(f,8)
    atlas[row*C:(row+1)*C,col*C:(col+1)*C,:3]=rgb
    atlas[row*C:(row+1)*C,col*C:(col+1)*C,3]=a
Image.fromarray(atlas,'RGBA').save('/home/claude/build2/ZoneTitleBanner/media/art_arcane_flow.tga')
print('ok',frames.max())
