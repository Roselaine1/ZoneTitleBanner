import numpy as np, cv2
from PIL import Image
M='/home/claude/build2/ZoneTitleBanner/media/'
def load(f): return np.asarray(Image.open(f).convert('RGB')).astype(np.float32)/255
def ss(x,a,b):
    x=np.clip((x-a)/(b-a),0,1); return x*x*(3-2*x)
def base_alpha(t):
    lum=t.max(2)
    return np.maximum(cv2.GaussianBlur(ss(lum,0.03,0.12),(0,0),3),ss(lum,0.05,0.10))
def save_rgba(rgb,a,path):
    Image.fromarray(np.dstack([(np.clip(rgb,0,1)*255+.5).astype(np.uint8),(np.clip(a,0,1)*255+.5).astype(np.uint8)]),'RGBA').save(M+path+'.tga')
def save_add(img,path):
    rgb=(np.clip(img,0,1)*255+.5).astype(np.uint8)
    Image.fromarray(np.dstack([rgb,rgb.max(2)]),'RGBA').save(M+path+'.tga')
def atlas_add(frames,path):
    ch,cw=frames[0].shape[:2]; A=np.zeros((4*ch,8*cw,3),np.float32)
    for f,fr in enumerate(frames):
        r,c=divmod(f,8); A[r*ch:(r+1)*ch,c*cw:(c+1)*cw]=fr
    save_add(A,path)
def pnoise(n,octs,seed):
    rng=np.random.default_rng(seed); acc=np.zeros((n,n))
    for f,w in octs:
        F=np.zeros((n,n),complex)
        for _ in range(40):
            u,v=rng.integers(-f,f+1,2); F[v%n,u%n]+=np.exp(2j*np.pi*rng.random())*w
        acc+=np.real(np.fft.ifft2(F))
    acc-=acc.min(); return (acc/acc.max()).astype(np.float32)
def scroll(img,dx,dy):
    n=img.shape[0]; ys,xs=np.mgrid[0:n,0:n].astype(np.float32)
    return cv2.remap(img,(xs-dx)%n,(ys-dy)%n,cv2.INTER_LINEAR,borderMode=cv2.BORDER_WRAP)

yy,xx=np.mgrid[0:1024,0:1024].astype(np.float32)
def banner_flip(t,mask,box,path,amp=10,cell=(128,256),seed=0,hole_extra=None):
    """cut the banner out, fill behind it, and build a 32-frame ripple loop of it"""
    x0,y0,x1,y1=box
    hole=cv2.dilate(mask.astype(np.uint8),np.ones((13,13),np.uint8))
    if hole_extra is not None: hole=np.maximum(hole,hole_extra.astype(np.uint8))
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
