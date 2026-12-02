import sys; sys.path.insert(0,'/home/claude/tools')
from scene_common import *
t=load('forest.png'); a=base_alpha(t)
save_rgba(t,a,'art_forest_base')
# moonlit regrade: desaturate, cool, darken; bright greens/golds turn silver
g=(t*np.array([0.3,0.59,0.11])).sum(2)
col=t*0.6+g[...,None]*0.4
col=col*np.array([0.60,0.86,1.15])*0.92
sh=1-ss(g,0.08,0.35)
col=col+np.array([0.06,0.0,0.10])*sh[...,None]*ss(g,0.02,0.1)[...,None]
hi=ss(g,0.45,0.85)[...,None]
col=col*(1-hi*0.55)+np.array([0.80,0.92,1.0])*g[...,None]*hi*0.55*1.2
save_rgba(np.clip(col,0,1),a,'art_forest_moon_base')
# light shafts: procedural beams through the canopy gaps, shimmering on a seamless loop
C=256; k=C/1024
yy,xx=np.mgrid[0:C,0:C].astype(np.float32)
d=np.array([-0.42,1.0]); d/=np.linalg.norm(d); p=np.array([-d[1],d[0]])
beams=[(400,300,18,300),(445,320,10,260),(520,290,22,330),(610,330,14,280),(690,400,20,240),(745,420,12,200),(800,380,16,230)]
rng=np.random.default_rng(4)
ph=[(rng.integers(1,3),rng.random()*2*np.pi,rng.random()*2*np.pi) for _ in beams]
am=cv2.resize(a,(C,C),interpolation=cv2.INTER_AREA)
frames=[]
for f in range(32):
    u=2*np.pi*f/32; acc=np.zeros((C,C),np.float32)
    for (bx,by,w,L),(n,p1,p2) in zip(beams,ph):
        ox,oy=bx*k+np.sin(u*n+p2)*1.2,by*k
        rx,ry=xx-ox,yy-oy
        al=rx*d[0]+ry*d[1]; pe=rx*p[0]+ry*p[1]
        across=np.exp(-(pe/(w*k*0.5))**2)
        along=ss(al,-8*k,30*k)*(1-ss(al,L*k*0.5,L*k))
        inten=0.55+0.45*np.sin(u*n+p1)
        acc+=across*along*inten
    v=np.clip(acc*0.55,0,1)*am
    frames.append(np.dstack([v,v,v]))
atlas_add(frames,'art_forest_shafts')
print('forest done')
