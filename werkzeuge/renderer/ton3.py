# Zehn eigene Stadtstuecke und zehn Umgebungsklaenge. Aufruf: python3 ton3.py [stadt ...]
import sys,re
s=open('/home/claude/render/ton.py').read().replace("/home/claude/spiel/audio/","/home/claude/nach-der-ebbe/audio/").replace("save(name,y,'4')","save(name,y,'2')")
exec(compile(s[:s.index("# --- Titel")],'kopf','exec'))
z=open('/home/claude/r2/ton2.py').read();z=z[z.index("neu='''")+7:];exec(compile(z[:z.index('# --- Titel')],'ton2k','exec'))
_save=save
def save(name,y,q='2'):
    ziel=.100 if name.startswith('musik') else .052;r=np.sqrt(np.mean([lp(hp(c,120),9000)**2 for c in np.asarray(y).T]));y=np.asarray(y)*ziel/r;_save(name,np.where(np.abs(y)>.7,np.sign(y)*(.7+.25*np.tanh((np.abs(y)-.7)/.25)),y),q)
def T_(d):return np.arange(int(d*SR))/SR
def fm(n,d,r=2.0,i=2.2,dec=.45):
    t=T_(d);f=mf(n);return np.sin(2*np.pi*f*t+i*np.exp(-t/(dec*.5))*np.sin(2*np.pi*f*r*t))*np.exp(-t/dec)*np.minimum(t/.003,1)*np.minimum((d-t)/.03,1).clip(0,1)*.4
def epi(n,d):return fm(n,d,1.0,1.1,d*.5)+fm(n,d,14.0,.25,.12)*.35
def glocke(n,d=4.,g=1):
    t=T_(d);return g*sum(a*np.sin(2*np.pi*mf(n)*r*t)*np.exp(-t/(d*q)) for r,a,q in((.5,.5,.5),(1,.8,.35),(1.19,.5,.28),(1.5,.35,.22),(2.0,.5,.18),(2.74,.25,.1),(3.76,.14,.07)))*.22
def marimba(n,d=.5):
    t=T_(d);f=mf(n);return (np.sin(2*np.pi*f*t)*np.exp(-t/.16)+.35*np.sin(2*np.pi*f*3.93*t)*np.exp(-t/.04))*np.minimum(t/.002,1)*.5
def blech(n,d,cut=2600):
    t=T_(d);o=saw(n,d,.004,4,cut)*(1+.25*np.minimum(t/.08,1));return o*np.minimum(t/.03,1)*np.minimum((d-t)/.05,1).clip(0,1)*.42
def conga(f,d=.3):
    t=T_(d);return (np.sin(2*np.pi*(f*t+f*.012*(1-np.exp(-t/.012))))*np.exp(-t/.09)+bp(rng.normal(0,1,len(t)),900,3000)*np.exp(-t/.01)*.3)*.6
def shaker(d=.05):
    t=T_(.12);return bp(rng.normal(0,1,len(t)),4500,12000)*np.exp(-((t-.02)/d)**2)*.35
def flaeche(T,noten,t,d,cut=800,g=.4):
    for n in noten:T.add(pad2(n,d,cut),t,g,(n%5-2)*.32)
def linie(T,l,b,o,f,g=.4,p=0,tr=0,laut=None):
    for t,n,d in l:T.add(f(n+tr,d*b),(o+t)*b,g*(laut(t) if laut else 1),p)
def staub(n,dichte=30):
    x=np.zeros(n)
    for j in rng.integers(0,n-60,int(n/SR*dichte)):x[j:j+30]+=rng.uniform(-.4,.4)*np.exp(-np.arange(30)/6)
    return bp(x,700,7000)
def gemurmel(n,leute=9,lo=260,hi=2400):
    o=np.zeros(n)
    for k in range(leute):
        e=np.zeros(n);i=int(rng.uniform(0,SR))
        while i<n-SR:
            for q in range(rng.integers(3,12)):
                L=int(rng.uniform(.07,.2)*SR);
                if i+L<n:e[i:i+L]+=np.hanning(L)*rng.uniform(.4,1)
                i+=int(L*rng.uniform(.8,1.2))
            i+=int(rng.uniform(.4,2.6)*SR)
        f0=rng.uniform(95,230);t=np.arange(n)/SR;ph=2*np.pi*f0*(t+.002*np.sin(2*np.pi*rng.uniform(.3,.9)*t));st=np.sign(np.sin(ph))*.5+rng.normal(0,.25,n)
        a=rng.uniform(lo,700);o+=bp(st,a,min(hi,a*3.2))*e
    return o/leute
def tropf(f=1100):
    t=T_(.25);return np.sin(2*np.pi*(f*t+f*.5*t*t))*np.exp(-t/.04)*.5
def jingle(l,g=.1):
    return np.concatenate([np.sign(np.sin(2*np.pi*mf(n)*T_(d)))*np.exp(-T_(d)/(d*.7))*g for n,d in l])
def stuecke():pass
# ================= Musik =================
def m_newyork():  # Auktion: nervoeses 3+3+2, Blechsaetze bieten sich hoch
    b=60/118;T=Tr(b*4*36);T.add(regen(T.n),0,.35)
    ak=[(31,55,58,62),(31,55,58,63),(27,55,58,63),(29,53,57,60),(31,55,58,62),(36,55,60,63),(38,54,57,60),(38,54,57,62)]
    for i in range(36):
        o=i*4;c=ak[i//2%8] if i<32 else ak[0];voll=i>=4
        for k in(0,1.5,3):T.add(bs(c[0]+(12 if k==3 and i%2 else 0),b*.8,700),(o+k)*b,.7)
        for k in np.arange(0,4,.5):T.add(hat(.014 if k%1 else .02),(o+k)*b,.30 if k%1 else .18,.35)
        if voll:
            for k in(0,1.5):T.add(kick(),(o+k)*b,.62)
            T.add(snare(),(o+3)*b,.26,-.1)
        if i%4<3 and i>=8:
            for k,l in((0,.4),(1.5,.4),(3,.7)):
                for n in c[1:]:T.add(blech(n+(12 if i>=24 else 0),b*l,1500+60*(i%16)),(o+k)*b,.24,(n%3-1)*.5)
        if i%4==3:
            for k in range(8):T.add(marimba(74+[0,1,3,5,6,8,10,12][k]-(0 if i%8==3 else 2),.2),(o+k*.5)*b,.30,.6-.15*k) # der Preis steigt
        if i<8 or 16<=i<20:flaeche(T,c[1:],o*b,b*4.4,900,.34)
    for o in(32,96):linie(T,[(0,67,1.5),(1.5,70,1.5),(3,69,1),(4,67,3),(8,63,1.5),(9.5,65,1.5),(11,67,1),(12,65,3),(16,69,1.5),(17.5,72,1.5),(19,74,1),(20,72,3),(24,69,1.5),(25.5,66,1.5),(27,72,1),(28,69,4)],b,o,lambda n,d:lead(n,d,1900),.5,-.15)
    T.out('musik_newyork',.22,1.5,.66)
def m_london():  # Glocke und Tiefe: langsamer Nachhall, Tropfen, Akkorde auf der Drei
    b=60/62;T=Tr(b*4*18);T.add(regen(T.n),0,.7,-.2)
    ak=[(29,56,60,63,67),(29,56,60,63,65),(25,56,60,61,65),(27,55,58,63,65)]
    for i in range(18):
        o=i*4;c=ak[i%4]
        T.add(glocke(41,7,1),o*b,.55,-.2)
        if i%4==3:T.add(glocke(44,5,1),(o+2)*b,.30,.35)
        T.add(bs(c[0],b*2.6,220),o*b,.95);T.add(bs(c[0]+(7 if i%2 else 12),b*1.0,260),(o+3)*b,.6)
        for e in range(5):
            for n in c[1:]:T.add(epi(n,.7),(o+2+e*.75)*b,.30*.55**e,(-1)**e*.55)
        flaeche(T,c[1:4],o*b,b*4.6,520,.38)
        if i>=2:
            T.add(kick(),o*b,.5);T.add(kick(),(o+2.5)*b,.32);T.add(snare(),(o+2)*b,.13)
            for k in(.5,1.5,2.75,3.5):T.add(hat(.05),(o+k)*b,.12,.5)
        for q in range(3):T.add(tropf(rng.uniform(800,1900)),(o+rng.uniform(0,4))*b,.10,rng.uniform(-.8,.8))
    for o in(16,48):linie(T,[(0,72,2.5),(2.5,70,.5),(3,70,1),(4,68,3),(8,65,2),(10,68,2),(12,67,3.5),(16,72,2.5),(18.5,75,.5),(19,74,1),(20,72,2),(22,70,2)],b,o,lambda n,d:reed(n,d),.55,.15)
    T.out('musik_london',.6,4.2,.68)
def m_paris():  # Walzer fuer eine Spieluhr und einen warmen Ofen
    b=60/100;T=Tr(b*3*48);T.add(staub(T.n,18),0,.5)
    ak=[(38,57,62,65),(38,57,62,65),(43,58,62,67),(43,58,62,67),(36,55,60,64),(36,55,60,64),(41,57,60,65),(41,57,60,64),(34,58,62,65),(34,58,62,65),(40,55,58,64),(40,55,58,62),(45,57,61,64),(45,55,61,64),(38,57,62,65),(38,57,62,65)]
    mel=[(0,74,2),(2,76,1),(3,77,2),(5,74,1),(6,70,3),(9,74,2),(11,72,1),(12,72,2),(14,76,1),(15,74,2),(17,72,1),(18,69,3),(21,72,2),(23,69,1),(24,70,2),(26,74,1),(27,72,2),(29,70,1),(30,67,3),(33,70,2),(35,67,1),(36,69,2),(38,73,1),(39,76,3),(42,74,5)]
    for i in range(48):
        o=i*3;c=ak[i%16]
        T.add(pluck(c[0],1.4,.2),o*b,.85,-.1)
        for k in(1,2):
            for n in c[1:]:T.add(pluck(n,.6,.35),(o+k)*b,.22,(n%3-1)*.4)
        if i>=8:flaeche(T,c[1:],o*b,b*3.5,760,.30)
        if i>=16:T.add(kick(),o*b,.30);T.add(hat(.03),(o+1)*b,.12,.3);T.add(hat(.03),(o+2)*b,.12,.3)
    for o,g in((48,.55),(96,.5)):linie(T,mel,b,o,lambda n,d:fm(n+12,max(.9,d),3.0,.7,.5)+marimba(n+12,max(.9,d))*.4,g,.2)
    linie(T,mel,b,96,lambda n,d:reed(n-12,d,.005),.42,-.3)
    T.out('musik_paris',.34,2.2,.66)
def m_istanbul():  # Sieben Achtel. Zwei Stimmen, eine links, eine rechts. Am Ende spielen sie zusammen
    b=60/216;T=Tr(b*7*56);T.add(wind(T.n,200,800,.05),0,.10,.3)
    A=[(0,69,2),(2,72,2),(4,71,1),(5,69,1),(6,67,1),(7,69,4),(11,64,3),(14,65,2),(16,69,2),(18,67,1),(19,65,1),(20,64,1),(21,62,7)]
    B=[(0,76,2),(2,74,2),(4,72,1),(5,71,1),(6,69,1),(7,71,4),(11,67,3),(14,69,2),(16,72,2),(18,71,1),(19,69,1),(20,67,1),(21,69,7)]
    gr=[33,33,31,31,29,29,28,33]
    for i in range(56):
        o=i*7;r_=gr[i%8]
        T.add(bs(r_,b*1.8,420),o*b,.8);T.add(bs(r_+7,b*1.6,420),(o+4)*b,.55)
        T.add(drum(82,.5),o*b,.62);T.add(conga(210),(o+2)*b,.40,.2);T.add(conga(260),(o+4)*b,.46,-.2)
        for k in(1,3,5,6):T.add(conga(330,.14),(o+k)*b,.18,.4)
        for k in range(7):T.add(shaker(.03),(o+k)*b,.14 if k in(0,2,4) else .08,-.5)
        if i%2==0:flaeche(T,(r_+24,r_+31,r_+36),o*b,b*15,700,.28)
    zupf=lambda n,d:pluck(n,max(.5,d*1.4),.75)
    for o in(4,12,36):
        linie(T,A,b,o*7,zupf,.62,-.75);linie(T,B,b,(o+4)*7,zupf,.62,.75)
    for o in(20,24,44,48):
        linie(T,A,b,o*7,zupf,.55,-.12);linie(T,B,b,o*7,zupf,.55,.12)
        linie(T,A,b,o*7,lambda n,d:reed(n+12,d),.22,0)
    T.out('musik_istanbul',.3,1.9,.66)
def m_kairo():  # Drei Fragen und sehr viel Zeit
    T=Tr(84);T.add(wind(T.n,150,700,.05),0,.55,-.3);T.add(wind(T.n,900,2600,.04),0,.10,.5)
    for i,(r_,q,z) in enumerate(((26,57,62),(26,58,62),(24,55,60),(26,57,64),(22,58,62),(21,57,61),(26,57,62))):
        for n in(r_,r_+12,q,z):T.add(pad2(n,17,300+40*i),i*12,.80,(n%3-1)*.5)
    for t in np.arange(0,84,6):T.add(drum(44,1.6),t,.70);T.add(drum(58,.9),t+3.75,.28,.3)
    fr=[(0,62,2.2),(2.4,65,1),(3.6,64,1),(4.8,69,4)]       # Frage: endet offen, oben
    for k,(o,tr) in enumerate(((8,0),(32,3),(56,-2))):
        for t,n,d in fr:T.add(reed(n+tr-12,d,.006,.003,1300)*1.5,o+t,.62,-.2);T.add(glocke(n+tr+12,3.5),o+t+.02,.22,.5)
        for t,n,d in((10.5,57,1.6),(12.4,58,1.2),(13.8,57,.9),(15,53 if k<2 else 50,5)):T.add(pluck(n+tr*(k<2),2.6,.3),o+t,.55,.4)
    for t in(4,28,52,76):T.add(metal(320,3.5,1.6),t,.14,.6)
    for t in np.arange(1,84,4.5):T.add(shaker(.09),t,.10,np.sin(t))
    T.out('musik_kairo',.75,5.,.66)
def m_dubai():  # Fahrstuhlmusik eines Hotels, das nie aufgegeben hat
    b=60/92;T=Tr(b*4*26);T.add(staub(T.n,40),0,.45)
    ak=[(36,55,59,64),(33,55,60,64),(38,53,57,60),(31,53,57,59),(40,55,59,62),(33,55,61,64),(38,53,60,64),(31,53,59,62)]
    for i in range(26):
        o=i*4;c=ak[i%8] if i<24 else ak[0]
        for k,q in((0,0),(1.5,7),(2,7),(3.5,0)):T.add(bass(c[0]+q,b*.9),(o+k)*b,.75)
        for k in(.0,1.0,2.5,3.5) if i%2 else (.5,1.5,2.5):
            for n in c[1:]:T.add(epi(n+rng.uniform(-.06,.06),.9),(o+k)*b,.20,(n%3-1)*.45)
        for k in np.arange(0,4,.5):T.add(shaker(.04),(o+k)*b,.17 if k%1 else .10,.4)
        for k in(0,1.5,3):T.add(conga(520,.08),(o+k)*b,.13,-.45)
        T.add(kick(),o*b,.26)
        if i>=8:flaeche(T,c[1:],o*b,b*4.3,650,.20)
    mel=[(0,71,1.5),(1.5,72,.5),(2,76,2),(5,74,1),(6,72,1),(7,71,1),(8,72,1.5),(9.5,69,2.5),(12,71,1),(13,69,1),(14,67,2),(16,71,1.5),(17.5,74,.5),(18,79,2),(21,77,1),(22,76,1),(23,73,1),(24,74,1.5),(25.5,76,.5),(26,72,2),(28,71,3)]
    linie(T,mel,b,32,lambda n,d:fm(n,d*1.5,1.0,.8,.7),.55,.1);linie(T,mel,b,64,lambda n,d:lead(n,d,1300),.42,-.15)
    for o in(30,62,96):T.add(np.concatenate([glocke(84,.35),glocke(79,1.8)]),o*b,.32,.5) # der Aufzug ist da
    T.out('musik_dubai',.24,1.5,.60)
def m_mumbai():  # Fuenftausend Fuesse und Deckel: 5+5+6 Sechzehntel
    b=60/126;s16=b/4;T=Tr(b*4*38);pos=[0,5,10];ton=[62,65,67,69,72,74,77,79]
    for i in range(38):
        o=i*4*b;r_=[38,38,41,36][i//2%4]
        for k in range(16):
            T.add(shaker(.022),o+k*s16,.20 if k in pos else .09,.5*(-1)**k)
            if i>=2 and k in(0,3,5,8,10,13):T.add(conga([130,210,170,210,150,240][(0,3,5,8,10,13).index(k)],.22),o+k*s16,.42,.25*(-1)**k)
        for k in pos:T.add(kick(),o+k*s16,.50);T.add(bs(r_+(12 if k==10 else 0),s16*3.4,560),o+k*s16,.72)
        for q in range(3):
            k=(q*5+i*3)%16;T.add(metal([1180,1420,1610][q],.25,.09),o+k*s16,.13,rng.uniform(-.8,.8)) # Deckel
        if i>=4:
            for k in range(16):
                if (k*5+i)%3!=0:T.add(marimba(ton[(k*5+i*2)%8]+(0 if i%8<6 else 2)),o+k*s16,.24,.65*np.sin(k*.8))
        if i%2==0:flaeche(T,(r_+24,r_+31,r_+36),o,b*8.4,900,.25)
    for o in(48,112):linie(T,[(0,74,1.25),(1.25,77,1.25),(2.5,79,1.5),(4,77,2),(6,74,2),(8,72,1.25),(9.25,74,1.25),(10.5,69,1.5),(12,72,3),(16,74,1.25),(17.25,77,1.25),(18.5,81,1.5),(20,79,2),(22,77,2),(24,74,1.25),(25.25,72,1.25),(26.5,74,1.5),(28,74,3)],b,o,lambda n,d:lead(n,d,2600),.46,.1)
    T.out('musik_mumbai',.18,1.2,.64)
def m_shanghai():  # Schichtwechsel: eine Maschine, die niemandem gehoert, und ein Chor darueber
    b=60/108;T=Tr(b*4*32)
    ak=[(28,52,55,59),(28,52,55,60),(24,52,55,60),(26,50,57,60),(28,52,55,59),(31,50,55,59),(33,52,57,60),(35,51,54,59)]
    for i in range(32):
        o=i*4;c=ak[i//2%8] if i<30 else ak[0]
        for k in range(4):T.add(kick(),(o+k)*b,.66 if i>=2 else .4)
        for k in(1,3):T.add(metal(210,.5,.14),(o+k)*b,.42,-.2);T.add(snare(),(o+k)*b,.16)
        for k in(.75,1.75,3.25):T.add(metal(640,.2,.05),(o+k)*b,.16,.5)
        d=T_(b*1.1);T.add(bp(rng.normal(0,1,len(d)),500,3200)*np.sin(np.pi*d/d[-1])**2*.16,(o+2.5)*b,.7,.6*(-1)**i) # Hydraulik
        for k in np.arange(0,4,.5):T.add(bs(c[0]+(12 if k==2.5 else 0),b*.42,420+30*(i%8)),(o+k)*b,.58)
        if i>=4:
            for n in c[1:]:
                x=pad2(n,b*4.6,1100);T.add(bp(x,380,1500)*1.7+x*.4,o*b,.34,(n%3-1)*.6)
        if i%8>=6:
            for k in range(8):T.add(arp(c[1+k%3]+24,.2,2000),(o+k*.5)*b,.24,.6*np.sin(k*2))
    l1=[(0,71,3),(3,67,1),(4,69,2),(6,71,2),(8,72,3),(11,71,1),(12,67,4),(16,72,3),(19,74,1),(20,76,2),(22,74,2),(24,72,2),(26,69,2),(28,69,4)]
    l2=[(0,71,3),(3,67,1),(4,69,2),(6,71,2),(8,74,3),(11,71,1),(12,67,4),(16,72,3),(19,74,1),(20,76,2),(22,72,2),(24,71,2),(26,69,2),(28,71,4)]
    linie(T,l1,b,64,lambda n,d:reed(n,d,.005,.004,1900),.62,.1);linie(T,l2,b,96,lambda n,d:reed(n,d,.005,.004,1900),.62,.1);linie(T,l2,b,32,lambda n,d:glocke(n+12,2.5),.35,-.3)
    T.out('musik_shanghai',.3,2.,.68)
def m_tokio():  # Automaten, die nachts allein sind. Zwei Lieder: das von Sieben und das von Zehn
    b=60/84;T=Tr(b*4*24);T.add(regen(T.n),0,.65,.2)
    ak=[(29,57,60,64,69),(28,55,59,62,67),(26,57,60,65,69),(24,55,59,64,67),(29,57,60,64,67),(28,56,59,62,64),(33,55,60,64,67),(33,55,60,64,69)]
    chip=lambda n,d:lp(np.sign(np.sin(2*np.pi*mf(n)*T_(d))+.35),3600)*np.exp(-T_(d)/(d*.6))*np.minimum(T_(d)/.002,1)*.22
    for i in range(24):
        o=i*4;c=ak[i%8]
        flaeche(T,c[1:],o*b,b*4.4,850,.42)
        T.add(bs(c[0],b*1.7,380),o*b,.70);T.add(bs(c[0]+12,b*.6,380),(o+2.5)*b,.45);T.add(bs(c[0]+7,b*.6,380),(o+3.5)*b,.40)
        if i>=4:
            T.add(kick(),o*b,.52);T.add(kick(),(o+2.25)*b,.36);T.add(snare(),(o+2)*b,.20)
            for k in np.arange(.5,4,1):T.add(hat(.03),(o+k)*b,.20,.4)
        for k in range(8):
            if (k+i)%4!=3:T.add(chip(c[1+(k*3+i)%4]+12,.24),(o+k*.5)*b,.32,.7*np.sin(k*1.1+i))
    sieben=[(0,76,.5),(.5,79,.5),(1,84,1),(2.5,83,.5),(3,79,1),(4,76,.5),(4.5,79,.5),(5,83,2),(8,74,.5),(8.5,77,.5),(9,81,1),(10.5,79,.5),(11,76,1),(12,74,.5),(12.5,76,.5),(13,72,2)]
    zehn=[(0,64,3),(3,67,1),(4,69,4),(8,67,3),(11,65,1),(12,64,4),(16,64,3),(19,67,1),(20,71,4),(24,72,2),(26,67,2),(28,69,4)]
    linie(T,sieben,b,16,chip,.55,.35);linie(T,zehn,b,32,lambda n,d:reed(n,d),.62,-.25)
    linie(T,zehn,b,64,lambda n,d:reed(n,d),.55,-.25);linie(T,sieben,b,64,chip,.40,.4);linie(T,sieben,b,80,chip,.40,.4)
    T.out('musik_tokio',.4,2.6,.66)
def m_rio():  # Der Boden zittert, der Rest ist gute Laune mit Moll darunter
    b=60/124;s16=b/4;T=Tr(b*4*38)
    ak=[(33,57,60,64,67),(33,57,60,64,67),(38,57,60,65,69),(31,55,59,62,65),(36,55,60,64,67),(29,57,60,64,65),(35,53,57,62,65),(28,56,59,62,65)]
    for i in range(38):
        o=i*4*b;c=ak[i//2%8] if i<36 else ak[0]
        for k in(0,6,8,14):T.add(kick(),o+k*s16,.74 if k in(0,8) else .5)
        for k,q in((0,0),(3,0),(6,12),(8,0),(11,7),(14,12)):T.add(bs(c[0]-(0 if c[0]<34 else 12)+q,s16*2.6,330),o+k*s16,.92)
        for k in range(16):T.add(shaker(.022),o+k*s16,.24 if k%4==2 else .11,.45)
        if i>=2:
            for k,f in((2,300),(3,300),(5,230),(7,340),(10,300),(12,230),(13,340),(15,340)):T.add(conga(f,.2),o+k*s16,.30,-.4 if f>250 else .3)
        if i>=4:
            for k in(2,5,10,13):
                for n in c[1:]:T.add(pluck(n,.28,.8),o+k*s16,.21,(n%3-1)*.6)
        if 8<=i and i%2==0:flaeche(T,c[1:4],o,b*8.4,1000,.22)
        if i%8==7:
            for k in range(8,16):T.add(snare(),o+k*s16,.05+.022*(k-8),.2)
    mel=[(0,76,.75),(.75,74,.75),(1.5,72,1),(3,69,1),(4,72,.75),(4.75,74,.75),(5.5,77,2),(8,77,.75),(8.75,76,.75),(9.5,74,1),(11,72,1),(12,71,.75),(12.75,74,.75),(13.5,71,2),(16,79,.75),(16.75,76,.75),(17.5,72,1),(19,76,1),(20,77,.75),(20.75,76,.75),(21.5,72,2),(24,74,.75),(24.75,72,.75),(25.5,71,1),(27,68,1),(28,71,1),(29,69,3)]
    for o in(48,112):linie(T,mel,b,o,lambda n,d:lead(n,d,2300),.46,.1);linie(T,mel,b,o,lambda n,d:marimba(n+12,.4),.26,-.3)
    T.out('musik_rio',.16,1.1,.70)
# ================= Umgebung (Schleifen von 32 Sekunden) =================
def K(name,f):
    T=Tr(32);f(T);y=np.stack([T.l,T.r],1);k=int(1.6*SR);ir=np.exp(-np.arange(k)/SR/.35)*lp(rng.normal(0,1,k),3500);ir/=np.sqrt((ir**2).sum())
    y=np.stack([c+.3*fftconvolve(np.r_[c,c],ir)[T.n:2*T.n] for c in y.T],1);save('klang_'+name,y,'1')
def Z(T,x,n,g,lo=0,hi=32,p=.8):
    for _ in range(n):T.add(x() if callable(x) else x,rng.uniform(lo,hi),g*rng.uniform(.6,1.2),rng.uniform(-p,p))
def k_newyork(T):
    T.add(regen(T.n),0,.5);T.add(wind(T.n,180,700),0,.35,-.3);T.add(gemurmel(T.n,10),0,.9,.25);Z(T,lambda:jingle([(88,.03),(0,.03),(88,.03)],.05),26,.8);Z(T,lambda:metal(160,1.2,.5),4,.2);Z(T,lambda:glocke(81,1.2),3,.35)
def k_london(T):
    T.add(regen(T.n),0,.9);Z(T,lambda:tropf(rng.uniform(700,2100)),46,.28)
    for t in range(32):T.add(metal(900 if t%2 else 760,.12,.02),t,.16,-.3)
    d=T_(4);T.add(np.sin(2*np.pi*31*T_(32))*.12,0,.8)
def k_paris(T):
    T.add(gemurmel(T.n,12,240,1700),0,.8,-.2);T.add(staub(T.n,55),0,1.6,.5);T.add(wind(T.n,120,420),0,.4,.4);Z(T,lambda:metal(1500,.3,.06),7,.12);Z(T,lambda:glocke(76,1.5),2,.25)
def k_istanbul(T):
    T.add(lp(regen(T.n),2500),0,.3);n=T.n;t=np.arange(n)/SR;w=bp(rng.normal(0,1,n),150,900)*(.5+.5*np.sin(2*np.pi*t*6/32))**2;T.add(w,0,.45,-.4);T.add(gemurmel(n,8),0,.7,.4)
    for t0,f,p in((3,110,-.7),(19,147,.7)):d=T_(2.6);T.add(lp(np.sign(np.sin(2*np.pi*f*d))+np.sign(np.sin(2*np.pi*f*1.26*d)),900)*np.minimum(d/.15,1)*np.minimum((2.6-d)/.3,1)*.18,t0,.8,p)
    Z(T,lambda:metal(2300,.4,.12),9,.10)
def k_kairo(T):
    T.add(wind(T.n,250,1400,.09),0,1.0,-.4);T.add(wind(T.n,1500,5000,.06),0,.35,.5);T.add(np.sin(2*np.pi*42*T_(32))*(1+.3*np.sin(2*np.pi*T_(32)*3/32)),0,.10);Z(T,lambda:shaker(.12),10,.3);Z(T,lambda:metal(420,2.5,.9),3,.08)
def k_dubai(T):
    x=bp(rng.normal(0,1,T.n),900,6000);T.add(x,0,.10,.3);Z(T,lambda:tropf(rng.uniform(500,1500)),70,.12);T.add(wind(T.n,100,300),0,.4);Z(T,lambda:np.concatenate([glocke(84,.35),glocke(79,1.6)]),3,.30);T.add(np.sin(2*np.pi*100*T_(32))*.03,0,1)
def k_mumbai(T):
    T.add(regen(T.n),0,.8);T.add(gemurmel(T.n,14,280,2600),0,1.1);Z(T,lambda:metal(rng.uniform(900,1900),.3,.1),40,.16)
    for k in range(128):T.add(lp(rng.normal(0,1,1600),500)*np.exp(-np.arange(1600)/260),k*.25+rng.uniform(-.03,.03),.35,.5*np.sin(k))
def k_shanghai(T):
    T.add(regen(T.n),0,.4);t=T_(32);T.add(lp(np.sign(np.sin(2*np.pi*50*t)),260)*.10,0,1)
    for k in range(16):d=T_(1.0);T.add(bp(rng.normal(0,1,len(d)),400,3500)*np.sin(np.pi*d)**2*.3,k*2+.6,.5,.6*(-1)**k);T.add(metal(180,.8,.2),k*2+1.5,.28,-.4*(-1)**k)
    Z(T,lambda:hp(rng.normal(0,1,3000),3000)*(rng.random(3000)>.6)*np.exp(-np.arange(3000)/900),10,.12);T.add(gemurmel(T.n,5),0,.4)
def k_tokio(T):
    T.add(regen(T.n),0,.8);T.add(np.sin(2*np.pi*100*T_(32))*.02+np.sin(2*np.pi*200*T_(32))*.012,0,1);T.add(gemurmel(T.n,6),0,.45,-.3)
    js=[[(88,.09),(84,.09),(91,.22)],[(76,.12),(79,.12),(83,.12),(88,.3)],[(91,.07),(91,.07),(96,.25)],[(84,.15),(86,.15),(79,.35)]]
    for k in range(9):T.add(jingle(js[k%4],.09),rng.uniform(k*3.5,k*3.5+2.5),.8,rng.uniform(-.8,.8))
def k_rio(T):
    n=T.n;t=np.arange(n)/SR;T.add(bp(rng.normal(0,1,n),200,1800)*(.35+.65*np.maximum(0,np.sin(2*np.pi*t*4/32))**2),0,.55,-.4);T.add(gemurmel(n,12),0,.7,.3)
    for k in range(64):T.add(lp(kick(),140),k*.5,.35,.2)
    z=np.sin(2*np.pi*4300*t)*(np.sin(2*np.pi*23*t)>.2)*np.maximum(0,np.sin(2*np.pi*t*7/32));T.add(z,0,.018,.6)
for o in (sys.argv[1:] or 'newyork london paris istanbul kairo dubai mumbai shanghai tokio rio'.split()):
    globals()['m_'+o]();K(o,globals()['k_'+o]);print(o,flush=True)
