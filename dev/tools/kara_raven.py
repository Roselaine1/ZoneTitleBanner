import numpy as np, cv2
from PIL import Image
M='/home/claude/build2/ZoneTitleBanner/media/'
r=np.asarray(Image.open('raven.png').convert('RGB')).astype(np.float32)/255
bg=np.array([0.835,0.835,0.835],np.float32)
d=np.sqrt(((r-bg)**2).sum(2))
a=np.clip((d-0.05)/0.25,0,1)
# keep only the bird (drop loose feathers and flecks)
m=(a>0.3).astype(np.uint8)
n,lab,st,_=cv2.connectedComponentsWithStats(m)
big=1+np.argmax(st[1:,4]); body=(lab==big).astype(np.uint8)
body=cv2.morphologyEx(body,cv2.MORPH_CLOSE,np.ones((5,5),np.uint8))
keep=cv2.dilate(body,np.ones((7,7),np.uint8)).astype(np.float32)
a=a*cv2.GaussianBlur(keep,(0,0),1.5)
# un-premultiply the grey fringe: estimate the foreground colour
fg=np.where(a[...,None]>0.02,(r-bg*(1-a[...,None]))/np.maximum(a[...,None],0.02),0)
fg=np.clip(fg,0,1)
ys,xs=np.nonzero(a>0.05); print('bbox',xs.min(),xs.max(),ys.min(),ys.max())
# flap: fold everything above the shoulder line toward it (side-on downstroke)
H,W=a.shape
yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
def shoulder(x): return np.interp(x,[100,420,560,950],[470,470,520,560]).astype(np.float32)
yp=shoulder(xx)
def warp(s):
    # output y above line: sample from further above
    up=np.clip(yp-yy,0,None)
    blend=np.clip(up/40.0,0,1)
    seff=1-(1-s)*blend
    sy=yp-up/np.maximum(seff,1e-3)
    sy=np.where(yy<yp,sy,yy).astype(np.float32)
    # wing tips sweep slightly back on the downstroke
    sx=(xx-(1-s)*0.12*up).astype(np.float32)
    sx=np.where(yy<yp,sx,xx).astype(np.float32)
    out=cv2.remap(np.dstack([fg*a[...,None],a]).astype(np.float32),sx,sy,cv2.INTER_LINEAR,borderMode=cv2.BORDER_CONSTANT,borderValue=0)
    return out
F=8
cells=[]
x0,x1,y0,y1=xs.min()-20,xs.max()+20,ys.min()-20,ys.max()+20
side=max(x1-x0,y1-y0); cx,cy=(x0+x1)//2,(y0+y1)//2
for i in range(F):
    s=1-0.68*(1-np.cos(np.pi*i/(F-1)))/2
    o=warp(s)
    c=o[cy-side//2:cy+side//2,cx-side//2:cx+side//2]
    c=cv2.resize(c,(256,256),interpolation=cv2.INTER_AREA)
    pa=c[...,3:4]; col=np.where(pa>1e-3,c[...,:3]/np.maximum(pa,1e-3),0)
    cells.append(np.dstack([col,pa]))
atlas=np.zeros((512,1024,4),np.float32)
for i,c in enumerate(cells):
    rr,cc=divmod(i,4); atlas[rr*256:(rr+1)*256,cc*256:(cc+1)*256]=c
Image.fromarray((np.clip(atlas,0,1)*255+.5).astype(np.uint8),'RGBA').save(M+'art_kara_raven.tga')
# preview strip over dark blue
pv=np.zeros((512,1024,3),np.float32)+np.array([0.1,0.12,0.2])
pv=pv*(1-atlas[...,3:4])+atlas[...,:3]*atlas[...,3:4]
Image.fromarray((pv*255).astype(np.uint8)).save('dbg_raven.png')
