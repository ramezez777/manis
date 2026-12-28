from PIL import Image
a=Image.open('build/village_full.png').convert('RGB'); W='../art/world/'
b=a.copy()
for f,p in (('stone_off',(1250,480)),('lamp_off',(650,528)),('carp',(2628+632,0)),('tower',(3420,270)),('bell_cracked',(3520,470)),('leaf',(380,840))):
    s=Image.open(W+f+'.png'); b.paste(s,p,s)
o=Image.new('RGB',(1433,1900),(128,128,128))
for i in range(3): o.paste(b.crop((i*1433,0,i*1433+1433,941)).resize((1433//2,470)),((i%2)*717,(i//2)*475))
m=Image.open('build/market_full.png').convert('RGB').resize((1433,321)); o.paste(m,(0,950))
x=0;y=1280
for f in ('lamp_lit','lamp_off','stone_lit','stone_off','leaf','key1','key2','jug','jug_moon','jug_slime','mallet','bell_ok','bell_cracked','cabbage','bed_grown','rabbit','imp','shell_nokey'):
    s=Image.open(W+f+'.png')
    if x+s.width>1433: x=0;y+=290
    o.paste(s,(x,y),s); x+=s.width+6
o.save('build/p.png')
