import sys; sys.path.insert(0,'/home/claude/tools')
from scene_common import *
t=load('snow.png'); a=base_alpha(t)
save_rgba(t,a,'art_snow_base')
R,G,B=t[...,0],t[...,1],t[...,2]; lum=t.max(2)
yy,xx=np.mgrid[0:1024,0:1024].astype(np.float32)
C=256; k=C/1024
# sky: the smooth blue-violet above the peaks
sky=((B-R)>0.03)&(lum<0.78)&(lum>0.2)&(yy<470)
var=cv2.GaussianBlur((t.mean(2)-cv2.GaussianBlur(t.mean(2),(0,0),3))**2,(0,0),5)
sky&=var<0.0006
n,lab,st,_=cv2.connectedComponentsWithStats(sky.astype(np.uint8))
sky=np.isin(lab,[i for i in range(1,n) if st[i,4]>3000])
skyA=cv2.GaussianBlur(sky.astype(np.float32),(0,0),10)*a
skyS=cv2.resize(skyA,(C,C),interpolation=cv2.INTER_AREA)
print('sky px',sky.sum())
# aurora: soft curtains that ripple sideways, seamless
ys,xs=np.mgrid[0:C,0:C].astype(np.float32)
frames=[]
for f in range(32):
    u=2*np.pi*f/32
    band=0
    for (yc,amp,fr,n_,ph,w) in [(48,9,2,1,0.0,12),(64,7,3,2,1.7,9),(36,6,4,1,3.1,7)]:
        ycur=yc+amp*np.sin(xs/C*2*np.pi*fr/2+u*n_+ph)
        dy=ys-ycur
        curtain=np.exp(-np.maximum(dy,0)/ (w*2.2))*np.exp(-np.maximum(-dy,0)/(w*0.5))
        rays=0.6+0.4*np.sin(xs*0.35+u*n_*2+ph)**2
        band=band+curtain*rays
    v=np.clip(band*0.55,0,1)*skyS
    col=np.dstack([v*0.35,v*1.0,v*0.75])+np.dstack([v*0.4,v*0.1,v*0.6])*np.clip((48-ys)/30,0,1)[...,None]
    frames.append(col)
atlas_add(frames,'art_snow_aurora')
# spindrift: snow blown off the summit ridge toward the right
ridge=np.zeros((1024,1024),np.float32)
cv2.ellipse(ridge,(600,250),(230,90),-12,0,360,1.0,-1)
ridge=cv2.GaussianBlur(ridge,(0,0),30)*a
rS=cv2.resize(ridge,(C,C),interpolation=cv2.INTER_AREA)
rng=np.random.default_rng(9); st_=np.zeros((C,C),np.float32)
for _ in range(500):
    x=rng.random()*C; y=rng.random()*C; L=rng.integers(5,18)
    cv2.line(st_,(int(x),int(y)),(int(x+L),int(y-L*0.3)),float(0.3+0.7*rng.random()),1)
st_=cv2.GaussianBlur(st_,(0,0),1.0)
nz=pnoise(C,[(3,1),(6,0.5)],3)
frames=[]
for f in range(32):
    s1=scroll(st_,f*C/32,-f*C/32*0.3); n1=scroll(nz,f*C/32,0)
    v=np.clip(s1*0.8*ss(n1,0.35,0.8)+ss(n1,0.55,0.95)*0.35,0,1)*rS
    frames.append(np.dstack([v*0.9,v*0.95,v]))
atlas_add(frames,'art_snow_drift')
# valley mist drifting slowly left through the pass
val=np.zeros((1024,1024),np.float32)
cv2.ellipse(val,(520,560),(300,80),0,0,360,1.0,-1)
val=cv2.GaussianBlur(val,(0,0),35)*a
vS=cv2.resize(val,(C,C),interpolation=cv2.INTER_AREA)
nz2=pnoise(C,[(2,1),(4,0.6),(8,0.25)],5)
frames=[]
for f in range(32):
    v=ss(scroll(nz2,-f*C/32,0),0.35,0.95)*vS*0.8
    frames.append(np.dstack([v*0.8,v*0.85,v*0.95]))
atlas_add(frames,'art_snow_mist')
Image.fromarray((np.clip(t*0.5+np.dstack([skyA*0,skyA*0.6,skyA*0.4])+np.dstack([ridge*0.5,ridge*0,ridge*0])+np.dstack([val*0,val*0,val*0.5]),0,1)*255).astype(np.uint8)).resize((512,512)).save('dbg_snow.png')
print('snow done')
