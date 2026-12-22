import re
s=open('/home/claude/render/ton.py').read()
s=s.replace("/home/claude/spiel/audio/","/home/claude/nach-der-ebbe/audio/")
kopf=s[:s.index("# --- Titel")];fxs=s[s.index("# --- Effekte"):]
neu='''
def saw(n,dur,det=.006,voices=5,cut=1800,res=0,env_=None,sweep=None):
    t=np.arange(int(dur*SR))/SR;o=np.zeros(len(t))
    for k in range(voices):
        d=1+det*(k-(voices-1)/2)/max(1,(voices-1)/2);ph=(mf(n)*d*t+k*.37)%1;o+=2*ph-1
    o/=voices
    if sweep is not None:
        a,b=sweep;m=np.linspace(0,1,len(t));o=lp(o,a)*(1-m)+lp(o,b)*m
    else:o=lp(o,cut,4)
    return o
def pad2(n,dur,cut=900):
    o=saw(n,dur,.008,7,cut);t=np.arange(len(o))/SR;e=np.minimum(t/(dur*.3),1)*np.minimum((dur-t)/(dur*.3),1);return o*e*(1+.12*np.sin(2*np.pi*.3*t))*.34
def bs(n,dur,cut=500):
    o=saw(n,dur,.004,3,cut)+.7*np.sin(2*np.pi*mf(n-12 if n>40 else n)*np.arange(int(dur*SR))/SR);t=np.arange(len(o))/SR;return o*np.minimum(t/.004,1)*np.exp(-t/(dur*.6))*np.minimum((dur-t)/.01,1).clip(0,1)*.6
def arp(n,dur=.22,cut=2600):
    t=np.arange(int(dur*SR))/SR;o=np.sign(np.sin(2*np.pi*mf(n)*t))*.5+saw(n,dur,.005,2,6000)*.6;return lp(o,cut)*np.exp(-t/(dur*.35))*np.minimum(t/.002,1)*.35
def lead(n,dur,cut=2400):
    t=np.arange(int(dur*SR))/SR;ph=2*np.pi*mf(n)*(t+.004/5*np.sin(2*np.pi*5*t)*np.minimum(t/.4,1));o=sum(np.sin(k*ph*(1+d))/k for k in range(1,12) for d in(-.0025,.0025));e=np.minimum(t/.03,1)*np.minimum((dur-t)/.15,1).clip(0,1);return lp(o,cut)*e*.13
def kick():
    t=np.arange(int(.42*SR))/SR;return np.sin(2*np.pi*(46*t+5.2*(1-np.exp(-t/.028))))*np.exp(-t/.15)+hp(rng.normal(0,1,len(t)),3000)*np.exp(-t/.003)*.3
def snare():
    t=np.arange(int(.5*SR))/SR;return (bp(rng.normal(0,1,len(t)),900,7000)*np.exp(-t/.11)*.8+np.sin(2*np.pi*185*t)*np.exp(-t/.07)*.6)
def hat(d=.03):
    t=np.arange(int(.12*SR))/SR;return hp(rng.normal(0,1,len(t)),8000)*np.exp(-t/d)*.4
def regen(n):
    x=hp(rng.normal(0,1,n),2500)*.05;r=np.zeros(n);i=rng.integers(0,n-400,n//900)
    for j in i:r[j:j+200]+=rng.uniform(.05,.35)*np.exp(-np.arange(200)/30)*np.sin(np.arange(200)*rng.uniform(.5,1.4))
    return x+bp(r,800,9000)
def glitch(d=.3):
    t=np.arange(int(d*SR))/SR;f=np.repeat(rng.uniform(300,4000,12),len(t)//12+1)[:len(t)];return np.sign(np.sin(2*np.pi*np.cumsum(f)/SR))*(np.repeat(rng.random(24)>.45,len(t)//24+1)[:len(t)])*np.exp(-t/(d*.6))*.2
# --- Titel: langsame Neonflaeche in c-Moll
b=60/74;T=Tr(b*4*16);T.add(regen(T.n),0,.8,-.2);T.add(wind(T.n,120,420,.05),0,.22,.3)
ch=[(36,48,55,63,67),(36,48,55,62,68),(32,48,56,60,67),(34,46,53,62,65)]*2+[(29,53,56,60,68),(31,50,55,59,65),(36,48,55,63,67),(34,46,53,58,65)]+[(32,48,56,60,63),(34,50,53,58,65),(36,48,55,60,63),(36,48,55,62,67)]
for i,c in enumerate(ch):
    for n in c[1:]:T.add(pad2(n,b*4.8,700+60*(i%8)),i*4*b,.62,(n%5-2)*.3)
    T.add(bs(c[0],b*3.6,300),i*4*b,.75);T.add(bs(c[0],b*.8,300),(i*4+3)*b,.4)
    if i>=4:
        for k in range(16):T.add(arp(c[1+(k*3)%4]+12*(1+(k%5==4)),.3,900+130*(i%8)),(i*4+k*.25)*b,.34,.55*np.sin(k*.9))
    if i>=8:
        T.add(kick(),(i*4)*b,.55);T.add(kick(),(i*4+2.5)*b,.4);T.add(snare(),(i*4+2)*b,.20)
for t,n,d in [(16,75,3),(19,74,1),(20,72,4),(24,79,2),(26,75,2),(28,74,4),(32,80,3),(35,79,1),(36,77,2),(38,74,2),(40,75,3),(43,72,1),(44,74,4),(48,79,2),(50,80,2),(52,82,3),(55,77,1),(56,75,4),(60,79,4)]:T.add(lead(n,d*b,2000),t*b,.42,-.1)
T.out('musik_titel',.55,3.4,.75)
# --- Alex: verregneter Synth-Groove, 92 bpm
b=60/92;T=Tr(b*4*24);T.add(regen(T.n),0,.6,.2)
ch=[(33,57,60,64,71),(29,57,60,64,69),(36,55,60,64,71),(31,55,59,62,69)]*2+[(26,57,60,65,69),(28,56,59,64,68),(33,57,60,64,71),(33,57,60,64,67)]
ch=ch*2
for i,c in enumerate(ch):
    o=i*4
    for n in c[1:]:T.add(pad2(n,b*4.3,1000),o*b,.42,(n%5-2)*.3)
    for k,q in((0,0),(.75,0),(1.5,12),(2.5,0),(3,7),(3.5,12)):T.add(bs(c[0]+q,b*.6,650),(o+k)*b,.72)
    for k in(0,1.75,2.5):T.add(kick(),(o+k)*b,.72)
    for k in(1,3):T.add(snare(),(o+k)*b,.34)
    for k in np.arange(0,4,.5):T.add(hat(.02 if k%1 else .035),(o+k+(.04 if k%1 else 0))*b,.34 if k%1 else .2,.4)
    if i%4>=2 or i>=12:
        for k in range(8):T.add(arp(c[1+(k*3+i)%4]+12,.26,1700),(o+k*.5+.25)*b,.34,-.5+.14*k)
    if i%8==7:T.add(glitch(.4),(o+3.4)*b,.3,.5)
for o in(16,64):
    for t,n,d in[(0,76,1.5),(1.5,74,.5),(2,72,2),(4,71,1),(5,72,1),(6,69,2),(8,76,1),(9,79,1.5),(10.5,76,.5),(11,74,1),(12,74,1.5),(13.5,71,.5),(14,67,2),(16,69,2),(18,72,1),(19,77,1),(20,76,2),(22,74,1),(23,71,1),(24,72,3),(28,69,3)]:T.add(lead(n,d*b*.95),(t+o)*b,.40,.12)
T.out('musik_stadt',.28,1.8,.72)
# --- Offenes Wasser: Drohnen, Signale, Tiefe
T=Tr(88);T.add(regen(T.n),0,.5,-.3);T.add(wind(T.n,90,380,.05),0,.5,-.4);T.add(wind(T.n,500,1500,.08),0,.10,.5)
for i,(r_,q,z) in enumerate(((33,57,64),(33,57,63),(29,56,60),(31,58,62),(33,57,64),(28,56,59),(26,57,62),(33,57,60))):
    for n in(r_,r_+12,q,z):T.add(pad2(n,15,380+30*i),i*11,.72,(n%3-1)*.45)
for t in np.arange(0,88,5.5):
    for k in range(3):T.add(np.sin(2*np.pi*1244*np.arange(int(.09*SR))/SR)*np.hanning(int(.09*SR)),t+k*.17,.045,.7*np.sin(t))
for t,n in((4,76),(5.4,81),(9,79),(16,72),(17.5,76),(23,74),(30,83),(31.2,81),(35,76),(42,79),(43.5,84),(47,83),(55,76),(56.2,81),(59,88),(66,72),(67.5,77),(71,76),(78,74),(79.6,71),(83,76)):T.add(arp(n,2.6,1500)*1.0,t,.42,np.sin(t)*.7)
for t,a,c in((12,55,82),(36,49,73),(58,62,92),(74,46,69)):T.add(whale(6.5,a*1.6,c*1.6),t,.4,np.cos(t)*.6)
for t in(20,41,63,84):T.add(glitch(.5),t,.12,np.sin(t))
T.out('musik_wildnis',.6,4.5,.7)
# --- Kampf: 134 bpm, treibender Bass
b=60/134;T=Tr(b*4*20)
g=[33,33,36,31,33,33,29,28]
for i in range(20):
    o=i*4;r_=g[i//2%8] if i<16 else 33
    for k in range(4):T.add(kick(),(o+k)*b,.80)
    for k in(1,3):T.add(snare(),(o+k)*b,.42)
    for k in np.arange(0,4,.25):
        T.add(hat(.016),(o+k)*b,.26 if k%.5 else .16,.5*(-1)**int(k*4));T.add(bs(r_+(12 if int(k*4)%4==2 else 0)+(1 if i%4==3 and k>=3 else 0),b*.24,520+260*np.sin(i*.6+k)),(o+k)*b,.60)
    if i%2==0:
        for n in(r_+24,r_+27,r_+31):T.add(pad2(n,b*7.6,1300),o*b,.40,(n%3-1)*.5)
    if i%4==3:T.add(glitch(.45),(o+3)*b,.4,-.4);T.add(metal(180,.9,.3),(o+3.5)*b,.2,.4)
    if 4<=i<20:
        for k in range(16):T.add(arp([0,7,12,15,19,12,15,24][(k*3+i)%8]+r_+24,.16,1500+900*(i%4)),(o+k*.25)*b,.26,.6*np.sin(k))
for o in(32,64):
    for t,n,d in[(0,81,1.5),(1.5,80,.5),(2,81,1),(3,84,1),(4,83,2),(6,79,2),(8,76,3),(11,75,1),(12,76,1),(13,72,1),(14,71,2)]:T.add(lead(n,d*b,3200),(t+o)*b,.42,-.1)
T.out('musik_kampf',.16,1.1,.74)
'''
fxs+='''
t=np.arange(int(.55*SR))/SR;fx('blitz',hp(rng.normal(0,1,len(t)),1200)*(rng.random(len(t)//160+1).repeat(160)[:len(t)]>.5)*np.exp(-t/.13)+np.sign(np.sin(2*np.pi*100*t))*np.exp(-t/.2)*.4,.6)
def zl(f0,f1,d,v=.4):
    t=np.arange(int(d*SR))/SR;return np.sin(2*np.pi*np.cumsum(np.linspace(f0,f1,len(t)))/SR)*np.exp(-t/(d*.4))
fx('klick',zl(2400,1900,.05),.25);fx('zug',np.r_[zl(880,880,.08),zl(1320,1320,.2)],.3)
fx('quest',np.concatenate([lead(n,.16,3000) for n in(69,76,81)]+[lead(84,.7,3000)]),.5);fx('stufe',np.concatenate([arp(n,.12,4000) for n in(69,72,76,81,84,88)]+[lead(93,.9,3200)*1.6]),.5)
'''
fxs=fxs.replace("fx(f'schritt{i}',y+lp(N(.16),260)*E(.16,.03)*1.4,.35)","fx(f'schritt{i}',y*.35+lp(N(.16),420)*E(.16,.022)*1.6+bp(N(.16),200,900)*E(.16,.05)*.4+metal(210+30*i,.16,.03)*.25,.32)")
exec(compile(kopf+neu+fxs,'ton2','exec'))
