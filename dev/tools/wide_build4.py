# Wide paintings, batch 4: Darnassus panorama (2048x1024 working canvas)
import sys; sys.path.insert(0,'/home/claude/tools')
from scene_common import *
C=256
def roll2(img,dx,dy=0): return np.roll(np.roll(img,int(round(dx)),axis=1),int(round(dy)),axis=0)
def atlas2(frames,path):
    ch,cw=frames[0].shape[:2]; A=np.zeros((4*ch,8*cw,3),np.float32)
    for f,fr in enumerate(frames):
        r,c=divmod(f,8); A[r*ch:(r+1)*ch,c*cw:(c+1)*cw]=fr
    save_add(A,path)
t=load('dn.png'); a=base_alpha(t); save_rgba(t,a,'art_dnW_base')
yy2,xx2=np.mgrid[0:1024,0:2048].astype(np.float32); lum=t.max(2)
k=C/1024; ys_,xs_=np.mgrid[0:C,0:C*2].astype(np.float32)
# fountain stream + rings on the pool
stream=((xx2>1000)&(xx2<1045)&(yy2>690)&(yy2<815)&(lum>0.5)).astype(np.float32)
sS=cv2.resize(cv2.GaussianBlur(stream,(0,0),1.5)*a,(C*2,C),interpolation=cv2.INTER_AREA)
pool=(((xx2-1022)/250)**2+((yy2-822)/34)**2<1).astype(np.float32)
pS=cv2.resize(cv2.GaussianBlur(pool,(0,0),3)*a,(C*2,C),interpolation=cv2.INTER_AREA)
rng=np.random.default_rng(501); st=np.zeros((C,C*2),np.float32)
for _ in range(1500):
    x=rng.random()*C*2; y=rng.random()*C; L=rng.integers(3,9)
    cv2.line(st,(int(x),int(y)),(int(x),int(y+L)),float(0.3+0.7*rng.random()),1)
st=cv2.GaussianBlur(st,(0,0),sigmaX=0.6,sigmaY=1.0)
r=np.sqrt((xs_-1022*k)**2+((ys_-818*k)*7.0)**2)
fr=[]
for f in range(32):
    u=2*np.pi*f/32
    v1=np.clip(roll2(st,0,f*C/32*2)*1.2,0,1)*sS
    v2=np.clip((0.5+0.5*np.cos(r*1.4-u*3))**5*np.exp(-r/45)*1.2,0,1)*pS
    v=np.clip(v1+v2,0,1); fr.append(np.dstack([v*0.8,v*0.88,v]))
atlas2(fr,'art_dnW_water')
# moonbeams fanning down from the gap in the canopy
ang=np.arctan2(xs_-1022*k,ys_-40*k); rr=np.sqrt((xs_-1022*k)**2+(ys_-40*k)**2)
area=cv2.resize(a*(1-ss(yy2,560,720)),(C*2,C),interpolation=cv2.INTER_AREA)
fr=[]
for f in range(32):
    u=2*np.pi*f/32
    b=(0.5+0.5*np.cos(ang*22+np.sin(u)*0.4))**8*0.7+(0.5+0.5*np.cos(ang*13-u))**10*0.5
    v=b*ss(rr,10,60)*np.exp(-rr/180)*area*(0.75+0.25*np.sin(u+ang*5))
    fr.append(np.dstack([v*0.75,v*0.8,v]))
atlas2(fr,'art_dnW_beams')
print('done')
