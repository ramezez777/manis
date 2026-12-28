from common import *
import shutil
hall=built("hall"); hall.save(ART/"world"/"hall.png")
# выход из мира: рама, в которой виден зал
fr=hall.crop((1254,78,1408,308)).convert("RGBA"); fr.paste(hall.crop((560,60,1060,790)).resize((126,184),Image.LANCZOS),(14,28))
m=Image.new("L",fr.size,0); ImageDraw.Draw(m).polygon([(2,18),(60,16),(76,2),(92,16),(151,18),(151,228),(2,228)],fill=255); fr.putalpha(m); save(scaled(fr,1.25),"exit")
# снятые замки: петля двери без замка
for i,x in enumerate((736,823)):
    p=hall.crop((783,200,821,280)).resize((48,80),Image.LANCZOS).convert("RGBA"); m=Image.new("L",p.size,0); ImageDraw.Draw(m).rectangle((4,4,43,75),fill=255); p.putalpha(m.filter(ImageFilter.GaussianBlur(2))); save(p,f"lock{i+1}")
s=Ink((250,46),(70,96,40),seed=2); s.poly([(8,24),(40,10),(110,14),(170,6),(236,18),(242,30),(180,40),(100,36),(40,42)],(178,214,120,215),3); s.line([(60,20),(120,24)],3,(236,246,200,255)); save(s.done(),"slime")
