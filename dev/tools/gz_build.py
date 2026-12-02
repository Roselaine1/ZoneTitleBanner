import numpy as np, cv2
from PIL import Image
M='/home/claude/build2/ZoneTitleBanner/media/'
t=np.asarray(Image.open('src.png').convert('RGB')).astype(np.float32)/255
h=cv2.cvtColor(t,cv2.COLOR_RGB2HSV); Hh,S,V=h[...,0],h[...,1],h[...,2]
lum=t.max(2); yy,xx=np.mgrid[0:1024,0:1024].astype(np.float32)
def ss(x,a,b):
    x=np.clip((x-a)/(b-a),0,1); return x*x*(3-2*x)
def save_rgba(rgb,a,path):
    Image.fromarray(np.dstack([(np.clip(rgb,0,1)*255+.5).astype(np.uint8),(np.clip(a,0,1)*255+.5).astype(np.uint8)]),'RGBA').save(path)
def save_add(img,path):
    rgb=(np.clip(img,0,1)*255+.5).astype(np.uint8)
    Image.fromarray(np.dstack([rgb,rgb.max(2)]),'RGBA').save(path)
def atlas(frames,path,mode='add'):
    n=len(frames); ch,cw=frames[0].shape[:2]; cols=8; rows=n//cols
    A=np.zeros((rows*ch,cols*cw,frames[0].shape[2]),np.float32)
    for f,fr in enumerate(frames):
        r,c=divmod(f,cols); A[r*ch:(r+1)*ch,c*cw:(c+1)*cw]=fr
    if mode=='add': save_add(A,path)
    else: save_rgba(A[...,:3],A[...,3],path)
    print(path.split('/')[-1],A.shape)
# ---------- windmill sails
HX,HY=613,368
dx,dy=xx-HX,HY-yy; r=np.sqrt(dx*dx+dy*dy); ang=np.degrees(np.arctan2(dy,dx))%360
rect=np.zeros_like(r,bool)
for A in (133,50,224,322):
    a=np.radians(A); ux,uy=np.cos(a),np.sin(a)
    along=dx*ux+dy*uy; perp=-dx*uy+dy*ux
    rect|=(along>14)&(along<104)&(np.abs(perp)<np.where(along<42,7,25))
rect|=r<36
# background estimate behind the sails, then matte the sails by how much they differ from it
hole0=cv2.dilate(rect.astype(np.uint8),np.ones((3,3),np.uint8))
bg=cv2.inpaint((t*255).astype(np.uint8),hole0,15,cv2.INPAINT_TELEA).astype(np.float32)/255
bgs=cv2.GaussianBlur(bg,(0,0),4); bg=np.where(hole0[...,None]>0,bgs,bg)
diff=np.abs(t-bg).max(2)
sailA=ss(diff,0.07,0.16)*cv2.GaussianBlur(rect.astype(np.float32),(0,0),1.0)
sailA=np.minimum(cv2.morphologyEx(sailA,cv2.MORPH_CLOSE,np.ones((9,9),np.uint8)),cv2.GaussianBlur(rect.astype(np.float32),(0,0),1.0))
sail=sailA>0.5
# the sails texture: square centred on the hub so it can spin in place
R0=112
crop=lambda im:im[HY-R0:HY+R0,HX-R0:HX+R0]
sails_rgb=cv2.resize(crop(t),(256,256),interpolation=cv2.INTER_AREA)
sails_a=cv2.resize(crop(sailA),(256,256),interpolation=cv2.INTER_AREA)
save_rgba(sails_rgb,sails_a,M+'art_gz_sails.tga')
# paint the sky back in behind the sails
hole=hole0.astype(bool)
# ---------- flag
FB=(392,128,492,196)
fbox=np.zeros_like(lum,bool); fbox[FB[1]:FB[3],FB[0]+6:FB[2]]=True
flag=fbox&(S>0.62)&(V>0.25)
flag=cv2.morphologyEx(flag.astype(np.uint8),cv2.MORPH_CLOSE,np.ones((5,5),np.uint8)).astype(bool)
n,lab,st,_=cv2.connectedComponentsWithStats(flag.astype(np.uint8))
flag=lab==(1+np.argmax(st[1:,4]))
flag=cv2.morphologyEx(flag.astype(np.uint8),cv2.MORPH_CLOSE,np.ones((9,9),np.uint8)).astype(bool)
ys,xs=np.nonzero(flag); print('flag bbox',xs.min(),xs.max(),ys.min(),ys.max())
hole=hole|cv2.dilate(flag.astype(np.uint8),np.ones((5,5),np.uint8))
fh=cv2.dilate(flag.astype(np.uint8),np.ones((5,5),np.uint8))
base_rgb=cv2.inpaint((t*255).astype(np.uint8),fh,9,cv2.INPAINT_TELEA).astype(np.float32)/255
base_rgb=np.where(hole0[...,None]>0,bg,base_rgb)
alpha=np.maximum(cv2.GaussianBlur(ss(lum,0.03,0.12),(0,0),3),ss(lum,0.05,0.10))
save_rgba(base_rgb,alpha,M+'art_gz_base.tga')
# flag flipbook: a travelling wave, stronger toward the free end
fx0,fy0,fx1,fy1=xs.min()-4,ys.min()-14,xs.max()+10,ys.max()+14
fc=np.dstack([t,cv2.GaussianBlur(flag.astype(np.float32),(0,0),0.7)])[fy0:fy1,fx0:fx1]
FH,FW=fc.shape[:2]; print('flag crop',fx0,fy0,fx1,fy1)
CW,CH=128,64
fc=cv2.resize(fc,(CW,CH),interpolation=cv2.INTER_AREA)
gy,gx=np.mgrid[0:CH,0:CW].astype(np.float32)
frames=[]
for f in range(32):
    ph=2*np.pi*f/32
    u=gx/CW
    amp=u*u*CH*0.12+u*CH*0.03
    sy=gy-amp*np.sin(u*2*np.pi*1.4-ph)
    sx=gx+u*CW*0.04*np.sin(u*2*np.pi*1.4-ph+1.0)
    o=cv2.remap(fc,sx.astype(np.float32),sy.astype(np.float32),cv2.INTER_LINEAR,borderMode=cv2.BORDER_CONSTANT,borderValue=0)
    # light catches the folds
    shade=1+0.22*np.cos(u*2*np.pi*1.4-ph)*u
    o[...,:3]=np.clip(o[...,:3]*shade[...,None],0,1)
    frames.append(o)
atlas(frames,M+'art_gz_flag.tga','blend')
# ---------- lit windows
win=(S>0.72)&(V>0.5)&(Hh>18)&(Hh<45)&(yy>380)&(yy<720)
n,lab,st,cen=cv2.connectedComponentsWithStats(win.astype(np.uint8))
keep=[i for i in range(1,n) if 6<=st[i,4]<=400]
wm=np.isin(lab,keep).astype(np.float32)
winL=t*cv2.GaussianBlur(wm,(0,0),1)[...,None]*1.2+np.array([1,0.6,0.2])*cv2.GaussianBlur(wm,(0,0),6)[...,None]*1.6
save_add(cv2.resize(winL,(512,512),interpolation=cv2.INTER_AREA),M+'art_gz_windows.tga')
wins=sorted([(int(cen[i][0]),int(cen[i][1]),int(st[i,4])) for i in keep],key=lambda w:-w[2])[:10]
print('windows',len(keep),[(w[0],w[1]) for w in wins])
# ---------- sun rays: rotate by one ray spacing per loop, masked to the bright sky
SX,SY=520,445
skyM=ss(V,0.55,0.8)*(yy<640)*(1-wm)
skyM=cv2.GaussianBlur(skyM,(0,0),3)
NR=12; C=256; k=C/1024
cy_,cx_=np.mgrid[0:C,0:C].astype(np.float32)
rr=np.sqrt((cx_-SX*k)**2+(cy_-SY*k)**2); aa=np.arctan2(cy_-SY*k,cx_-SX*k)
skyS=cv2.resize(skyM,(C,C),interpolation=cv2.INTER_AREA)
frames=[]
for f in range(32):
    rot=(2*np.pi/NR)*f/32
    ray=(0.5+0.5*np.cos(NR*(aa-rot)))**6*0.7+(0.5+0.5*np.cos(NR*(aa+rot*0.5)+1.7))**10*0.3
    v=ray*np.exp(-rr/(150*k))*skyS
    frames.append(np.array([1,0.8,0.45])*v[...,None])
atlas(frames,M+'art_gz_rays.tga')
# ---------- blowing sand across the dunes in front: periodic streaks scrolled sideways
dune=ss(V,0.4,0.6)*(yy>640)*(yy<900)
dune=cv2.GaussianBlur(dune.astype(np.float32),(0,0),6)
duneS=cv2.resize(dune,(C,C),interpolation=cv2.INTER_AREA)
rng=np.random.default_rng(11)
P=C; streak=np.zeros((P,P),np.float32)
for _ in range(900):
    x=rng.random()*P; y=rng.random()*P; L=rng.integers(6,22)
    cv2.line(streak,(int(x),int(y)),(int(x+L),int(y-L*0.12)),float(0.3+0.7*rng.random()),1)
streak=cv2.GaussianBlur(streak,(0,0),sigmaX=1.2,sigmaY=0.6)
gust=np.zeros((P,P),np.float32)
for _ in range(14):
    cv2.ellipse(gust,(int(rng.random()*P),int(rng.random()*P)),(int(30+rng.random()*30),int(5+rng.random()*6)),-6,0,360,1.0,-1)
gust=cv2.GaussianBlur(gust,(0,0),8)
frames=[]
for f in range(32):
    sh=int(round(f*P/32))
    a1=np.roll(streak,sh,axis=1); a2=np.roll(gust,sh//1,axis=1)
    v=np.clip(a1*0.9+a2*0.5,0,1)*duneS
    frames.append(np.array([1,0.85,0.6])*v[...,None]*0.9)
atlas(frames,M+'art_gz_sand.tga')
np.save('wins.npy',np.array([(w[0],w[1]) for w in wins]))
dbg=t.copy(); dbg[sail]=[0,1,1]; dbg[flag]=[1,0,1]; dbg[wm>0]=[0,1,0]
Image.fromarray((dbg*255).astype(np.uint8)).resize((512,512)).save('dbg_masks.png')
Image.fromarray((base_rgb*255).astype(np.uint8)).crop((380,120,740,480)).save('dbg_inpaint.png')
