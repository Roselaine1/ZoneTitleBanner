import sys; sys.path.insert(0,'/home/claude/tools')
from scene_common import *
yy,xx=np.mgrid[0:1024,0:1024].astype(np.float32)
def banner_flip(t,mask,box,path,amp=10,cell=(128,256),seed=0):
    """cut the banner out, fill behind it, and build a 32-frame ripple loop of it"""
    x0,y0,x1,y1=box
    hole=cv2.dilate(mask.astype(np.uint8),np.ones((13,13),np.uint8))
    # fill behind the banner from its surroundings only (normalised blur), never from the banner itself
    out=(1-hole).astype(np.float32)
    bgc=None
    for sg in (90,40,16,7):
        num=cv2.GaussianBlur(t*out[...,None],(0,0),sg); den=cv2.GaussianBlur(out,(0,0),sg)[...,None]
        est=num/np.maximum(den,1e-5)
        if bgc is None: bgc=est
        else:
            w=np.clip(den*3,0,1); bgc=est*w+bgc*(1-w)
    filled=np.where(hole[...,None]>0,bgc,t)
    ba=cv2.GaussianBlur(mask.astype(np.float32),(0,0),0.8)
    crop=np.dstack([t,ba])[y0:y1,x0:x1]
    H,W=crop.shape[:2]
    CW,CH=cell
    crop=cv2.resize(crop,(CW,CH),interpolation=cv2.INTER_AREA)
    gy,gx=np.mgrid[0:CH,0:CW].astype(np.float32)
    v=gy/CH
    frames=[]
    for f in range(32):
        ph=2*np.pi*f/32
        a_=amp*CW/W
        dx=a_*(v**1.4)*np.sin(2*np.pi*1.1*v-ph)+a_*0.3*(v**2)*np.sin(2*np.pi*2.3*v-2*ph+1)
        dy=-a_*0.15*(v**2)*np.cos(2*np.pi*1.1*v-ph)
        o=cv2.remap(crop,(gx-dx).astype(np.float32),(gy-dy).astype(np.float32),cv2.INTER_LINEAR,borderMode=cv2.BORDER_CONSTANT,borderValue=0)
        shade=1+0.18*np.cos(2*np.pi*1.1*v-ph+gx/CW*1.5)*v
        o[...,:3]=np.clip(o[...,:3]*shade[...,None],0,1)
        frames.append(o)
    A=np.zeros((4*CH,8*CW,4),np.float32)
    for f,fr in enumerate(frames):
        r,c=divmod(f,8); A[r*CH:(r+1)*CH,c*CW:(c+1)*CW]=fr
    save_rgba(A[...,:3],A[...,3],path)
    return filled
# ===== ALLIANCE =====
t=load('alli.png')
flag=np.zeros((1024,1024),np.uint8); flag[628:665,622:660]=1   # the tiny tower flag
t=cv2.inpaint((t*255).astype(np.uint8),flag,5,cv2.INPAINT_TELEA).astype(np.float32)/255
h=cv2.cvtColor(t,cv2.COLOR_RGB2HSV)
box=(398,176,616,640)
m=np.zeros((1024,1024),bool); m[box[1]:box[3],box[0]:box[2]]=True
sky=(h[...,0]>190)&(h[...,0]<230)&(((h[...,1]<0.74)&(h[...,2]>0.55))|(h[...,2]>0.8))
cloud=(t.min(2)>0.72)
ban=m&~sky&~cloud
ban=cv2.morphologyEx(ban.astype(np.uint8),cv2.MORPH_OPEN,np.ones((3,3),np.uint8))
n,lab,st,_=cv2.connectedComponentsWithStats(ban); ban=lab==(1+np.argmax(st[1:,4]))
ban=cv2.morphologyEx(ban.astype(np.uint8),cv2.MORPH_CLOSE,np.ones((7,7),np.uint8)).astype(bool)
from scipy import ndimage
ban=ndimage.binary_fill_holes(ban)&~(sky&~ndimage.binary_erosion(ban,iterations=6))
ys,xs=np.nonzero(ban); print('alli banner',xs.min(),xs.max(),ys.min(),ys.max())
bx=(xs.min()-14,ys.min()-2,xs.max()+16,ys.max()+6)
filled=banner_flip(t,ban,bx,'art_alli_banner',amp=12)
save_rgba(filled,base_alpha(t),'art_alli_base')
print('alli box',bx)
# ===== HORDE =====
t=load('horde.png'); h=cv2.cvtColor(t,cv2.COLOR_RGB2HSV)
red=((h[...,0]<13)|(h[...,0]>345))&(h[...,1]>0.62)&(t[...,0]>0.3)
dark=(t.max(2)<0.2)
box=np.zeros((1024,1024),bool); box[222:700,425:615]=True
ban=box&(red|(dark&(yy<560)&(xx>440)&(xx<605)))
ban=cv2.morphologyEx(ban.astype(np.uint8),cv2.MORPH_CLOSE,np.ones((9,9),np.uint8))
n,lab,st,_=cv2.connectedComponentsWithStats(ban); ban=lab==(1+np.argmax(st[1:,4]))
ban=ndimage.binary_fill_holes(ban)&box
ys,xs=np.nonzero(ban); print('horde banner',xs.min(),xs.max(),ys.min(),ys.max())
bx=(xs.min()-14,ys.min()-2,xs.max()+16,ys.max()+6)
filled=banner_flip(t,ban,bx,'art_horde_banner',amp=12)
# restore the pole behind the banner by repeating a clean stretch of it
strip=t[740:800,509:536]
for y in range(225,740,60):
    hgt=min(60,740-y); seg=strip[:hgt]
    edge=np.clip(np.minimum(np.arange(27),26-np.arange(27))/4.0,0,1)[None,:,None]
    filled[y:y+hgt,509:536]=seg*edge+filled[y:y+hgt,509:536]*(1-edge)
save_rgba(filled,base_alpha(t),'art_horde_base')
print('horde box',bx)
# ===== INN =====
t=load('inn.png'); a=base_alpha(t)
save_rgba(t,a,'art_inn_base')
lum=t.max(2); h=cv2.cvtColor(t,cv2.COLOR_RGB2HSV)
fire=((yy>560)&(yy<660)&(xx>500)&(xx<760)&(lum>0.7)&(h[...,0]<50)&(h[...,1]>0.4)).astype(np.float32)
fS=cv2.resize(cv2.GaussianBlur(fire,(0,0),2),(256,256),interpolation=cv2.INTER_AREA)
gS=cv2.resize(cv2.GaussianBlur(fire,(0,0),14),(256,256),interpolation=cv2.INTER_AREA)
nz=pnoise(256,[(4,1),(8,0.6),(16,0.3)],81); nz=cv2.resize(cv2.resize(nz,(256,128)),(256,256))
frames=[]
for f in range(32):
    n_=scroll(nz,0,-f*256/32*2)
    hot=ss(n_,0.4,0.9)
    v=fS*(0.2+1.0*hot); g=gS*(0.3+0.7*hot)
    frames.append(np.dstack([v+g*0.6,v*0.75+g*0.3,v*0.3+g*0.05])*0.9)
atlas_add(frames,'art_inn_fire')
ys,xs=np.nonzero(fire); print('fire',xs.min(),xs.max(),ys.min(),ys.max())
