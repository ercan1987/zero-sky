from PIL import Image,ImageFilter,ImageEnhance,ImageDraw,ImageFont
import json,math,numpy as np
G='/home/claude/nach-der-ebbe/'; A='/home/claude/figur/aus/'; K=2
bg=Image.open(G+'karten/alex.png').convert('RGB').crop((800,1100,2400,2000)).resize((1600*K,900*K),Image.LANCZOS)
def schatten(im,x,y,b=30):
    s=Image.new('L',im.size,0); d=ImageDraw.Draw(s); d.ellipse((x-b*K,y-b*.42*K,x+b*K,y+b*.42*K),fill=190); d.polygon([(x-b*.6*K,y),(x+b*.6*K,y),(x+b*2.6*K,y-b*1.0*K),(x+b*1.9*K,y-b*1.35*K)],fill=95); s=s.filter(ImageFilter.GaussianBlur(5*K)); im.paste((4,8,12),(0,0),s)
ORT={'strippe':(800,560,45),'bolle':(655,480,25),'krause':(960,470,40),'vesna':(1105,560,-20)}
def neu(v=''):
    im=bg.copy()
    for n,(x,y,d) in sorted(ORT.items(),key=lambda q:q[1][1]):
        f=Image.open(A+f'iso_{n}{v}_{d}.png').convert('RGBA'); a=np.array(f)[:,:,3]; fuss={'strippe':.0,'bolle':0,'krause':0,'vesna':0}
        ys=np.where(a[:, 250:390].max(1)>120)[0].max(); s=78*K/234; f=f.resize((int(640*s),)*2,Image.LANCZOS); rgb=ImageEnhance.Brightness(f.convert('RGB')).enhance(1.5); rgb=ImageEnhance.Color(rgb).enhance(.95).filter(ImageFilter.UnsharpMask(1.2,60,0)); f=Image.merge('RGBA',(*rgb.split(),f.split()[3])); schatten(im,x*K,y*K); im.paste(f,(int(x*K-320*s),int((y+7)*K-ys*s)),f)
    return im
c=(520*K,300*K,1240*K,640*K); a=neu().crop(c); n=neu('2').crop(c)
ft=ImageFont.truetype(__import__('glob').glob(G+'schrift*/*.ttf')[0] if __import__('glob').glob(G+'schrift*/*.ttf') else '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',44)
W=Image.new('RGB',(a.width,a.height*2+12),(20,24,28))
for i,(q,t) in enumerate(((a,'Erster Entwurf'),(n,'Neu: Endzeit'))):
    d=ImageDraw.Draw(q); b=d.textbbox((0,0),t,font=ft); H=q.height; d.rectangle((0,H-b[3]-30,b[2]+44,H),fill=(12,18,22)); d.text((22,H-b[3]-18),t,font=ft,fill=(235,235,225)); W.paste(q,(0,i*(a.height+12)))
W.save(A+'vergleich2.jpg',quality=90); n.save(A+'neu2.jpg',quality=92)
