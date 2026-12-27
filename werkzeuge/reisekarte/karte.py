"""Reisekarte des aufgetauchten Berlin, 3200 x 1800: Luftbild mit Wassertiefen. Schreibt karten/berlin_karte.webp und karten/berlin_gelaende.json"""
import numpy as np, cv2, json, sys, os
Z=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../karten/')
W,H=3200,1800; rng=np.random.default_rng(9); f32=np.float32
def rausch(sx,sy=None,seed=0,okt=5,rau=.55):
    r=np.random.default_rng(seed); sy=sy or sx; a=np.zeros((H,W),f32); g=1.0; s=0
    for _ in range(okt):
        n=r.standard_normal((max(3,int(H/sy)+3),max(3,int(W/sx)+3))).astype(f32); a+=g*cv2.resize(n,(W,H),interpolation=cv2.INTER_CUBIC); s+=g; g*=rau; sx=max(2,sx/2); sy=max(2,sy/2)
    return a/s
Y,X=np.mgrid[0:H,0:W].astype(f32)
def linie(p,dicke,weich=0):
    m=np.zeros((H,W),np.uint8); q=np.array(p,f32)
    # Catmull-Rom
    P=np.vstack([2*q[0]-q[1],q,2*q[-1]-q[-2]]); l=[]
    for i in range(1,len(P)-2):
        for t in np.linspace(0,1,24,endpoint=False):
            a,b,c,d=P[i-1:i+3]; l.append(.5*((2*b)+(-a+c)*t+(2*a-5*b+4*c-d)*t*t+(-a+3*b-3*c+d)*t**3))
    l.append(P[-2]); l=np.array(l); cv2.polylines(m,[np.round(l*16).astype(np.int32)],False,255,dicke,cv2.LINE_AA,4)
    return (cv2.GaussianBlur(m,(0,0),weich) if weich else m).astype(f32)/255
spree=[(3260,1700),(2960,1560),(2510,1256),(2120,1010),(1870,860),(1760,800),(1560,690),(1380,600),(1180,600),(1000,690),(820,760),(640,700),(420,820),(200,700),(-40,720)]
kanal=[(2470,1270),(2150,1330),(1850,1260),(1560,1190),(1300,1130),(1060,1040),(900,900),(820,780)]
havel=[(150,-40),(120,300),(190,640),(90,980),(150,1350),(60,1840)]
def hugel(x,y,r,h): return h*np.exp(-(((X-x)**2+(Y-y)**2)/(2*r*r)))
n1=rausch(520,seed=1); n2=rausch(120,seed=2,okt=6)
h=-6.2+n1*12+n2*4.5
h+=np.clip((420-Y)/420,0,1)*13+np.clip((X-2300)/900,0,1)*np.clip((900-Y)/900,0,1)*8      # Barnim
h+=np.clip((Y-1330)/470,0,1)*12                                                       # Teltow
h+=hugel(460,1090,95,46)+hugel(470,1240,190,9)+hugel(330,1330,120,13)+hugel(1560,1420,70,17)+hugel(2010,560,90,13)+hugel(1980,800,120,9)+hugel(1560,330,60,16)+hugel(1200,1600,70,20)+hugel(1770,1500,210,8)
h-=linie(spree,150,46)*17+linie(kanal,40,12)*9+linie(havel,300,60)*30
h-=hugel(1040,870,260,3)
# Haeuserblocks: je Bezirk ein gedrehtes Raster
bez=[(1970,770,.32,30,22),(1310,930,.02,34,24),(1700,560,-.5,28,20),(2300,640,.55,30,20),(2400,1000,.7,32,22),(1900,1250,.12,30,20),(1550,1400,-.05,32,21),(1150,1350,.4,34,24),(800,1080,-.12,36,24),(640,900,.05,34,24),(700,1380,.62,44,34),(1080,480,-.3,32,22),(2250,1560,.25,38,26),(1500,240,-.1,34,24),(2800,900,.05,52,20),(2850,300,.0,58,18),(1050,1650,-.4,46,34),(350,480,.1,44,30)]
wx=X+n2*14; wy=Y+cv2.flip(n2,1)*14
d=np.stack([((wx-b[0])**2+(wy-b[1])**2) for b in bez]); wer=np.argmin(d,0); del d
haus=np.zeros((H,W),f32); hoch=np.zeros((H,W),f32); ton=np.zeros((H,W),f32)
for i,(cx,cy,w,bx,by) in enumerate(bez):
    m=wer==i; c,s=np.cos(w),np.sin(w); u=((X-cx)*c+(Y-cy)*s)[m]; v=(-(X-cx)*s+(Y-cy)*c)[m]
    iv=np.floor(v/by); u=u+ (iv%3)*bx*.21; iu=np.floor(u/bx); fu=u-iu*bx; fv=v-iv*by
    z=np.abs(np.sin(iu*127.1+iv*311.7+i*17.3)*43758.5453)%1; z2=np.abs(np.sin(iu*269.5+iv*183.3+i*7.1)*28001.83)%1
    st=3.1+(np.abs(iu)%5==0)*2.2
    drin=(fu>st)&(fu<bx-1.2)&(fv>st)&(fv<by-1.2); hof=(np.abs(fu-(bx+st)/2)<bx*.17)&(np.abs(fv-(by+st)/2)<by*.15)&(z2<.72)
    kaputt=(z>.80)|((z>.6)&(fu>bx*.55))
    a=(drin&~hof&~kaputt).astype(f32); haus[m]=a; hoch[m]=a*(3+z2*9); ton[m]=z2
park=np.zeros((H,W),np.uint8)
cv2.ellipse(park,(1010,850),(255,92),2,0,360,255,-1,cv2.LINE_AA); cv2.ellipse(park,(430,1220),(250,330),0,0,360,255,-1,cv2.LINE_AA); cv2.ellipse(park,(2780,1480),(130,80),30,0,360,255,-1); cv2.ellipse(park,(1770,1500),(210,110),0,0,360,255,-1); cv2.circle(park,(1560,330),70,255,-1); cv2.circle(park,(2030,640),58,255,-1); cv2.circle(park,(880,1620),75,255,-1); cv2.circle(park,(250,900),80,255,-1); cv2.circle(park,(1970,770),62,255,-1)
pk=cv2.GaussianBlur(park,(0,0),7).astype(f32)/255; frei=np.clip(1-pk*1.5,0,1)
fl=np.maximum(linie(spree,56),np.maximum(linie(kanal,20),linie(havel,190))); haus*=(fl<.2); haus*=(frei>.5)
haus*=(rausch(200,seed=5)>-.45+np.clip((X-2700)/900,0,.5)+np.clip((500-X)/900,0,.4))
hs=cv2.GaussianBlur(haus,(0,0),.7); hoch*=haus
wasser=h<0
ueber=(h+hoch*1.4)>0           # Daecher, die aus dem Wasser schauen
tiefe=np.clip(-h/22,0,1)
# Farben (BGR, 0..1)
tief=np.array([.088,.072,.046],f32); flach=np.array([.215,.200,.125],f32); asche=np.array([.205,.225,.240],f32); lehm=np.array([.150,.205,.265],f32); moos=np.array([.135,.190,.170],f32); rost=np.array([.12,.20,.36],f32)
b=tief+(flach-tief)*(np.exp(-tiefe*5.5))[...,None]
b*= (1+.10*rausch(46,14,seed=6,okt=4))[...,None]
n3=rausch(34,seed=7,okt=5); land=asche+(lehm-asche)*np.clip(.5+n1*.7,0,1)[...,None]; land=land+(moos-land)*np.clip(n3*.8-.1+pk*.35,0,.75)[...,None]; land*=(1+.32*n3)[...,None]
gx=cv2.Sobel(cv2.GaussianBlur(h,(0,0),2.2),cv2.CV_32F,1,0); gy=cv2.Sobel(cv2.GaussianBlur(h,(0,0),2.2),cv2.CV_32F,0,1); licht=np.clip(1-(gx+gy)*.20,.45,1.6); land*=licht[...,None]
k=np.clip(h*1.4+.5,0,1)[...,None]; b=b*(1-k)+land*k
saum=np.exp(-(h/1.1)**2)*.5; b+=saum[...,None]*np.array([.11,.13,.13],f32)                          # Schaumkante
# versunkene Haeuser schimmern durch
b+= (haus*wasser*~ueber*np.exp(-tiefe*6))[...,None]*np.array([.050,.050,.030],f32)
schatten=cv2.GaussianBlur(np.roll(haus*ueber,(4,3),(0,1)).astype(f32),(0,0),1.3); b*=(1-.55*schatten)[...,None]
dach=np.array([.215,.235,.255],f32)*(.62+.7*ton)[...,None]; dach=dach+(rost-dach)*np.clip((ton-.72)*2.2,0,.6)[...,None]; dach*=(1+.35*n3)[...,None]
kante=np.clip(cv2.Sobel(hs,cv2.CV_32F,1,1)*.0+(hs-np.roll(hs,(1,1),(0,1)))*1.2,-.25,.5); a=(hs*ueber)[...,None]; b=b*(1-a)+(dach+kante[...,None]*.35)*a
# tote Baeume
bm=np.zeros((H,W),np.uint8); py,px=np.nonzero((park>0)&(h>-3)&~((np.abs(X-1770)<205)&(np.abs(Y-1500)<100))&(((X-1970)**2+(Y-770)**2)>66**2)); wahl=rng.integers(0,len(px),5200)
for i in wahl: cv2.circle(bm,(int(px[i]),int(py[i])),int(rng.integers(1,4)),int(rng.integers(90,255)),-1,cv2.LINE_AA)
bs=cv2.GaussianBlur(np.roll(bm,(3,2),(0,1)),(0,0),1.2).astype(f32)/255; bf=bm.astype(f32)/255; b*=(1-.5*bs)[...,None]; b=b*(1-bf[...,None]*.8)+np.array([.10,.155,.165],f32)*bf[...,None]*.8
# Flughafen, Strassen, Ringbahn
g=np.zeros((H,W),np.uint8)
for q in [((1600,1470),(1940,1470)),((1600,1535),(1940,1535))]: cv2.line(g,q[0],q[1],255,11,cv2.LINE_AA)
cv2.ellipse(g,(1770,1500),(196,92),0,0,360,200,4,cv2.LINE_AA)
b=b*(1-g[...,None]/255*.6)+np.array([.25,.26,.27],f32)*(g[...,None]/255*.6)
def strasse(p,d,st,far=(.20,.225,.245)):
    global b
    m=linie(p,d,.6)*st*np.clip((h+6)/7,.12,1); b=b*(1-m[...,None])+np.array(far,f32)*m[...,None]
strasse([(620,900),(1010,866),(1310,930)],9,.7); strasse([(1310,930),(1660,850),(1970,770)],8,.7); strasse([(1970,770),(2360,850),(2800,860),(3240,840)],9,.7); strasse([(1970,770),(2010,560),(2100,300),(2140,-20)],7,.6); strasse([(1500,1840),(1560,1420),(1500,1100),(1480,820),(1470,560),(1500,240),(1480,-20)],7,.6); strasse([(800,1080),(1100,1190),(1500,1230)],7,.55); strasse([(2360,850),(2510,1220),(2560,1500)],6,.5)
ring=[(720,1200),(620,960),(700,640),(1000,470),(1400,400),(1800,420),(2250,440),(2540,640),(2620,980),(2560,1300),(2280,1420),(1900,1400),(1500,1500),(1150,1390),(860,1330),(720,1200)]
strasse(ring,5,.85,(.30,.33,.36)); strasse(ring,2,.8,(.10,.12,.16))
strasse([(-20,860),(620,960),(860,1040),(1240,760),(1560,700),(1970,800),(2400,980),(2620,1000),(3240,1230)],4,.85,(.30,.33,.36))
# Tiefenlinien und Gitter wie auf einer Seekarte
for t,s in [(-4,.10),(-10,.08),(-18,.07)]:
    m=(np.abs(cv2.GaussianBlur(h,(0,0),3)-t)<.16)&~(ueber&(haus>0)); b+=cv2.GaussianBlur(m.astype(f32),(0,0),.7)[...,None]*np.array([.9,.75,.25],f32)*s
gi=np.zeros((H,W),f32); gi[::200]=1; gi[:,::200]=1; b+=gi[...,None]*np.array([.030,.026,.010],f32)
# Dunst
du=np.clip(rausch(420,150,seed=11,okt=4)*.9+.05,0,.55)[...,None]; b=b*(1-du*.34)+np.array([.22,.21,.19],f32)*du*.34
b*=(1+.05*np.random.default_rng(3).standard_normal((H,W)).astype(f32))[...,None]
gr=b.mean(-1,keepdims=True); b=gr+(b-gr)*.78; b=np.clip(b*1.6,0,1)**.88
cv2.imwrite(Z+'berlin_karte.webp',(b*255).astype(np.uint8),[cv2.IMWRITE_WEBP_QUALITY,86])
kl=lambda a:cv2.resize(a.astype(f32),(160,90),interpolation=cv2.INTER_AREA)
hk=kl(h); hb=kl((haus*ueber)); fk=kl(fl); t=np.zeros((90,160),int); t[hb>.14]=1; t[(hk>2.5)&(fk<.3)]=2; t[fk>.35]=0
json.dump({"g":''.join(map(str,t.flatten()))},open(Z+'berlin_gelaende.json','w')); print(np.bincount(t.flatten()),os.path.getsize(Z+'berlin_karte.webp')//1024,'KB')
