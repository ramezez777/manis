from pathlib import Path
import math, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageChops, ImageOps
from scipy.ndimage import label, binary_dilation, binary_closing, binary_fill_holes
ART = Path(__file__).resolve().parent.parent / "art"
B = Path(__file__).resolve().parent / "build"
Z = 3
def src(n): return Image.open(ART/f"{n}.png").convert("RGB")
def built(n): return Image.open(B/f"{n}.png").convert("RGB")
def cut(im, pts, blur=.7):
    """Вырезка по контуру -> (RGBA, верхний левый угол)."""
    x0=max(0,int(min(p[0] for p in pts))-3); y0=max(0,int(min(p[1] for p in pts))-3)
    x1=min(im.width,int(max(p[0] for p in pts))+4); y1=min(im.height,int(max(p[1] for p in pts))+4)
    m=Image.new("L",((x1-x0)*Z,(y1-y0)*Z),0)
    ImageDraw.Draw(m).polygon([((x-x0)*Z,(y-y0)*Z) for x,y in pts],fill=255)
    o=im.crop((x0,y0,x1,y1)).convert("RGBA"); o.putalpha(m.resize(o.size,Image.LANCZOS).filter(ImageFilter.GaussianBlur(blur)))
    return o,(x0,y0)
def scaled(im,k,flip=False):
    im=im.resize((round(im.width*k),round(im.height*k)),Image.LANCZOS)
    return ImageOps.mirror(im) if flip else im
def put(dst,im,xy): dst.paste(im,(round(xy[0]),round(xy[1])),im)
class Ink:
    """Рисование в стиле картины: плоская заливка, чернильный контур, зерно бумаги."""
    def __init__(s,size,ink=(24,18,16),seed=3):
        s.size=size; s.im=Image.new("RGBA",(size[0]*Z,size[1]*Z)); s.d=ImageDraw.Draw(s.im); s.ink=ink+(255,); s.r=random.Random(seed)
    def wob(s,p,a=1.2,step=26):
        out=[]
        for (x,y),(u,v) in zip(p,p[1:]):
            n=max(1,int(math.dist((x,y),(u,v))/step))
            for i in range(n):
                t=i/n; j=a if i else a*.4
                out.append((x+(u-x)*t+s.r.uniform(-j,j),y+(v-y)*t+s.r.uniform(-j,j)))
        return out+[p[-1]]
    def poly(s,p,fill,w=5,a=1.2):
        q=[(x*Z,y*Z) for x,y in s.wob(list(p)+[p[0]],a)]
        s.d.polygon(q,fill=fill)
        if w: s.d.line(q+[q[1]],fill=s.ink,width=int(w*Z),joint="curve")
    def line(s,p,w=4,fill=None,a=1):
        q=[(x*Z,y*Z) for x,y in s.wob(p,a)]
        s.d.line(q,fill=fill or s.ink,width=max(1,int(w*Z)),joint="curve")
        for x,y in (q[0],q[-1]): r=w*Z/2; s.d.ellipse((x-r,y-r,x+r,y+r),fill=fill or s.ink)
    def oval(s,c,rx,ry,fill,w=5,a=.6,n=40,a0=0,a1=360):
        s.poly([(c[0]+rx*math.cos(math.radians(a0+(a1-a0)*i/n)),c[1]+ry*math.sin(math.radians(a0+(a1-a0)*i/n))) for i in range(n if a1-a0==360 else n+1)],fill,w,a)
    def done(s,grain=None,amount=1.0):
        o=s.im.resize(s.size,Image.LANCZOS)
        if grain is not None:
            a=np.asarray(o).astype(np.float32).copy(); g=grain[:o.height,:o.width,None]
            a[...,:3]*=1+(g-1)*amount
            o=Image.fromarray(np.clip(a,0,255).astype(np.uint8))
        return o
def paper(h,w,seed=5,s=.09):
    r=np.random.default_rng(seed); g=np.zeros((h,w),np.float32)
    for k,a in ((1,.5),(3,.8),(9,.8),(30,.5)):
        n=r.normal(0,1,(h//k+2,w//k+2)).astype(np.float32)
        n=np.asarray(Image.fromarray(n).resize((w,h),Image.BICUBIC)); g+=a*n/n.std()
    return 1+s*g/g.std()
def linen(h,w,seed=5,s=.09):
    r=np.random.default_rng(seed)
    def run(a,n,ax):
        k=np.ones(n)/n; return np.apply_along_axis(lambda v:np.convolve(v,k,"same"),ax,a)
    n=r.normal(0,1,(h,min(w,1024))).astype(np.float32); u=run(n,9,1); v=run(r.normal(0,1,n.shape),13,0)
    g=u/u.std()+v/v.std(); g=np.tile(g,(1,w//g.shape[1]+1))[:,:w]
    return (1+s*g/g.std()).astype(np.float32)
def save(im,n): im.save(ART/"world"/f"{n}.png"); print(n,im.size)
def halves(im,n):
    k=im.width//2; save(im.crop((0,0,k,im.height)),n+"_a"); save(im.crop((k,0,im.width,im.height)),n+"_b")
(ART/"world").mkdir(exist_ok=True)
