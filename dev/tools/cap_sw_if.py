import sys; sys.path.insert(0,'/home/claude/tools')
from scene_common import *
from scipy import ndimage
C=256
# ===== STORMWIND =====
t=load('sw.png'); h=cv2.cvtColor(t,cv2.COLOR_RGB2HSV)
blue=(h[...,0]>205)&(h[...,0]<240)&(h[...,1]>0.55)&(t[...,2]>0.35)
gold=(h[...,0]>25)&(h[...,0]<55)&(h[...,1]>0.4)&(t.max(2)>0.35)
boxes=[]
for (x,y,w,hh),name in [((126,410,87,296),'a'),((802,421,82,266),'b'),((680,509,45,184),'c'),((293,521,49,190),'d')]:
    reg=np.zeros((1024,1024),bool); reg[y-2:y+hh+14,x-6:x+w+6]=True
    m=reg&(blue|gold)
    m=cv2.morphologyEx(m.astype(np.uint8),cv2.MORPH_CLOSE,np.ones((7,7),np.uint8))
    n,lab,st,_=cv2.connectedComponentsWithStats(m); m=lab==(1+np.argmax(st[1:,4]))
    m=ndimage.binary_fill_holes(m)
    ys,xs=np.nonzero(m)
    bx=(int(xs.min()-10),int(ys.min()-2),int(xs.max()+12),int(ys.max()+6))
    cw,ch=(128,256) if w>60 else (64,256)
    t=banner_flip(t,m,bx,'art_sw_banner_'+name,amp=9 if w>60 else 6,cell=(cw,ch))
    boxes.append((name,bx))
save_rgba(t,base_alpha(t),'art_sw_base')
print(boxes)
# ===== IRONFORGE =====
t=load('if.png'); a=base_alpha(t)
save_rgba(t,a,'art_if_base')
yy_,xx_=np.mgrid[0:1024,0:1024].astype(np.float32)
# snow blowing across the mountainside and ledges
k=C/1024
rng=np.random.default_rng(101); st_=np.zeros((C,C),np.float32)
for _ in range(600):
    x=rng.random()*C; y=rng.random()*C; L=rng.integers(5,16)
    cv2.line(st_,(int(x),int(y)),(int(x+L),int(y+L*0.15)),float(0.3+0.7*rng.random()),1)
st_=cv2.GaussianBlur(st_,(0,0),0.9)
nz=pnoise(C,[(3,1),(6,0.5)],102)
area=cv2.resize(a*(1-ss(yy_,700,820))*np.clip((t.mean(2)-0.25)*3,0,1),(C,C),interpolation=cv2.INTER_AREA)
frames=[]
for f in range(32):
    v=np.clip(scroll(st_,f*C/32,0)*0.8*ss(scroll(nz,f*C/32,0),0.35,0.8),0,1)*area
    frames.append(np.dstack([v*0.92,v*0.96,v]))
atlas_add(frames,'art_if_snow')
# warm breath of the forge rolling out of the doorway and down the stairs
door=np.zeros((1024,1024),np.float32); cv2.ellipse(door,(512,720),(120,140),0,0,360,1.0,-1)
door=cv2.GaussianBlur(door,(0,0),25)*a
dS=cv2.resize(door,(C,C),interpolation=cv2.INTER_AREA)
nz2=pnoise(C,[(3,1),(6,0.6)],103)
frames=[]
for f in range(32):
    v=ss(scroll(nz2,0,f*C/32),0.4,0.9)*dS
    frames.append(np.dstack([v*1.0,v*0.55,v*0.2])*0.8)
atlas_add(frames,'art_if_heat')
print('if done')
