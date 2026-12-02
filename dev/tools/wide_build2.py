# Wide paintings, batch 2: Ironforge, Undercity, Redridge (2048x1024 working canvas)
import sys; sys.path.insert(0,'/home/claude/tools')
from scene_common import *
C=256
def roll2(img,dx,dy=0): return np.roll(np.roll(img,int(round(dx)),axis=1),int(round(dy)),axis=0)
def atlas2(frames,path):   # 8x4 atlas of 512x256 cells (2:1)
    ch,cw=frames[0].shape[:2]; A=np.zeros((4*ch,8*cw,3),np.float32)
    for f,fr in enumerate(frames):
        r,c=divmod(f,8); A[r*ch:(r+1)*ch,c*cw:(c+1)*cw]=fr
    save_add(A,path)
def grid(H=1024,W=2048): return np.mgrid[0:H,0:W].astype(np.float32)
# ---- Ironforge: heat rolling out of the doors, snow streaming across
t=load('if.png'); a=base_alpha(t); save_rgba(t,a,'art_ifW_base')
yy2,xx2=grid()
door=np.exp(-(((xx2-1145)/170)**2+((yy2-720)/150)**2))*a
dS=cv2.resize(door,(C*2,C),interpolation=cv2.INTER_AREA)
nz=cv2.resize(pnoise(C,[(3,1),(6,0.6)],301),(C*2,C))
atlas2([np.dstack([v,v*0.55,v*0.2])*0.8 for v in [ss(roll2(nz,0,-f*C/32),0.4,0.9)*dS for f in range(32)]],'art_ifW_heat')
rng=np.random.default_rng(302); st=np.zeros((C,C*2),np.float32)
for _ in range(1200):
    x=rng.random()*C*2; y=rng.random()*C; L=rng.integers(5,16)
    cv2.line(st,(int(x),int(y)),(int(x+L),int(y+L*0.2)),float(0.3+0.7*rng.random()),1)
st=cv2.GaussianBlur(st,(0,0),0.9)
area=cv2.resize(a*(1-ss(yy2,640,800))*np.clip((t.mean(2)-0.25)*3,0,1),(C*2,C),interpolation=cv2.INTER_AREA)
nzs=cv2.resize(pnoise(C,[(3,1),(6,0.5)],303),(C*2,C))
atlas2([np.dstack([v*0.92,v*0.96,v]) for v in [np.clip(roll2(st,f*C*2/32)*0.8*ss(roll2(nzs,f*C*2/32),0.35,0.8),0,1)*area for f in range(32)]],'art_ifW_snow')
# ---- Undercity: slime flowing toward you in perspective, mist above
t=load('uc.png'); a=base_alpha(t); h=cv2.cvtColor(t,cv2.COLOR_RGB2HSV); save_rgba(t,a,'art_ucW_base')
yy2,xx2=grid()
slime=((yy2>560)&(h[...,0]>55)&(h[...,0]<100)&(h[...,1]>0.45)&(t[...,1]>0.3)).astype(np.float32)
sS=cv2.resize(cv2.GaussianBlur(slime,(0,0),2)*a,(C*2,C),interpolation=cv2.INTER_AREA)
ys_,xs_=np.mgrid[0:C,0:C*2].astype(np.float32); k=C/1024
vp=(1024*k,560*k); depth=40.0/np.maximum(ys_-vp[1],1)
nz=pnoise(C,[(4,1),(8,0.6),(16,0.3)],311)
fr=[]
for f in range(32):
    U=((xs_-vp[0])*depth*6)%C; V=(depth*C*1.5-f*C/32)%C
    n_=cv2.remap(nz,U.astype(np.float32),V.astype(np.float32),cv2.INTER_LINEAR,borderMode=cv2.BORDER_WRAP)
    v=ss(n_,0.5,0.9)*sS; fr.append(np.dstack([v*0.6,v,v*0.25])*1.1)
atlas2(fr,'art_ucW_slime')
mist=cv2.resize(a*np.exp(-((yy2-620)/90)**2)+a*ss(yy2,680,1000)*0.6,(C*2,C),interpolation=cv2.INTER_AREA)
nz2=cv2.resize(pnoise(C,[(2,1),(4,0.6),(8,0.25)],312),(C*2,C))
atlas2([np.dstack([v*0.55,v*0.85,v*0.35]) for v in [ss(roll2(nz2,f*C*2/32*0.5,-f*C/32),0.45,0.95)*mist*0.7 for f in range(32)]],'art_ucW_mist')
# ---- Redridge: light dancing on the lake
t=load('rr.png'); a=base_alpha(t); h=cv2.cvtColor(t,cv2.COLOR_RGB2HSV); save_rgba(t,a,'art_rrW_base')
yy2,xx2=grid()
water=((yy2>540)&(h[...,0]>185)&(h[...,0]<240)&(h[...,1]>0.25)&(t.max(2)>0.3)).astype(np.float32)
wS=cv2.resize(cv2.GaussianBlur(water,(0,0),3)*a,(C*2,C),interpolation=cv2.INTER_AREA)
nzw=pnoise(C,[(8,1),(16,0.6)],321); nzw=cv2.resize(cv2.resize(nzw,(C,C//3)),(C*2,C))
atlas2([np.dstack([v,v*0.8,v*0.55])*0.8 for v in [ss(roll2(nzw,f*C*2/32)*0.5+roll2(nzw,-f*C*2/32,C//2)*0.5,0.62,0.9)*wS for f in range(32)]],'art_rrW_water')
print('done')
