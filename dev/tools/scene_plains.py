import sys; sys.path.insert(0,'/home/claude/tools')
from scene_common import *
t=load('plains.png'); a=base_alpha(t)
R,G,B=t[...,0],t[...,1],t[...,2]; lum=t.max(2)
yy,xx=np.mgrid[0:1024,0:1024].astype(np.float32)
blue=((B-R)>0.12)&(a>0.9)
# sky gradient: per-row median of clear blue sky, smoothed and extended
sky=np.zeros((1024,3),np.float32); have=np.zeros(1024,bool)
for y in range(1024):
    m=blue[y]
    if m.sum()>20: sky[y]=np.median(t[y][m],axis=0); have[y]=True
ys=np.nonzero(have)[0]
for c in range(3): sky[:,c]=np.interp(np.arange(1024),ys,sky[ys,c])
sky=cv2.GaussianBlur(sky[:,None,:],(0,0),sigmaX=0.1,sigmaY=12)[:,0,:]
skyimg=np.repeat(sky[:,None,:],1024,axis=1)
horizon=560
diff=np.abs(t-skyimg).max(2)
cloud=ss(diff,0.06,0.22)*ss(lum,0.55,0.78)*(yy<horizon)
# keep the tree out of the clouds
tree=(lum<0.55)&(yy<horizon)
tree=cv2.dilate(tree.astype(np.uint8),np.ones((9,9),np.uint8)).astype(np.float32)
cloud*=1-cv2.GaussianBlur(tree,(0,0),3)
cloud=cv2.GaussianBlur(cloud,(0,0),1.2)*a
basergb=t*(1-cloud[...,None])+skyimg*cloud[...,None]
save_rgba(t,a,'art_plains_base')
# wind through the grass: bright gusts sweeping left to right on a seamless loop
grass=((G>R*0.9)&(G>B*1.1)&(yy>520)).astype(np.float32)
grass=cv2.GaussianBlur(grass,(0,0),6)*a
C=256; k=C/1024
gS=cv2.resize(grass,(C,C),interpolation=cv2.INTER_AREA)
nz=pnoise(C,[(2,1.0),(3,0.6),(5,0.3)],21)
nz=cv2.resize(cv2.resize(nz,(C,C//3)),(C,C))   # stretch into long bands
ysm,xsm=np.mgrid[0:C,0:C].astype(np.float32)
frames=[]
for f in range(32):
    v=ss(scroll(nz,f*C/32,f*C/32*0.25),0.55,0.95)*gS
    frames.append(np.dstack([v*1.0,v*0.92,v*0.62])*0.55)
atlas_add(frames,'art_plains_wind')
# cloud shadows drifting across the hills (painted as soft dark patches, blended)
nzc=pnoise(C,[(2,1.0),(3,0.5)],33)
frames=[]
for f in range(32):
    v=ss(scroll(nzc,f*C/32,0),0.55,0.85)*gS
    frames.append(np.dstack([v,v,v]))
A=np.zeros((4*C,8*C),np.float32)
for f,fr in enumerate(frames):
    r_,c_=divmod(f,8); A[r_*C:(r_+1)*C,c_*C:(c_+1)*C]=fr[...,0]
save_rgba(np.zeros((4*C,8*C,3)),A*0.9,'art_plains_shadow')
dbg=t*a[...,None]
Image.fromarray((np.clip(dbg,0,1)*255).astype(np.uint8)).resize((512,512)).save('dbg_plains.png')
print('plains done')
