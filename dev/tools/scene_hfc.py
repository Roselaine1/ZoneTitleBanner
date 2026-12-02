import sys; sys.path.insert(0,'/home/claude/tools')
from scene_common import *
yy,xx=np.mgrid[0:1024,0:1024].astype(np.float32)
C=256; k=C/1024
def radial(cx,cy,r0,r1):
    r=np.sqrt((xx-cx)**2+(yy-cy)**2); return 1-ss(r,r0,r1)
def fog(mask_img,seed,rgb,path,dx=-1,strength=0.85):
    mS=cv2.resize(mask_img,(C,C),interpolation=cv2.INTER_AREA)
    nz=pnoise(C,[(2,1),(4,0.6),(8,0.25)],seed)
    frames=[]
    for f in range(32):
        v=ss(scroll(nz,dx*f*C/32,0),0.4,0.95)*mS*strength
        frames.append(np.dstack([v*rgb[0],v*rgb[1],v*rgb[2]]))
    atlas_add(frames,path)
# ===== HAUNTED =====
t=load('haunted.png'); a=base_alpha(t)
save_rgba(t,a,'art_haunted_base')
band=np.exp(-((yy-700)/120)**2)*a
fog(band,71,(0.6,0.72,0.8),'art_haunted_fog')
# ===== FEL =====
t=load('fel.png'); a=base_alpha(t)
edge=np.minimum.reduce([xx-60,960-xx,yy-60,960-yy]); a*=ss(edge,0,70)
save_rgba(t,a,'art_fel_base')
h=cv2.cvtColor(t,cv2.COLOR_RGB2HSV)
veins=((t[...,1]>0.45)&(t[...,1]>t[...,0]*1.25)&(h[...,1]>0.45)&(yy>540)).astype(np.float32)
veins=cv2.morphologyEx(veins,cv2.MORPH_OPEN,np.ones((2,2),np.uint8))
vS=cv2.resize(cv2.GaussianBlur(veins,(0,0),1.2),(C,C),interpolation=cv2.INTER_AREA)
gS=cv2.resize(cv2.GaussianBlur(veins,(0,0),9),(C,C),interpolation=cv2.INTER_AREA)
# pulses travel up the veins toward the crystal
nz=pnoise(C,[(3,1),(6,0.6)],72); nz=cv2.resize(cv2.resize(nz,(C//2,C)),(C,C))
frames=[]
for f in range(32):
    hot=ss(scroll(nz,0,-f*C/32),0.45,0.9)
    v=vS*(0.3+0.9*hot); g=gS*(0.4+0.8*hot)*1.4
    frames.append(np.dstack([v*0.55+g*0.15,v*1.0+g*0.55,v*0.3+g*0.1]))
atlas_add(frames,'art_fel_veins')
haze=np.zeros((1024,1024),np.float32); cv2.ellipse(haze,(520,430),(360,190),0,0,360,1.0,-1)
haze=cv2.GaussianBlur(haze,(0,0),40)*a
fog(haze,73,(0.35,0.8,0.25),'art_fel_haze',dx=1,strength=0.7)
# ===== COAST =====
t=load('coast.png'); a=base_alpha(t)
save_rgba(t,a,'art_coast_base')
lum=t.max(2); h=cv2.cvtColor(t,cv2.COLOR_RGB2HSV)
foam=((yy>660)&(lum>0.62)&(h[...,1]<0.3)).astype(np.float32)
foamD=cv2.GaussianBlur(cv2.dilate(foam,np.ones((9,9),np.uint8)),(0,0),6)
fS=cv2.resize(foamD*a,(C,C),interpolation=cv2.INTER_AREA)
fcore=cv2.resize(cv2.GaussianBlur(foam,(0,0),1.5)*a,(C,C),interpolation=cv2.INTER_AREA)
nzf=pnoise(C,[(5,1),(10,0.6),(20,0.3)],74)
frames=[]
for f in range(32):
    u=2*np.pi*f/32
    surge=0.5+0.5*np.sin(u)               # waves surge in and fall back
    n=scroll(nzf,0,-f*C/32)
    v=np.clip(fS*ss(n,0.5-0.25*surge,0.85)*(0.4+0.9*surge)+fcore*0.35*surge,0,1)
    frames.append(np.dstack([v,v,v])*0.9)
atlas_add(frames,'art_coast_foam')
# glitter on the sea under the sun
sea=((yy>680)&(xx>560)).astype(np.float32)*np.exp(-((xx-780)/150)**2)*np.exp(-((yy-700)/60)**2)
sS=cv2.resize(sea*a,(C,C),interpolation=cv2.INTER_AREA)
nzg=pnoise(C,[(16,1),(32,0.6)],75); nzg=cv2.resize(cv2.resize(nzg,(C,C//4)),(C,C))
frames=[]
for f in range(32):
    v=ss(scroll(nzg,f*C/32,0)*0.5+scroll(nzg,-f*C/32,C/3)*0.5,0.62,0.85)*sS
    frames.append(np.dstack([v,v*0.85,v*0.5])*1.2)
atlas_add(frames,'art_coast_glitter')
# a lighthouse beam: bright at the lamp, widening and fading outward (drawn pointing right)
bw,bh=512,128; by,bx=np.mgrid[0:bh,0:bw].astype(np.float32)
u=bx/bw; half=6+u*52
cone=np.exp(-((by-bh/2)/half)**2)*(1-u)**1.3*ss(u,0,0.03)
core=np.exp(-((by-bh/2)/(3+u*10))**2)*(1-u)**2*0.6
v=np.clip(cone*0.8+core,0,1)
save_rgba(np.dstack([np.ones_like(v),np.ones_like(v)*0.95,np.ones_like(v)*0.8]),v,'art_coast_beam')
print('done')
