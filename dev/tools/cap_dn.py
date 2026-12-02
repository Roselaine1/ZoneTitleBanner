import sys; sys.path.insert(0,'/home/claude/tools')
from scene_common import *
C=256; k=C/1024
t=load('dn.png'); a=base_alpha(t); lum=t.max(2); h=cv2.cvtColor(t,cv2.COLOR_RGB2HSV)
save_rgba(t,a,'art_dn_base')
ys_,xs_=np.mgrid[0:C,0:C].astype(np.float32)
# fountain stream from the crescent into the pool
stream=((xx>488)&(xx<540)&(yy>705)&(yy<815)&(lum>0.55)).astype(np.float32)
sS=cv2.resize(cv2.GaussianBlur(stream,(0,0),1.5)*a,(C,C),interpolation=cv2.INTER_AREA)
rng=np.random.default_rng(111); st_=np.zeros((C,C),np.float32)
for _ in range(900):
    x=rng.random()*C; y=rng.random()*C; L=rng.integers(4,12)
    cv2.line(st_,(int(x),int(y)),(int(x),int(y+L)),float(0.3+0.7*rng.random()),1)
st_=cv2.GaussianBlur(st_,(0,0),sigmaX=0.6,sigmaY=1.2)
# pool: rings spreading from where the water lands
pool=(((xx-512)/245)**2+((yy-818)/38)**2<1).astype(np.float32)
pS=cv2.resize(cv2.GaussianBlur(pool,(0,0),3)*a,(C,C),interpolation=cv2.INTER_AREA)
r=np.sqrt((xs_-512*k)**2+((ys_-815*k)*6.2)**2)
frames=[]
for f in range(32):
    u=2*np.pi*f/32
    v1=np.clip(scroll(st_,0,f*C/32*2)*1.2,0,1)*sS
    ring=(0.5+0.5*np.cos(r*1.1-u*3))**5*np.exp(-r/40)
    v2=np.clip(ring*1.2,0,1)*pS
    v=np.clip(v1+v2,0,1)
    frames.append(np.dstack([v*0.8,v*0.88,v]))
atlas_add(frames,'art_dn_water')
# moonbeams fanning down through the canopy, shimmering
ang=np.arctan2(xs_-512*k,ys_-60*k); rr=np.sqrt((xs_-512*k)**2+(ys_-60*k)**2)
beam_area=cv2.resize(a*(1-ss(yy,560,700)),(C,C),interpolation=cv2.INTER_AREA)
frames=[]
for f in range(32):
    u=2*np.pi*f/32
    b=(0.5+0.5*np.cos(ang*22+np.sin(u)*0.4))**8*0.7+(0.5+0.5*np.cos(ang*13-u))**10*0.5
    v=b*ss(rr,10,60)*np.exp(-rr/170)*beam_area*(0.75+0.25*np.sin(u+ang*5))
    frames.append(np.dstack([v*0.75,v*0.8,v]))
atlas_add(frames,'art_dn_beams')
print('dn done')
