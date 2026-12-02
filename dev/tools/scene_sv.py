import sys; sys.path.insert(0,'/home/claude/tools')
from scene_common import *
yy,xx=np.mgrid[0:1024,0:1024].astype(np.float32)
C=256; k=C/1024
def radial(cx,cy,r0,r1):
    r=np.sqrt((xx-cx)**2+(yy-cy)**2); return 1-ss(r,r0,r1)
# ================= SWAMP =================
t=load('swamp.png')
sig=np.zeros((1024,1024),np.uint8); sig[845:895,615:745]=1
t=cv2.inpaint((t*255).astype(np.uint8),sig,7,cv2.INPAINT_TELEA).astype(np.float32)/255
a=base_alpha(t)*radial(511.5,511,330,390)
save_rgba(t,a,'art_swamp_base')
aS=cv2.resize(a,(C,C),interpolation=cv2.INTER_AREA)
# low fog rolling over the water
band=np.exp(-((yy-520)/110)**2)*a
bS=cv2.resize(band,(C,C),interpolation=cv2.INTER_AREA)
nz=pnoise(C,[(2,1),(4,0.6),(8,0.25)],41)
frames=[]
for f in range(32):
    v=ss(scroll(nz,-f*C/32,0),0.4,0.95)*bS*0.85
    frames.append(np.dstack([v*0.62,v*0.78,v*0.74]))
atlas_add(frames,'art_swamp_fog')
# ripples spreading over the still water, each looping seamlessly
water=((yy>560)&(t.max(2)<0.45)).astype(np.float32)*a
rng=np.random.default_rng(8)
rip=[]
while len(rip)<9:
    x,y=rng.uniform(250,800),rng.uniform(600,830)
    if water[int(y),int(x)]>0.8: rip.append((x*k,y*k,rng.random(),rng.uniform(14,26)*k))
ys,xs=np.mgrid[0:C,0:C].astype(np.float32)
frames=[]
for f in range(32):
    acc=np.zeros((C,C),np.float32)
    for (x,y,ph,R) in rip:
        u=(f/32+ph)%1.0
        rr=np.sqrt((xs-x)**2+((ys-y)*3.2)**2)
        for lag in (0,0.18):
            uu=u-lag
            if uu<=0: continue
            rad=R*uu
            acc+=np.exp(-((rr-rad)/1.1)**2)*(1-uu)**1.5*(np.sin(np.pi*min(1,uu/0.08)))
    v=np.clip(acc*0.7,0,1)*cv2.resize(water,(C,C))
    frames.append(np.dstack([v*0.7,v*0.85,v*0.8]))
atlas_add(frames,'art_swamp_ripples')
print('swamp done')
# ================= VOLCANO =================
t=load('volcano.png')
a=base_alpha(t)*radial(512,512,300,330)
save_rgba(t,a,'art_volcano_base')
h=cv2.cvtColor(t,cv2.COLOR_RGB2HSV)
lava=(t[...,0]>0.6)&(h[...,1]>0.55)&(yy>430)
lava=cv2.morphologyEx(lava.astype(np.uint8),cv2.MORPH_OPEN,np.ones((2,2),np.uint8)).astype(np.float32)
lavaS=cv2.resize(cv2.GaussianBlur(lava,(0,0),1.2)*a,(C,C),interpolation=cv2.INTER_AREA)
glowS=cv2.resize(cv2.GaussianBlur(lava,(0,0),8)*a,(C,C),interpolation=cv2.INTER_AREA)
tS=cv2.resize(t,(C,C),interpolation=cv2.INTER_AREA)
nzv=pnoise(C,[(3,1),(6,0.6),(12,0.3)],51)
nzv=cv2.resize(cv2.resize(nzv,(C//2,C)),(C,C))   # stretch along the flow (toward the viewer)
frames=[]
for f in range(32):
    n=scroll(nzv,0,f*C/32)
    hot=ss(n,0.45,0.9)
    v=lavaS*hot
    col=np.dstack([np.minimum(1,tS[...,0]*1.1),np.minimum(1,tS[...,1]*1.2+0.15),tS[...,2]*0.6])*v[...,None]
    col+=np.array([1,0.45,0.1])*(glowS*(0.25+0.5*hot))[...,None]*0.5
    frames.append(col)
atlas_add(frames,'art_volcano_lava')
print('volcano done')
for f,nm in [('art_swamp_base','swamp'),('art_volcano_base','volcano')]:
    im=Image.open(M+f+'.tga'); bg=Image.new('RGBA',im.size,(0,0,0,255)); bg.alpha_composite(im); bg.convert('RGB').resize((400,400)).save('dbg_'+nm+'.png')
