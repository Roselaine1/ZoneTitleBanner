# Seven zone-specific wide forests: Elwynn, Hillsbrad, Feralas (sunlit); Ashenvale, Teldrassil, Darkshore, Moonglade (moonlit)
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
def small(m): return cv2.resize(m.astype(np.float32),(C*2,C),interpolation=cv2.INTER_AREA)
def water_flip(t,a,path,ymin,rgb,hue=(170,250),seed=1,flow=0):
    h=cv2.cvtColor(t,cv2.COLOR_RGB2HSV)
    w=((yy>ymin)&(h[...,0]>hue[0])&(h[...,0]<hue[1])&(h[...,1]>0.12)&(t.max(2)>0.18)).astype(np.float32)
    w=cv2.morphologyEx(w,cv2.MORPH_OPEN,np.ones((5,5),np.uint8))
    wS=small(cv2.GaussianBlur(w,(0,0),3)*a)
    nz=cv2.resize(cv2.resize(pnoise(C,[(8,1),(16,0.6)],seed),(C,C//3)),(C*2,C))
    fr=[]
    for f in range(32):
        if flow: v=ss(roll2(nz,0,f*C/32),0.6,0.9)*wS
        else: v=ss(roll2(nz,f*C*2/32)*0.5+roll2(nz,-f*C*2/32,C//2)*0.5,0.62,0.9)*wS
        fr.append(np.array(rgb)*v[...,None]*0.85)
    atlas2(fr,path)
def mist_flip(a,path,blobs,rgb,seed,strength=0.7):
    m=np.zeros((1024,2048),np.float32)
    for (cx,cy,rx,ry) in blobs: cv2.ellipse(m,(cx,cy),(rx,ry),0,0,360,1.0,-1)
    mS=small(cv2.GaussianBlur(m,(0,0),40)*a)
    nz=cv2.resize(pnoise(C,[(2,1),(4,0.6),(8,0.25)],seed),(C*2,C))
    atlas2([np.array(rgb)*(ss(roll2(nz,f*C*2/32*0.5),0.4,0.95)*mS*strength)[...,None] for f in range(32)],path)
def falls_flip(t,a,path,boxes,seed):
    lum=t.max(2); h=cv2.cvtColor(t,cv2.COLOR_RGB2HSV); m=np.zeros_like(lum)
    for (x0,y0,x1,y1) in boxes: m[y0:y1,x0:x1]=1
    fall=(m>0)&(lum>0.55)&(h[...,1]<0.3)
    fS=small(cv2.GaussianBlur(fall.astype(np.float32),(0,0),1.5)*a)
    rng=np.random.default_rng(seed); st=np.zeros((C,C*2),np.float32)
    for _ in range(1600):
        x=rng.random()*C*2; y=rng.random()*C; L=rng.integers(3,9)
        cv2.line(st,(int(x),int(y)),(int(x),int(y+L)),float(0.3+0.7*rng.random()),1)
    st=cv2.GaussianBlur(st,(0,0),sigmaX=0.6,sigmaY=1.0)
    atlas2([np.dstack([v*0.85,v*0.95,v]) for v in [np.clip(roll2(st,0,f*C/32*2)*1.2,0,1)*fS for f in range(32)]],path)
def shafts_flip(a,path,beams,d,rgb):
    k=C/1024; ys_,xs_=np.mgrid[0:C,0:C*2].astype(np.float32)
    d=np.array(d,np.float32); d/=np.linalg.norm(d); p=np.array([-d[1],d[0]])
    aS=small(a); rng=np.random.default_rng(7)
    ph=[(rng.integers(1,3),rng.random()*6.28,rng.random()*6.28) for _ in beams]
    fr=[]
    for f in range(32):
        u=2*np.pi*f/32; acc=np.zeros((C,C*2),np.float32)
        for (bx,by,w,L),(n,p1,p2) in zip(beams,ph):
            rx,ry=xs_-(bx*k+np.sin(u*n+p2)*1.2),ys_-by*k
            al=rx*d[0]+ry*d[1]; pe=rx*p[0]+ry*p[1]
            acc+=np.exp(-(pe/(w*k*0.5))**2)*ss(al,-8*k,30*k)*(1-ss(al,L*k*0.5,L*k))*(0.55+0.45*np.sin(u*n+p1))
        fr.append(np.array(rgb)*(np.clip(acc*0.55,0,1)*aS)[...,None])
    atlas2(fr,path)
def base(n):
    t=load(n+'.png'); a=base_alpha(t); return t,a
# ---- Elwynn
t,a=base('elwynn'); save_rgba(t,a,'art_elwW_base')
water_flip(t,a,'art_elwW_water',520,[0.9,0.95,1],seed=11,flow=1)
shafts_flip(a,'art_elwW_shafts',[(330,180,40,520),(440,150,28,480),(560,200,34,420),(1300,150,30,400)],(0.55,1),[1,0.9,0.6])
# ---- Hillsbrad (+ windmill sails cut out so they can turn)
t,a=base('hillsbrad'); h=cv2.cvtColor(t,cv2.COLOR_RGB2HSV)
water_flip(t,a,'art_hilW_water',360,[1,0.95,0.85],seed=12)
HX,HY=830,475; dx,dy=xx-HX,HY-yy; r=np.sqrt(dx*dx+dy*dy)
rect=np.zeros_like(r,bool)
for A_ in (126,46,227,311):
    an=np.radians(A_); ux,uy=np.cos(an),np.sin(an)
    along=dx*ux+dy*uy; perp=-dx*uy+dy*ux
    rect|=(along>8)&(along<100)&(np.abs(perp)<17)
rect|=r<14
hole=cv2.dilate(rect.astype(np.uint8),np.ones((3,3),np.uint8))
bg=cv2.inpaint((t*255).astype(np.uint8),hole,9,cv2.INPAINT_TELEA).astype(np.float32)/255
diff=np.abs(t-bg).max(2)
sA=ss(diff,0.06,0.15)*cv2.GaussianBlur(rect.astype(np.float32),(0,0),0.8)
sA=np.minimum(cv2.morphologyEx(sA,cv2.MORPH_CLOSE,np.ones((5,5),np.uint8)),cv2.GaussianBlur(rect.astype(np.float32),(0,0),0.8))
R0=104; cr=lambda im:im[HY-R0:HY+R0,HX-R0:HX+R0]
save_rgba(cv2.resize(cr(t),(128,128),interpolation=cv2.INTER_AREA),cv2.resize(cr(sA),(128,128),interpolation=cv2.INTER_AREA),'art_hilW_sails')
t2=np.where(hole[...,None]>0,bg,t); save_rgba(t2,a,'art_hilW_base')
# ---- Feralas
t,a=base('feralas'); save_rgba(t,a,'art_ferW_base')
falls_flip(t,a,'art_ferW_falls',[(570,350,690,730),(730,360,775,585)],21)
water_flip(t,a,'art_ferW_water',720,[0.85,1,0.95],hue=(140,220),seed=22,flow=1)
shafts_flip(a,'art_ferW_shafts',[(1400,120,40,520),(1520,150,30,460),(1250,160,26,420)],(-0.5,1),[0.9,1,0.7])
mist_flip(a,'art_ferW_mist',[(640,700,260,90),(1100,560,500,90)],[0.85,0.95,0.9],23)
# ---- Ashenvale (night)
t,a=base('ashenvale'); save_rgba(t,a,'art_ashW_base')
water_flip(t,a,'art_ashW_water',600,[0.7,0.8,1],hue=(180,270),seed=31)
mist_flip(a,'art_ashW_mist',[(600,640,520,80),(1400,650,500,80)],[0.75,0.7,1],32)
# ---- Teldrassil (night)
t,a=base('teldrassil'); save_rgba(t,a,'art_telW_base')
mist_flip(a,'art_telW_mist',[(500,690,480,90),(1500,690,500,90),(1000,520,500,80)],[0.75,0.7,1],41)
# ---- Darkshore (night)
t,a=base('darkshore'); save_rgba(t,a,'art_dksW_base')
water_flip(t,a,'art_dksW_water',520,[0.8,0.88,1],hue=(170,260),seed=51)
mist_flip(a,'art_dksW_mist',[(450,640,420,90),(1650,600,300,80)],[0.75,0.82,0.95],52)
# ---- Moonglade (night): aurora ripples in the sky
t,a=base('moonglade'); save_rgba(t,a,'art_mglW_base')
water_flip(t,a,'art_mglW_water',600,[0.7,0.85,1],hue=(170,260),seed=61)
k=C/1024; ys_,xs_=np.mgrid[0:C,0:C*2].astype(np.float32)
sky=small(a*(1-ss(yy,300,440)))
fr=[]
for f in range(32):
    u=2*np.pi*f/32; band=0
    for (yc,amp,frq,n_,ph,w) in [(40,8,3,1,0.0,10),(55,6,4,2,1.7,8),(30,5,5,1,3.1,6)]:
        ycur=yc+amp*np.sin(xs_/(C*2)*2*np.pi*frq/2+u*n_+ph); dyy=ys_-ycur
        band=band+np.exp(-np.maximum(dyy,0)/(w*2.2))*np.exp(-np.maximum(-dyy,0)/(w*0.5))*(0.6+0.4*np.sin(xs_*0.35+u*n_*2+ph)**2)
    v=np.clip(band*0.5,0,1)*sky
    fr.append(np.dstack([v*0.35,v,v*0.75]))
atlas2(fr,'art_mglW_aurora')
print('done')
