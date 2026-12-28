"""Убирает нарисованную героиню и ключ с фонов: art/*.png -> tools/build/*.png"""
import sys, random
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter, ImageOps, ImageChops
from fill import fill
ART = Path(__file__).resolve().parent.parent / "art"
B = Path(__file__).resolve().parent / "build"; B.mkdir(exist_ok=True)
def poly(size, *ps):
    m = Image.new("L", size, 0)
    for p in ps: ImageDraw.Draw(m).polygon(p, fill=255)
    return m
def soft(m, n=1.5): return m.filter(ImageFilter.GaussianBlur(n))
def clone(im, m, box, off, feather=0):
    """Копирует внутрь маски m область box, взятую со сдвигом off."""
    if feather:
        lim = Image.new("L", im.size, 0); ImageDraw.Draw(lim).rectangle(box, fill=255)
        m = soft(ImageChops.multiply(m, lim).filter(ImageFilter.MaxFilter(9)), feather)
        im.paste(im.crop((off[0], off[1], off[0]+im.width, off[1]+im.height)), (0,0), m); return
    im.paste(im.crop((box[0]+off[0], box[1]+off[1], box[2]+off[0], box[3]+off[1])), box[:2], soft(m).crop(box))
def mirror(im, m, box, axis):
    im.paste(ImageOps.mirror(im.crop((2*axis-box[2], box[1], 2*axis-box[0], box[3]))), box[:2], soft(m).crop(box))

def hall():
    im = Image.open(ART/"hall.png").convert("RGB")
    girl = poly(im.size, [(306,430),(330,430),(365,428),(410,440),(432,466),(444,498),(442,532),(430,543),(445,543),(456,508),(476,502),(490,520),(488,548),(460,572),(456,584),(418,606),(418,720),(400,725),(400,850),(240,850),(240,800),(262,780),(270,700),(280,690),(250,665),(252,636),(280,626),(280,608),(326,565),(326,545),(304,516),(304,484),(306,470)])
    clone(im, girl, (240,560,420,800), (185,0), 5)
    clone(im, girl, (412,560,466,612), (58,0), 7)
    clone(im, girl, (240,800,402,852), (152,-2), 9)
    mirror(im, girl, (396,428,420,540), 333)
    mirror(im, girl, (300,530,420,558), 333)
    # море, затем башня маяка на скале
    clone(im, girl, (304,428,350,532), (-37,0)); clone(im, girl, (350,428,397,532), (-83,0))
    z=4; lay = Image.new("RGBA", (100*z,110*z)); d = ImageDraw.Draw(lay); q = lambda ps: [((x-300)*z,(y-425)*z) for x,y in ps]
    d.polygon(q([(359,425),(381,425),(385,482),(355,482)]), fill=(196,184,166,255))
    d.polygon(q([(357,452),(383,452),(384,470),(356,470)]), fill=(168,44,34,255))
    d.polygon(q([(371,425),(381,425),(385,482),(372,482)]), fill=(20,20,40,70))
    d.line(q([(359,425),(355,482)]), fill=(20,16,20,255), width=6); d.line(q([(381,425),(385,482)]), fill=(20,16,20,255), width=6)
    d.polygon(q([(318,512),(334,492),(346,480),(360,474),(382,475),(397,486),(397,520),(370,524),(340,520)]), fill=(24,30,38,255), outline=(8,12,18,255))
    d.line(q([(346,484),(338,500),(350,512)]), fill=(66,78,84,255), width=5); d.line(q([(376,480),(384,496),(378,512)]), fill=(66,78,84,255), width=5)
    lay = lay.resize((100,110), Image.LANCZOS); im.paste(lay, (300,425), lay)
    mirror(im, girl, (422,428,443,540), 517); mirror(im, girl, (422,530,492,558), 517)
    clone(im, girl, (443,496,494,532), (56,0))
    gap = poly(im.size, [(418,430),(428,430),(428,560),(418,560)])
    g = Image.new("L", im.size, 0); 
    # свет на стене между рамами сделать ровным
    im.save(B/"hall.png")

def snail():
    im = Image.open(ART/"snail.png").convert("RGB")
    girl = poly(im.size, [(312,428),(330,416),(345,404),(404,406),(440,436),(446,486),(452,490),(452,468),(500,458),(554,474),(568,510),(556,550),(488,568),(486,594),(442,600),(468,706),(430,724),(418,790),(426,808),(458,826),(456,850),(290,850),(298,828),(308,788),(322,728),(288,726),(290,690),(286,680),(296,630),(322,600),(312,560),(310,520),(326,512),(310,500),(318,470)], [(440,555),(549,555),(549,651),(440,651)])
    for box, off in [((284,640,470,690),(272,130)),((284,690,470,764),(272,80)),((284,764,470,852),(272,4))]:
        clone(im, girl, box, off)
    # ворота доходят до земли
    for i in range(6):
        y = 425+i*38
        clone(im, girl, (426,y,548,min(y+38,650)), (0, -(i+1)*38 if i < 1 else -38))
    # стена: пергамент из чистого участка и кладка
    wall = Image.new("L", im.size, 0); ImageDraw.Draw(wall).rectangle((300,400,427,652), fill=255); ImageDraw.Draw(wall).rectangle((546,440,575,600), fill=255)
    wall = ImageChops.multiply(wall, girl)
    src = Image.new("L", im.size, 0); ImageDraw.Draw(src).rectangle((534,560,582,644), fill=255); ImageDraw.Draw(src).rectangle((1060,255,1126,276), fill=255); ImageDraw.Draw(src).rectangle((1210,520,1236,632), fill=255)
    b = (290,390,1260,700)
    im.paste(fill(im.crop(b), wall.crop(b), src.crop(b), levels=3, iters=3), b[:2])
    rnd = random.Random(4); lines = Image.new("RGBA", im.size); d = ImageDraw.Draw(lines)
    for r in range(13):
        y = 404+r*19
        x = 296
        while x < 426:
            n = x+rnd.randint(14,34)
            d.line([(x,y+rnd.random()*2),(n,y+rnd.random()*2)], fill=(104,76,50,rnd.randint(90,190)), width=1)
            if rnd.random() < .8: d.line([(n,y),(n+rnd.randint(-1,1),y+18)], fill=(104,76,50,rnd.randint(70,160)), width=1)
            x = n
    im.paste(lines, (0,0), ImageChops.multiply(lines.getchannel("A"), wall))
    im.save(B/"snail_nogirl.png")
    key = poly(im.size, [(1006,408),(1100,408),(1102,632),(1034,632),(1034,520),(1006,500)])
    s2 = poly(im.size, [(925,560),(980,600),(1030,635),(1100,632),(1150,560),(1150,480),(1125,440),(1112,520),(1090,560),(1040,570),(980,545),(960,480),(915,470)])
    b = (860,300,1210,700)
    im.paste(fill(im.crop(b), key.crop(b), s2.crop(b), levels=3, iters=4), b[:2])
    z=4; lay = Image.new("RGBA", (300*z,300*z)); d = ImageDraw.Draw(lay)
    d.arc(((969-900)*z,(452-400)*z,(1112-900)*z,(557-400)*z), 300, 130, fill=(38,20,12,255), width=11)
    d.arc(((995-900)*z,(478-400)*z,(1052-900)*z,(522-400)*z), 300, 90, fill=(38,20,12,255), width=9)
    lay = lay.resize((300,300), Image.LANCZOS)
    im.paste(lay, (900,400), ImageChops.multiply(lay.getchannel("A"), key.crop((900,400,1200,700))))
    im.save(B/"snail_nokey.png")
{"hall": hall, "snail": snail}[sys.argv[1]]()
