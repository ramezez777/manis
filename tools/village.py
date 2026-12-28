from common import *
W,H,D=4300,941,4300-1672
O=src("koi"); LN=linen(H,W,s=.075); INK=(22,34,52)
yy=np.arange(H)[:,None]; xx=np.arange(W)[None,:]
def ramp(stops):
    v=np.zeros((H,3),np.float32)
    for c in range(3): v[:,c]=np.interp(np.arange(H),[s[0] for s in stops],[s[1][c] for s in stops])
    return np.repeat(v[:,None,:],W,1)
a=ramp([(0,(32,62,92)),(260,(40,78,106)),(460,(74,122,136)),(600,(116,156,154)),(662,(120,160,156))])
mx,my,mr=D+430,245,253
r=np.sqrt((xx-mx)**2+(yy-my)**2); m=np.clip(mr-r,0,1)[...,None]
a=a*(1-m)+np.array((254,205,152),np.float32)*m
rng=random.Random(7)
def over(mask,col,al=1.0):
    global a
    k=(mask*al)[...,None]; a=a*(1-k)+np.array(col,np.float32)*k if not isinstance(col,np.ndarray) else a*(1-k)+col*k
# облака - плоские полосы
def cloud(cx,cy,w,h,n=6):
    k=Ink((W,H)) if False else None
    mk=Image.new("L",(W,H),0); d=ImageDraw.Draw(mk)
    for i in range(n):
        x=cx+rng.uniform(-w/2,w/2); y=cy+rng.uniform(-h,h); l=rng.uniform(.3,.7)*w; t=rng.uniform(9,18)
        d.rounded_rectangle((x-l/2,y-t/2,x+l/2,y+t/2),t/2,fill=255)
    over(np.asarray(mk.filter(ImageFilter.GaussianBlur(5)).point(lambda v:max(0,min(255,(v-105)*8))))/255.,(156,192,178),.92)
for c in ((500,170,700,30),(1250,330,800,34),(1900,120,600,26),(2350,400,800,30),(mx-60,330,560,24),(3650,440,700,26),(850,430,800,28)): cloud(*c)
# горы: тёмный гребень тает книзу
def ridge(base,amp,seed,top,bot):
    q=random.Random(seed); y=np.zeros(W)
    for k in range(1,9): y+=np.sin(np.arange(W)/W*math.tau*k*1.7+q.uniform(0,7))*amp/k**.9
    n=np.cumsum(np.random.default_rng(seed).normal(0,1.1,W)); n-=np.linspace(n[0],n[-1],W); y=base+y+np.convolve(n,np.ones(5)/5,"same")*.35
    d=yy-y[None,:]; mk=np.clip(d,0,1)*(yy<664); f=np.clip(d/150,0,1)[...,None]
    over(mk.astype(np.float32),np.array(top,np.float32)*(1-f)+np.array(bot,np.float32)*f)
ridge(500,38,3,(62,98,122),(128,166,160)); ridge(560,34,11,(38,68,98),(112,152,152))
# вода
wt=ramp([(662,(104,152,152)),(760,(70,124,136)),(941,(52,104,122))]); over((yy>=662)*np.ones((1,W),np.float32),wt)
im=Image.fromarray(np.clip(a*LN[...,None],0,255).astype(np.uint8))
far,_=cut(O,[(543,622),(560,606),(578,592),(650,600),(645,662),(545,662)])
home,_=cut(O,[(622,658),(625,652),(668,640),(668,629),(643,627),(642,622),(672,614),(700,592),(721,570),(718,558),(726,552),(738,557),(904,538),(907,532),(918,532),(930,545),(945,572),(958,585),(985,603),(1014,621),(1009,630),(994,630),(990,640),(982,640),(982,696),(640,696),(638,664)])
lhouse,_=cut(O,[(0,478),(84,478),(92,474),(102,475),(110,486),(112,495),(140,530),(184,570),(180,579),(150,573),(151,682),(108,682),(100,700),(0,700)])
bridge,_=cut(O,[(1063,628),(1072,628),(1094,610),(1130,593),(1177,578),(1180,576),(1284,574),(1330,588),(1368,604),(1386,622),(1386,662),(1362,650),(1310,632),(1303,662),(1282,662),(1281,630),(1200,630),(1199,662),(1177,662),(1177,630),(1130,642),(1100,662),(1064,664)])
rhouse,_=cut(O,[(1671,295),(1655,300),(1650,320),(1565,385),(1482,419),(1490,430),(1470,440),(1475,455),(1490,466),(1530,455),(1535,470),(1533,510),(1545,522),(1412,537),(1402,540),(1405,550),(1362,588),(1370,593),(1384,597),(1384,662),(1671,662)])
for x,k,fl in ((560,.8,0),(1480,1,1),(1620,1.1,0),(2010,.9,1),(2760,.9,0),(3230,1,1),(3340,.9,0)):
    s=scaled(far,k,fl); put(im,s,(x,664-s.height))
s=scaled(bridge,1.0); put(im,s,(2230,664-s.height)); 
s=scaled(home,1.35); put(im,s,(760,692-s.height)); s=scaled(home,1.2,True); put(im,s,(1830,686-s.height)); s=scaled(home,.95); put(im,s,(2560,672-s.height))
put(im,rhouse,(D+1359,292))
lh=scaled(lhouse,1.25); put(im,lh,(0,700-lh.height))
# отражения
A=np.asarray(im).astype(np.float32).copy(); base=A.copy()
for y in range(696,800):
    sy=2*690-y; sh=int(5*math.sin(y*.9)+3*math.sin(y*2.3)); k=.42*(1-(y-696)/110)
    row=np.roll(base[sy],sh,0); A[y]=A[y]*(1-k)+row*k
im=Image.fromarray(A.astype(np.uint8)); w=Ink((W,300),INK,seed=5)
for i in range(420):
    x,y=rng.uniform(0,W),rng.uniform(4,280)**1; l=rng.uniform(30,190); c=(196,214,192,rng.randint(70,170)) if rng.random()<.6 else (30,72,96,130)
    w.line([(x,y),(x+l,y+rng.uniform(-1,1))],rng.uniform(1,2.4),c,.6)
for i in range(330):      # лунная дорожка
    y=rng.uniform(2,290); x=mx+rng.gauss(0,46+y*.42); l=rng.uniform(20,110)
    w.line([(x-l/2,y),(x+l/2,y)],rng.uniform(2,5),(252,204,152,rng.randint(130,235)),.5)
put(im,w.done(),(0,664))
# ветка клёна
R=np.asarray(O).astype(int); rr,gg,bb=R[...,0],R[...,1],R[...,2]
red=((rr>gg+75)&(rr>bb+75)&(gg<150))|((rr+gg+bb)<150); red[335:]=0; red[:,372:]=0
lb,n=label(binary_dilation(red,iterations=2)); keep=lb==np.bincount(lb[lb>0]).argmax(); mk=binary_closing(red&keep,iterations=1)
br=O.convert("RGBA"); br.putalpha(Image.fromarray((mk*255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(.7))); br=br.crop((0,0,372,336)); put(im,scaled(br,1.45),(0,0))
# ---- настил
def planks(w,h,body,edge,seed):
    k=Ink((w,h+110),INK,seed)
    k.d.rectangle((0,0,w*Z,h*Z),fill=body+(255,))
    x=-20
    while x<w:
        n=x+k.r.randint(62,92); t=k.r.randint(-12,12); c=tuple(max(0,min(255,v+t)) for v in body)+(255,)
        k.d.polygon([((x+14)*Z,0),((n+14)*Z,0),(n*Z,h*Z),(x*Z,h*Z)],fill=c); k.line([(n+14,0),(n,h)],2.6)
        for j in range(6):
            u,y=k.r.uniform(x+8,n-14),k.r.uniform(5,h-5); k.line([(u,y),(u+k.r.uniform(8,30),y)],1.1,tuple(int(v*.6) for v in body)+(150,),.5)
        for yy_ in (9,h-10): k.d.ellipse(((x+22)*Z,yy_*Z,(x+26)*Z,(yy_+4)*Z),fill=k.ink)
        x=n
    k.line([(0,1),(w,1)],4)
    k.poly([(-5,h),(w+5,h),(w+5,h+26),(-5,h+26)],edge+(255,),4)
    for x in range(40,w,210):
        k.poly([(x,h+26),(x+44,h+26),(x+44,h+120),(x,h+120)],(58,52,56,255),4)
        for j in range(9): u=x+k.r.uniform(5,38); y=k.r.uniform(h+34,h+80); k.line([(u,y),(u,y+26)],1.6,(196,166,136,170))
    return k.done(LN,.8)
B0,B1=1520,2180
dk=planks(W,84,(206,168,136),(120,92,78),2); put(im,dk,(0,802))
# тёмный мост
rail=Ink((B1-B0+60,190),INK,seed=6); RED=(214,74,58,255); L=B1-B0
rb=planks(L,84,(186,84,66),(150,50,42),9); put(im,rb,(B0,802))
for y in (58,96): rail.poly([(30,y),(30+L,y),(30+L,y+12),(30,y+12)],RED,3.5)
for x in range(30,31+L,110):
    rail.poly([(x-10,30),(x+10,30),(x+10,150),(x-10,150)],RED,4); rail.oval((x,22),12,13,(34,42,58,255),4)
put(im,rail.done(LN,.6),(B0-30,660))
# столбы пристани
for x in (150,470,1420,2290,2780,3300,4080):
    p=Ink((60,150),INK,seed=x); p.poly([(8,14),(52,14),(52,146),(8,146)],(70,60,60,255),4); p.oval((30,14),22,8,(214,180,146,255),4)
    for j in range(16): u,y=p.r.uniform(13,47),p.r.uniform(28,110); p.line([(u,y),(u,y+p.r.uniform(10,30))],2,(206,172,140,190))
    put(im,p.done(LN),(x,684))
# столбик для ручного фонаря
p=Ink((110,330),INK,seed=77); p.poly([(20,10),(36,10),(36,322),(20,322)],(82,66,62,255),4); p.poly([(8,24),(96,24),(96,36),(8,36)],(82,66,62,255),4); put(im,p.done(LN),(610,494))
halves(im,"village"); im.save(B/"village_full.png")
# ---- отдельные предметы
lamp,_=cut(O,[(500,474),(504,478),(512,518),(520,520),(520,529),(534,545),(541,572),(534,598),(518,612),(514,612),(514,621),(476,621),(476,612),(460,600),(450,575),(456,546),(472,529),(472,520),(480,518)])
save(lamp,"lamp_lit"); q=np.asarray(lamp).astype(np.float32).copy(); g=q[...,:3].mean(-1,keepdims=True); q[...,:3]=(q[...,:3]*.35+g*.3)*np.array((.85,.85,1.05)); save(Image.fromarray(np.clip(q,0,255).astype(np.uint8)),"lamp_off")
lan,(lx,ly)=cut(O,[(1540,582),(1552,588),(1563,602),(1558,612),(1565,622),(1600,632),(1628,650),(1622,664),(1584,668),(1584,726),(1602,730),(1602,752),(1584,758),(1583,816),(1502,816),(1501,758),(1482,752),(1482,730),(1503,726),(1503,668),(1458,660),(1456,650),(1480,638),(1508,622),(1522,614),(1518,604),(1524,592)])
big=scaled(lan,1.45); save(big,"stone_lit"); q=np.asarray(big).astype(np.float32).copy()
h,w0=q.shape[:2]; lum=q[...,:3].sum(-1); yk=np.arange(h)[:,None]/1.45+ly; xk=np.arange(w0)[None,:]/1.45+lx
win=(yk>676)&(yk<720)&(xk>1512)&(xk<1576)&(lum>470); q[win,:3]=(34,52,72); q[...,:3]*=np.array((.82,.88,.98)); save(Image.fromarray(np.clip(q,0,255).astype(np.uint8)),"stone_off")
leaf_a=(rr>gg+70)&(rr>bb+70); leaf_a[:]&=False; bx=(1284,742,1346,786); sub=(rr>gg+70)&(rr>bb+60); leaf_a[bx[1]:bx[3],bx[0]:bx[2]]=sub[bx[1]:bx[3],bx[0]:bx[2]]
lf=O.convert("RGBA"); lf.putalpha(Image.fromarray((binary_fill_holes(leaf_a)*255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(.6))); save(scaled(lf.crop(bx),1.3),"leaf")
# карп
c=(rr>gg+6)&(rr>bb+22)&(rr>105); c[:,:752]=0; c[424:]=0
wh=Image.new("L",O.size,0); d=ImageDraw.Draw(wh)
d.line([(858,366),(876,380),(888,400),(910,416),(950,424),(1000,417),(1050,422),(1085,443),(1115,462),(1160,466),(1200,456)],fill=255,width=11,joint="curve"); d.line([(756,367),(720,376),(690,377),(660,387),(645,403),(643,418),(652,430)],fill=255,width=11,joint="curve"); d.line([(655,429),(692,433),(730,420),(756,405),(774,392)],fill=255,width=11,joint="curve")
for yq in range(300): c[yq,:]&=True
lb,n=label(c); c=lb==np.bincount(lb[lb>0]).argmax(); c=binary_fill_holes(binary_dilation(c,iterations=3))
al=ImageChops.lighter(Image.fromarray((c*255).astype(np.uint8)),wh).filter(ImageFilter.GaussianBlur(.8))
f=O.convert("RGBA"); f.putalpha(al); save(f.crop((632,0,1672,480)),"carp")
# колокольня
def bell(ok):
    t=Ink((420,560),INK,seed=31); w_=(92,70,64,255)
    if ok is None:
        for x in (50,340): t.poly([(x,90),(x+32,90),(x+36,552),(x-4,552)],w_)
        for y in (150,470): t.poly([(20,y),(402,y),(402,y+22),(20,y+22)],w_)
        t.poly([(0,92),(60,44),(110,20),(312,20),(362,44),(420,92),(400,104),(20,104)],(38,56,84,255))
        for x in range(40,400,24): t.line([(x,98),(210+(x-210)*.55,24)],2.2,(120,150,166,255))
        t.poly([(96,8),(326,8),(326,24),(96,24)],(38,56,84,255)); t.line([(210,172),(210,206)],9,(196,166,130,255))
        return t.done(LN)
    b=Ink((220,250),INK,seed=33); g=(120,148,120,255)
    b.oval((110,18),18,14,(0,0,0,0),7)
    b.poly([(60,40),(84,28),(136,28),(160,40),(172,90),(178,170),(196,226),(24,226),(42,170),(48,90)],g,6)
    for y in (62,150,170): b.line([(52,y),(168,y)],3)
    for x in (84,110,136): b.line([(x,64),(x,148)],2.4)
    b.oval((110,196),15,15,(196,176,110,255),4)
    if not ok: b.line([(152,42),(134,82),(150,112),(126,150),(140,186),(122,224)],7,a=.4); b.line([(150,112),(168,128)],4); b.line([(126,150),(104,164)],4)
    else: b.line([(152,42),(134,82),(150,112),(126,150),(140,186),(122,224)],5,(214,232,170,255),.4)
    return b.done(LN)
save(bell(None),"tower"); save(bell(0),"bell_cracked"); save(bell(1),"bell_ok")
# кувшин и колотушка для инвентаря и миров
def jug(c):
    j=Ink((130,150),(24,18,16),seed=4); j.oval((98,72),24,30,(0,0,0,0),10); j.oval((98,72),24,30,(0,0,0,0),0)
    j.poly([(44,14),(90,14),(84,44),(108,76),(104,118),(86,140),(44,140),(24,118),(22,76),(48,44)],(186,98,58,255),5); j.line([(26,86),(104,86)],5,(238,196,130,255)); j.line([(26,98),(104,98)],3,(238,196,130,255))
    if c: j.oval((67,16),24,9,c,4)
    else: j.oval((67,16),24,9,(60,30,22,255),4)
    return j.done(paper(150,130))
save(jug(None),"jug"); save(jug((250,214,160,255)),"jug_moon"); save(jug((178,214,120,255)),"jug_slime")
h=Ink((150,150),(24,18,16),seed=9); h.poly([(24,132),(14,120),(84,50),(96,62)],(168,112,60,255)); h.poly([(60,40),(94,8),(140,54),(108,88)],(190,132,74,255)); h.line([(72,28),(118,76)],4); h.line([(82,18),(128,65)],4); save(h.done(paper(150,150)),"mallet")
