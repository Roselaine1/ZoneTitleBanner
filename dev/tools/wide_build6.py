# Wide hero pieces: Karazhan and Gadgetzan panoramas (2048x1024 working canvas)
import sys; sys.path.insert(0,'/home/claude/tools')
from scene_common import *
C=256
def roll2(img,dx,dy=0): return np.roll(np.roll(img,int(round(dx)),axis=1),int(round(dy)),axis=0)
def atlas2(frames,path):
    ch,cw=frames[0].shape[:2]; A=np.zeros((4*ch,8*cw,3),np.float32)
    for f,fr in enumerate(frames):
        r,c=divmod(f,8); A[r*ch:(r+1)*ch,c*cw:(c+1)*cw]=fr
    save_add(A,path)
yy,xx=np.mgrid[0:1024,0:2048].astype(np.float32)
# ================= KARAZHAN =================
t=load('kz.png'); R,G,B=t[...,0],t[...,1],t[...,2]; lum=t.max(2); a=base_alpha(t)
save_rgba(t,a,'art_kzW_base')
mcx,mcy,mr=1024,329,109
disc=np.sqrt((xx-mcx)**2+(yy-mcy)**2)
moonm=(lum>0.55)&(disc<mr+2)
mmask=cv2.GaussianBlur(moonm.astype(np.float32),(0,0),2)
halo=np.exp(-np.maximum(disc-mr,0)/50.0)*(disc>mr-4)*0.35
moonL=t*mmask[...,None]*0.8+np.array([0.55,0.62,0.85])*halo[...,None]*(1-mmask[...,None])
save_add(cv2.resize(moonL,(1024,512),interpolation=cv2.INTER_AREA),'art_kzW_moon')
wins=[(1022,543),(1041,632),(1041,680),(1040,737),(1058,738),(1022,311),(1023,378),(1039,380),(1007,379),(1043,313)]
wm=np.zeros((1024,2048),np.float32)
gn=G-np.maximum(R,B*0.85)
for (x,y) in wins:
    reg=np.zeros_like(wm); cv2.circle(reg,(x,y),9,1.0,-1)
    wm=np.maximum(wm,reg*((gn>0.04)&(G>0.28)))
wm=cv2.dilate(wm,np.ones((3,3)))
core=cv2.GaussianBlur(wm,(0,0),1.2); glow=cv2.GaussianBlur(wm,(0,0),8)*2.5
winL=np.array([0.35,1.0,0.25])*np.clip(core+glow*0.6,0,1)[...,None]+np.array([0.8,1,0.7])*core[...,None]*0.5
save_add(cv2.resize(winL,(1024,512),interpolation=cv2.INTER_AREA),'art_kzW_windows')
mist=((B-R)>0.08)&(B>0.36)&(disc>mr+6)&(yy>380)
mistA=cv2.GaussianBlur(cv2.dilate(mist.astype(np.uint8),np.ones((9,9),np.uint8)).astype(np.float32),(0,0),16)
mistA=np.clip(mistA/(mistA.max()*0.45+1e-6),0,1)*a
mS=cv2.resize(mistA,(C*2,C),interpolation=cv2.INTER_AREA)
nz=cv2.resize(pnoise(C,[(3,1),(6,0.6),(11,0.3)],601),(C*2,C)); nz2=cv2.resize(pnoise(C,[(4,1),(8,0.5)],602),(C*2,C))
atlas2([np.array([0.62,0.72,0.95])*(ss(roll2(nz,0,f*C/32)*0.65+roll2(nz2,-f*C*2/32,f*C*2/32)*0.45,0.45,0.95)*mS)[...,None]*0.9 for f in range(32)],'art_kzW_mist')
print('kz done')
# ================= GADGETZAN =================
t=load('gz.png'); h=cv2.cvtColor(t,cv2.COLOR_RGB2HSV); Hh,S,V=h[...,0],h[...,1],h[...,2]; lum=t.max(2)
HX,HY,SC_=1147,352,1.22
dx,dy=xx-HX,HY-yy; r=np.sqrt(dx*dx+dy*dy)
rect=np.zeros_like(r,bool)
for A_ in (134,49,226,322):
    an=np.radians(A_); ux,uy=np.cos(an),np.sin(an)
    along=dx*ux+dy*uy; perp=-dx*uy+dy*ux
    rect|=(along>14*SC_)&(along<144)&(np.abs(perp)<np.where(along<51,13,30))
rect|=r<44
hole0=cv2.dilate(rect.astype(np.uint8),np.ones((3,3),np.uint8))
bg=cv2.inpaint((t*255).astype(np.uint8),hole0,15,cv2.INPAINT_TELEA).astype(np.float32)/255
bg=np.where(hole0[...,None]>0,cv2.GaussianBlur(bg,(0,0),4),bg)
diff=np.abs(t-bg).max(2)
sailA=ss(diff,0.07,0.16)*cv2.GaussianBlur(rect.astype(np.float32),(0,0),1.0)
sailA=np.minimum(cv2.morphologyEx(sailA,cv2.MORPH_CLOSE,np.ones((9,9),np.uint8)),cv2.GaussianBlur(rect.astype(np.float32),(0,0),1.0))
R0=150
crop=lambda im:im[HY-R0:HY+R0,HX-R0:HX+R0]
save_rgba(cv2.resize(crop(t),(256,256),interpolation=cv2.INTER_AREA),cv2.resize(crop(sailA),(256,256),interpolation=cv2.INTER_AREA),'art_gzW_sails')
# flag
FB=(878,62,1004,146)
fbox=np.zeros_like(lum,bool); fbox[FB[1]:FB[3],FB[0]+6:FB[2]]=True
flag=fbox&(S>0.55)&(V>0.25)
flag=cv2.morphologyEx(flag.astype(np.uint8),cv2.MORPH_CLOSE,np.ones((5,5),np.uint8)).astype(bool)
n,lab,st,_=cv2.connectedComponentsWithStats(flag.astype(np.uint8)); flag=lab==(1+np.argmax(st[1:,4]))
flag=cv2.morphologyEx(flag.astype(np.uint8),cv2.MORPH_CLOSE,np.ones((9,9),np.uint8)).astype(bool)
ys,xs=np.nonzero(flag)
fh=cv2.dilate(flag.astype(np.uint8),np.ones((5,5),np.uint8))
base_rgb=cv2.inpaint((t*255).astype(np.uint8),fh,9,cv2.INPAINT_TELEA).astype(np.float32)/255
base_rgb=np.where(hole0[...,None]>0,bg,base_rgb)
save_rgba(base_rgb,base_alpha(t),'art_gzW_base')
fx0,fy0,fx1,fy1=xs.min()-4,ys.min()-14,xs.max()+10,ys.max()+14
fc=cv2.resize(np.dstack([t,cv2.GaussianBlur(flag.astype(np.float32),(0,0),0.7)])[fy0:fy1,fx0:fx1],(128,64),interpolation=cv2.INTER_AREA)
gy,gx=np.mgrid[0:64,0:128].astype(np.float32); Af=np.zeros((256,1024,4),np.float32)
for f in range(32):
    ph=2*np.pi*f/32; u=gx/128
    amp=u*u*64*0.12+u*64*0.03
    o=cv2.remap(fc,(gx+u*128*0.04*np.sin(u*2*np.pi*1.4-ph+1)).astype(np.float32),(gy-amp*np.sin(u*2*np.pi*1.4-ph)).astype(np.float32),cv2.INTER_LINEAR,borderMode=cv2.BORDER_CONSTANT,borderValue=0)
    o[...,:3]=np.clip(o[...,:3]*(1+0.22*np.cos(u*2*np.pi*1.4-ph)*u)[...,None],0,1)
    rr_,cc_=divmod(f,8); Af[rr_*64:(rr_+1)*64,cc_*128:(cc_+1)*128]=o
save_rgba(Af[...,:3],Af[...,3],'art_gzW_flag')
print('flag box',(int(fx0),int(fy0),int(fx1),int(fy1)))
# lit windows
win=(S>0.72)&(V>0.5)&(Hh>18)&(Hh<45)&(yy>360)&(yy<820)
n,lab,st,cen=cv2.connectedComponentsWithStats(win.astype(np.uint8))
keep=[i for i in range(1,n) if 6<=st[i,4]<=400]
wmk=np.isin(lab,keep).astype(np.float32)
winL=t*cv2.GaussianBlur(wmk,(0,0),1)[...,None]*1.2+np.array([1,0.6,0.2])*cv2.GaussianBlur(wmk,(0,0),6)[...,None]*1.6
save_add(cv2.resize(winL,(1024,512),interpolation=cv2.INTER_AREA),'art_gzW_windows')
wins=sorted([(int(cen[i][0]),int(cen[i][1]),int(st[i,4])) for i in keep],key=lambda w:-w[2])[:6]
print('gz windows',[(w[0],w[1]) for w in wins])
# sun rays masked to the bright sky
SX,SY=1020,430; k=C/1024
skyM=cv2.GaussianBlur(ss(V,0.55,0.8)*(yy<700)*(1-wmk),(0,0),3)
skyS=cv2.resize(skyM,(C*2,C),interpolation=cv2.INTER_AREA)
cy_,cx_=np.mgrid[0:C,0:C*2].astype(np.float32)
rr=np.sqrt((cx_-SX*k)**2+(cy_-SY*k)**2); aa=np.arctan2(cy_-SY*k,cx_-SX*k)
fr=[]
for f in range(32):
    rot=(2*np.pi/12)*f/32
    ray=(0.5+0.5*np.cos(12*(aa-rot)))**6*0.7+(0.5+0.5*np.cos(12*(aa+rot*0.5)+1.7))**10*0.3
    v=ray*np.exp(-rr/(190*k))*skyS; fr.append(np.array([1,0.8,0.45])*v[...,None])
atlas2(fr,'art_gzW_rays')
# blowing sand across the dunes in front
dune=cv2.GaussianBlur((ss(V,0.4,0.6)*(yy>700)*(yy<1000)).astype(np.float32),(0,0),6)
dS=cv2.resize(dune,(C*2,C),interpolation=cv2.INTER_AREA)
rng=np.random.default_rng(611); st2=np.zeros((C,C*2),np.float32)
for _ in range(1800):
    x=rng.random()*C*2; y=rng.random()*C; L=rng.integers(6,22)
    cv2.line(st2,(int(x),int(y)),(int(x+L),int(y-L*0.12)),float(0.3+0.7*rng.random()),1)
st2=cv2.GaussianBlur(st2,(0,0),sigmaX=1.2,sigmaY=0.6)
gust=cv2.resize(pnoise(C,[(2,1),(3,0.5)],612),(C*2,C))
atlas2([np.array([1,0.85,0.6])*(np.clip(roll2(st2,f*C*2/32)*0.9+ss(roll2(gust,f*C*2/32),0.55,0.85)*0.5,0,1)*dS)[...,None]*0.9 for f in range(32)],'art_gzW_sand')
# smoke from the two stacks, drifting up and right
BX,BY,BS=1260,250,220; Cc=128; kk=Cc/BS
stacks=[((1288,377),1.22),((1328,425),0.9)]
rng=np.random.default_rng(613)
puffs=[[(rng.random()*1000,rng.uniform(0.8,1.2),rng.uniform(-1,1)) for _ in range(9)] for _ in stacks]
ys2,xs2=np.mgrid[0:Cc,0:Cc].astype(np.float32)
def noise(seed):
    rr2=np.random.default_rng(int(seed)); return cv2.resize(rr2.random((16,16)).astype(np.float32),(Cc,Cc),interpolation=cv2.INTER_CUBIC)
NZ=[[noise(p[0]) for p in pl] for pl in puffs]
As=np.zeros((4*Cc,8*Cc,4),np.float32)
for f in range(32):
    Aa=np.zeros((Cc,Cc),np.float32)
    for si,((sx,sy),sc) in enumerate(stacks):
        for i,(seed,rs,wob) in enumerate(puffs[si]):
            s_=((i+f/32.0)/9)%1.0
            px=(sx-BX+(s_*22+s_*s_*70)*sc+wob*6*s_)*kk; py=(sy-BY-(s_*125)*sc)*kk
            rad=(5+30*s_)*sc*rs*kk; al=np.clip(s_/0.08,0,1)*(1-s_)**1.3*0.85
            d=np.sqrt((xs2-px)**2+(ys2-py)**2)/max(rad,0.5)
            blob=np.clip(1-d,0,1)**1.5*(0.6+0.6*NZ[si][i])
            Aa=1-(1-Aa)*(1-np.clip(blob*al,0,1))
    Aa=cv2.GaussianBlur(Aa,(0,0),1.0)
    rr_,cc_=divmod(f,8); As[rr_*Cc:(rr_+1)*Cc,cc_*Cc:(cc_+1)*Cc]=np.dstack([np.full_like(Aa,0.24),np.full_like(Aa,0.19),np.full_like(Aa,0.17),Aa])
save_rgba(As[...,:3],As[...,3],'art_gzW_smoke')
print('gz done')
