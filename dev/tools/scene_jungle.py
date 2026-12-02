import sys; sys.path.insert(0,'/home/claude/tools')
from scene_common import *
yy,xx=np.mgrid[0:1024,0:1024].astype(np.float32)
C=256; k=C/1024
t=load('jungle.png')
sig=np.zeros((1024,1024),np.uint8); sig[862:898,800:875]=1
t=cv2.inpaint((t*255).astype(np.uint8),sig,7,cv2.INPAINT_TELEA).astype(np.float32)/255
edge=np.minimum.reduce([xx-145,880-xx,yy-124,910-yy])
a=base_alpha(t)*ss(edge,0,55)
save_rgba(t,a,'art_jungle_base')
h=cv2.cvtColor(t,cv2.COLOR_RGB2HSV); lum=t.max(2)
# waterfall column
def lerp(a_,b_,u): return a_+(b_-a_)*u
u=np.clip((yy-310)/430,0,1)
col=(xx>lerp(478,440,u))&(xx<lerp(562,585,u))&(yy>305)&(yy<760)
fall=col&(lum>0.42)&(h[...,1]<0.45)
fallA=cv2.GaussianBlur(fall.astype(np.float32),(0,0),2.0)*a
fS=cv2.resize(fallA,(C,C),interpolation=cv2.INTER_AREA)
rng=np.random.default_rng(13); st=np.zeros((C,C),np.float32)
for _ in range(700):
    x=rng.random()*C; y=rng.random()*C; L=rng.integers(6,26)
    cv2.line(st,(int(x),int(y)),(int(x),int(y+L)),float(0.3+0.7*rng.random()),1)
st=cv2.GaussianBlur(st,(0,0),sigmaX=0.7,sigmaY=1.5)
nz=pnoise(C,[(4,1),(8,0.5)],61)
frames=[]
for f in range(32):
    s1=scroll(st,0,f*C/32*2)   # two periods per loop: fast water
    n1=scroll(nz,0,f*C/32)
    v=np.clip(s1*0.9*(0.5+0.7*n1),0,1)*fS
    frames.append(np.dstack([v*0.85,v*0.97,v]))
atlas_add(frames,'art_jungle_fall')
# mist billowing at the base of the falls
mist=np.zeros((1024,1024),np.float32); cv2.ellipse(mist,(512,730),(230,85),0,0,360,1.0,-1)
mist=cv2.GaussianBlur(mist,(0,0),30)*a
mS=cv2.resize(mist,(C,C),interpolation=cv2.INTER_AREA)
nz2=pnoise(C,[(2,1),(4,0.6),(8,0.3)],62); nz3=pnoise(C,[(3,1),(6,0.5)],63)
frames=[]
for f in range(32):
    v=ss(scroll(nz2,f*C/32,-f*C/32)*0.6+scroll(nz3,-f*C/32,-f*C/32)*0.5,0.45,0.95)*mS*0.9
    frames.append(np.dstack([v*0.85,v*0.95,v*0.92]))
atlas_add(frames,'art_jungle_mist')
# light shimmering on the pool
pool=((yy>755)&(h[...,0]>140)&(h[...,0]<200)&(h[...,1]>0.4)).astype(np.float32)
pool=cv2.GaussianBlur(pool,(0,0),3)*a
pS=cv2.resize(pool,(C,C),interpolation=cv2.INTER_AREA)
nz4=pnoise(C,[(6,1),(12,0.6)],64)
nz4=cv2.resize(cv2.resize(nz4,(C,C//3)),(C,C))
frames=[]
for f in range(32):
    v=ss(scroll(nz4,f*C/32,0)*0.5+scroll(nz4,-f*C/32,C/2)*0.5,0.6,0.9)*pS
    frames.append(np.dstack([v*0.6,v*1.0,v*0.9])*0.8)
atlas_add(frames,'art_jungle_pool')
im=Image.open(M+'art_jungle_base.tga'); bg=Image.new('RGBA',im.size,(0,0,0,255)); bg.alpha_composite(im)
fr=np.asarray(Image.open(M+'art_jungle_fall.tga').convert('RGBA')).astype(np.float32)/255
c0=cv2.resize(fr[0:256,0:256],(1024,1024))
o=np.asarray(bg.convert('RGB')).astype(np.float32)/255+c0[...,:3]*c0[...,3:]
Image.fromarray((np.clip(o,0,1)*255).astype(np.uint8)).resize((400,400)).save('dbg_jungle.png')
print('jungle done')
