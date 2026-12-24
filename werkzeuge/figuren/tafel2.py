s=open('/home/claude/figur/szenevgl2.py').read(); i=s.index("c=(520*K"); exec(s[:i])
ORT.clear(); ORT.update({'strippe':(745,470,45),'strippew':(850,560,45),'kira':(985,520,-20)})
neu('2').crop((560*K,310*K,1180*K,610*K)).save(A+'karte_schritt2.jpg',quality=91)
f=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',26); W=Image.new('RGB',(2040,1728),(24,24,24)); d=ImageDraw.Draw(W)
for i,(n,t) in enumerate((('strippe2','Strippe, Mann'),('strippew2','Strippe, Frau'),('kira2','Kira Nowak'))):
    g=Image.open(f'{A}{n}_1.png').convert('RGB').crop((40,75,598,900)); g=g.resize((676,1000),Image.LANCZOS); x=i*680+2; W.paste(g,(x,48)); d.text((x+14,9),t,font=f,fill=(230,226,214)); W.paste(Image.open(f'{A}{n}_k.png').convert('RGB').resize((676,676),Image.LANCZOS),(x,1052))
W.save(A+'bild_schritt2.jpg',quality=91)
