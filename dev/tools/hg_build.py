import numpy as np, cv2
from PIL import Image
M='/home/claude/build2/ZoneTitleBanner/media/'
t=np.asarray(Image.open('src.png').convert('RGB')).astype(np.float32)/255
h=cv2.cvtColor(t,cv2.COLOR_RGB2HSV); H,S,V=h[...,0],h[...,1],h[...,2]
lum=t.max(2)
def ss(x,a,b):
    x=np.clip((x-a)/(b-a),0,1); return x*x*(3-2*x)
def save_add(img,path,size=None):
    if size: img=cv2.resize(img,(size,size),interpolation=cv2.INTER_AREA)
    rgb=(np.clip(img,0,1)*255+.5).astype(np.uint8)
    Image.fromarray(np.dstack([rgb,rgb.max(2)]),'RGBA').save(path)
yy,xx=np.mgrid[0:1024,0:1024]
# base
alpha=np.maximum(cv2.GaussianBlur(ss(lum,0.03,0.12),(0,0),3),ss(lum,0.05,0.10))
Image.fromarray(np.dstack([(t*255+.5).astype(np.uint8),(alpha*255+.5).astype(np.uint8)]),'RGBA').save(M+'art_hg_base.tga')
# sand inside the glass
glass=(xx>375)&(xx<650)&(yy>280)&(yy<790)
sand=glass&(H>34)&(H<50)&(S>0.3)&(V>0.7)
sand=cv2.morphologyEx(sand.astype(np.uint8),cv2.MORPH_OPEN,np.ones((2,2),np.uint8)).astype(bool)
stream=sand&(xx>490)&(xx<535)&(yy>440)&(yy<690)
print('sand',sand.sum(),'stream',stream.sum())
sandL=t*cv2.GaussianBlur(sand.astype(np.float32),(0,0),1.5)[...,None]
sandL+=np.array([1,0.75,0.3])*cv2.GaussianBlur(sand.astype(np.float32),(0,0),10)[...,None]*0.5
save_add(sandL*0.9,M+'art_hg_sand.tga',512)
# gems
gem=(H>15)&(H<36)&(S>0.75)&(V>0.6)
n,lab,st,cen=cv2.connectedComponentsWithStats(gem.astype(np.uint8))
gems=[(float(cen[i][0]),float(cen[i][1])) for i in range(1,n) if st[i,4]>60]
print('gems',[(round(x),round(y)) for x,y in gems])
# ring runes: brighter gold marks on the ring band, outside the frame
cx,cy,R=513,512,365
rr=np.sqrt((xx-cx)**2+(yy-cy)**2)
band=(rr>R-75)&(rr<R+12)&((xx<330)|(xx>700))
runes=(band&(lum>0.40)).astype(np.uint8)
n2,lab2,st2,_=cv2.connectedComponentsWithStats(runes)
# rune marks and the ring line are thin; wing highlights are broad blobs
ok=[i for i in range(1,n2) if st2[i,4]>=8 and (st2[i,4]<700 or max(st2[i,2],st2[i,3])>260)]
thick=cv2.erode(runes,np.ones((7,7),np.uint8))
runes=(np.isin(lab2,ok)&(cv2.dilate(thick,np.ones((9,9),np.uint8))==0)).astype(np.float32)
runeL=t*cv2.GaussianBlur(runes,(0,0),1.2)[...,None]*1.2+np.array([1,0.7,0.3])*cv2.GaussianBlur(runes,(0,0),6)[...,None]*0.9
save_add(runeL,M+'art_hg_runes.tga',512)
# falling-sand stream: periodic grain noise scrolled down one period, shaped to the stream
x0,x1,y0,y1=470,556,430,702   # 86 x 272
sm=cv2.GaussianBlur(cv2.dilate(stream.astype(np.uint8),np.ones((5,3),np.uint8)).astype(np.float32),(0,0),2)[y0:y1,x0:x1]
CW,CH=64,256
sm=cv2.resize(sm,(CW,CH),interpolation=cv2.INTER_AREA)
rng=np.random.default_rng(3)
P=CH
grain=np.zeros((P,CW),np.float32)
for _ in range(260):
    gx=rng.normal(CW/2,4.5); gy=rng.random()*P
    cv2.circle(grain,(int(gx),int(gy)),1,float(0.5+rng.random()*0.5),-1)
streak=cv2.GaussianBlur(grain,(0,0),sigmaX=0.6,sigmaY=2.5)
streak=streak/streak.max()
N=32; frames=[]
for f in range(N):
    sh=int(round(f*P/N))
    g=np.roll(streak,sh,axis=0)
    v=np.clip(g*1.4,0,1)*np.clip(sm*1.3,0,1)
    frames.append(np.array([1.0,0.85,0.5])*v[...,None])
atlas=np.zeros((4*CH,8*CW,3),np.float32)
for f,fr in enumerate(frames):
    r,c=divmod(f,8); atlas[r*CH:(r+1)*CH,c*CW:(c+1)*CW]=fr
rgb=(np.clip(atlas,0,1)*255+.5).astype(np.uint8)
Image.fromarray(np.dstack([rgb,rgb.max(2)]),'RGBA').save(M+'art_hg_stream.tga')
print('atlas',atlas.shape)
dbg=np.clip(t*0.35+sandL*0.6+runeL,0,1); 
for x,y in gems: cv2.circle(dbg,(int(x),int(y)),14,(0,1,1),2)
Image.fromarray((dbg*255).astype(np.uint8)).resize((512,512)).save('dbg.png')
