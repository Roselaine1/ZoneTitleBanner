import re, os, numpy as np
from PIL import Image
M='/home/claude/build2/ZoneTitleBanner/media/'
L='/home/claude/build2/ZoneTitleBanner/ZoneTitle.lua'
s=open(L).read()
# scene flips that cover the whole painting (no box yet): crop them to what they actually use
pat=re.compile(r'\{ "(art_[a-z0-9_]+)", (?!box)')
scene_full=sorted(set(pat.findall(s)))
def p2(x):
    for v in (16,32,64,128,256): 
        if v>=x: return v
    return 256
report=[]
for name in scene_full:
    f=M+name+'.tga'; im=Image.open(f); A=np.asarray(im).astype(np.float32)
    if im.size!=(2048,1024): continue
    cw,ch=256,256
    cells=[A[r*ch:(r+1)*ch,c*cw:(c+1)*cw] for r in range(4) for c in range(8)]
    occ=np.max([cl.max(axis=2) for cl in cells],axis=0)>2
    ys,xs=np.nonzero(occ)
    if len(xs)==0: continue
    x0,x1,y0,y1=max(0,xs.min()-2),min(256,xs.max()+3),max(0,ys.min()-2),min(256,ys.max()+3)
    bw,bh=x1-x0,y1-y0
    nw,nh=p2(bw),p2(bh)
    out=np.zeros((4*nh,8*nw,4),np.uint8)
    for i,cl in enumerate(cells):
        r,c=divmod(i,8)
        crop=Image.fromarray(cl[y0:y1,x0:x1].astype(np.uint8),'RGBA').resize((nw,nh),Image.LANCZOS)
        out[r*nh:(r+1)*nh,c*nw:(c+1)*nw]=np.asarray(crop)
    Image.fromarray(out,'RGBA').save(f)
    box=(x0*4,y0*4,x1*4,y1*4)
    s=s.replace('{ "%s", '%name,'{ "%s", box = { %d, %d, %d, %d }, '%((name,)+box))
    report.append((name,box,out.shape[1],out.shape[0]))
open(L,'w').write(s)
for r in report: print(r)
# the custom modules' full-canvas loops are soft: halve them
for name in ['art_kara_mist','art_gz_rays','art_gz_sand','art_arcane_flow']:
    f=M+name+'.tga'; im=Image.open(f)
    if im.size==(2048,1024): im.resize((1024,512),Image.LANCZOS).save(f); print('halved',name)
# general-scene paintings: 512 is plenty at banner size; hero pieces and capitals keep 1024
keep={'art_sw_base','art_if_base','art_dn_base','art_og_base','art_tb_base','art_uc_base',
      'art_skull_base','art_forge_base','art_arcane_base','art_kara_base','art_hg_base','art_gz_base'}
for f in os.listdir(M):
    n=f[:-4]
    if n.startswith('art_') and n.endswith('_base') and n not in keep:
        im=Image.open(M+f)
        if im.size==(1024,1024): im.resize((512,512),Image.LANCZOS).save(M+f); print('512',n)
