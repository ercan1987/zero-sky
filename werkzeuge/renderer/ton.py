import numpy as np,subprocess,os
from scipy.signal import lfilter,butter,sosfilt,fftconvolve
SR=32000;rng=np.random.default_rng(9);OUT='/home/claude/spiel/audio/'
def mf(n):return 440*2**((n-69)/12)
def env(n,a,d,s=0,r=0.05):
    t=np.arange(n)/SR;e=np.minimum(t/a,1)*np.exp(-np.maximum(t-a,0)/d) if s==0 else np.minimum(t/a,1)*(s+(1-s)*np.exp(-np.maximum(t-a,0)/d));k=int(r*SR);e[-k:]*=np.linspace(1,0,k);return e
def lp(x,f,o=2):return sosfilt(butter(o,f,fs=SR,output='sos'),x)
def hp(x,f,o=2):return sosfilt(butter(o,f,'high',fs=SR,output='sos'),x)
def bp(x,a,b):return sosfilt(butter(2,[a,b],'band',fs=SR,output='sos'),x)
def pluck(n,dur,bright=.5):
    f=mf(n);N=int(SR/f-.5);x=np.zeros(int(dur*SR));b=rng.uniform(-1,1,N);x[:N]=lp(np.r_[b,b],1200+6000*bright)[N:]
    a=np.zeros(N+2);a[0]=1;g=.9965;a[N]=-g*.5;a[N+1]=-g*.5;y=lfilter([1],a,x);return y*env(len(y),.002,dur*.6)*.8
def reed(n,dur,vib=.004,det=.0035,cut=2200):
    t=np.arange(int(dur*SR))/SR;o=0
    for d in(-det,det,0.0):
        ph=2*np.pi*mf(n)*(1+d)*(t+vib/5.2/6.28*np.sin(2*np.pi*5.2*t));o=o+sum(np.sin(k*ph)/k**1.15*(1 if k%2 else .6) for k in range(1,9))
    e=np.minimum(t/.07,1)*np.minimum((dur-t)/.12,1).clip(0,1);return lp(o,cut)*e*.16*(1+.08*np.sin(2*np.pi*4.7*t))
def bass(n,dur):
    t=np.arange(int(dur*SR))/SR;p=2*np.pi*mf(n)*t;return (np.sin(p)+.35*np.sin(2*p)+.12*np.sin(3*p))*env(len(t),.01,dur*.5)*.5
def pad(n,dur,cut=700):
    t=np.arange(int(dur*SR))/SR;o=sum(np.sign(np.sin(2*np.pi*mf(n)*(1+d)*t+q))*.3+np.sin(2*np.pi*mf(n)*(1+d)*t) for d,q in((-.004,0),(.003,1),(.0,2)));e=np.minimum(t/(dur*.35),1)*np.minimum((dur-t)/(dur*.35),1);return lp(o,cut)*e*.1
def metal(f,dur,ds=.4):
    t=np.arange(int(dur*SR))/SR;o=sum(a*np.sin(2*np.pi*f*r*t+i)*np.exp(-t/(ds/(1+i*.5))) for i,(r,a) in enumerate(((1,1),(1.52,.7),(2.31,.55),(3.17,.4),(4.63,.3),(6.1,.2))));k=rng.normal(0,1,len(t))*np.exp(-t/.008);return (o*.4+k*.4)*.5
def drum(f,dur):
    t=np.arange(int(dur*SR))/SR;p=2*np.pi*(f*t+f*.9*.05*(1-np.exp(-t/.05)));return np.sin(p)*np.exp(-t/(dur*.3))+.25*lp(rng.normal(0,1,len(t)),900)*np.exp(-t/.03)
def whale(dur,f0,f1):
    t=np.arange(int(dur*SR))/SR;u=t/dur;f=f0+(f1-f0)*np.sin(u*np.pi*.8)**2+6*np.sin(2*np.pi*3*t)*u;p=2*np.pi*np.cumsum(f)/SR;return (np.sin(p)+.3*np.sin(2*p)+.12*np.sin(3*p))*np.sin(u*np.pi)**1.5*.3
def wind(n,lo=250,hi=900,sp=.07):
    x=rng.normal(0,1,n);t=np.arange(n)/SR;L=n/SR;m=.55+.45*np.sin(2*np.pi*np.round(sp*L)/L*t)*np.sin(2*np.pi*np.round(sp*2.7*L)/L*t+1);return bp(x,lo,hi)*m
class Tr:
    def __init__(s,L):s.n=int(L*SR);s.l=np.zeros(s.n);s.r=np.zeros(s.n)
    def add(s,x,t,g=1,p=0):
        i=int(t*SR)%s.n;idx=(i+np.arange(len(x)))%s.n;np.add.at(s.l,idx,x*g*np.sqrt((1-p)/2)*1.41);np.add.at(s.r,idx,x*g*np.sqrt((1+p)/2)*1.41)
    def out(s,name,wet=.25,dec=2.2,vol=.8):
        k=int(dec*SR);t=np.arange(k)/SR;res=[]
        for c in(s.l,s.r):
            ir=lp(rng.normal(0,1,k),3200)*np.exp(-t/(dec/5));ir/=np.sqrt((ir**2).sum());w=fftconvolve(np.r_[c,c],ir)[s.n:2*s.n];res.append(c+wet*w)
        y=np.stack(res,1);y=np.tanh(y/np.percentile(np.abs(y),99.7)*.85)*vol;save(name,y,'4')
def save(name,y,q='4'):
    y=np.asarray(y);y=(y.clip(-1,1)*32767).astype('<i2');subprocess.run(['ffmpeg','-y','-loglevel','error','-f','s16le','-ar',str(SR),'-ac',str(1 if y.ndim==1 else 2),'-i','-','-c:a','libvorbis','-q:a',q,OUT+name+'.ogg'],input=y.tobytes(),check=True)
# --- Titel: "Das Meer ging nachts" (d-dorisch, langsam)
b=60/58;T=Tr(b*4*16);T.add(wind(T.n),0,.16,-.3);T.add(wind(T.n,180,500,.05),0,.2,.4)
ch=[(38,53,57,60),(36,52,55,60),(43,55,59,62),(38,53,57,62)]*2+[(34,53,58,62),(41,53,57,60),(36,52,55,58),(45,52,57,61)]+[(38,53,57,60),(43,50,55,59),(34,50,53,57),(38,50,57,62)]
for i,c in enumerate(ch):
    for n in c[1:]:T.add(pad(n,b*5),i*4*b,.9,(n%5-2)*.25)
    T.add(bass(c[0],b*4),i*4*b,.55)
    for k,j in enumerate((1,2,3,2)):T.add(pluck(c[j]+12,2.6,.3),(i*4+k)*b,.30,.35-.2*k)
mel=[(0,74,3),(3,72,1),(4,69,3),(8,71,2),(10,67,2),(12,69,4),(16,74,2),(18,77,2),(20,76,3),(23,74,1),(24,71,2),(26,74,2),(28,69,4),(32,77,3),(35,76,1),(36,72,4),(40,70,2),(42,72,2),(44,73,4),(48,74,3),(51,72,1),(52,71,3),(55,67,1),(56,65,2),(58,69,2),(60,62,4)]
for t,n,d in mel:T.add(reed(n,d*b*1.02,cut=1700),t*b,.62,-.15)
for t in(14,46):T.add(whale(4.2,150,260),t*b,.5,.6)
T.out('musik_titel',.4,3.2,.75)
# --- Stadt: Walzer in g-Moll, Akkordeon + Zupfbass
b=60/104;T=Tr(b*3*32);T.add(wind(T.n,300,800,.06),0,.07,.2)
ch=[(43,58,62,67),(43,58,62,67),(48,60,63,67),(43,58,62,67),(39,58,63,67),(46,58,62,65),(50,57,60,66),(43,58,62,67)]
ch=ch+ch[:6]+[(50,57,60,66),(43,58,62,67)]+[(51,58,63,67),(46,58,62,65),(48,60,63,67),(43,58,62,67),(51,58,63,67),(46,58,62,65),(45,57,60,63),(50,57,62,66)]+ch
for i,c in enumerate(ch):
    T.add(bass(c[0],b*1.6),i*3*b,.75);T.add(pluck(c[0],1.4,.4),i*3*b,.35)
    for k in(1,2):
        for n in c[1:]:T.add(pluck(n,.7,.55),(i*3+k)*b+rng.uniform(0,.012),.2,.4)
    if i%4==3:T.add(metal(620,.5,.15),(i*3+2)*b,.1,-.6)
m1=[(0,74,2),(2,75,.5),(2.5,74,.5),(3,70,2),(5,67,1),(6,72,2),(8,74,.5),(8.5,72,.5),(9,70,3),(12,75,2),(14,74,1),(15,70,1),(16,74,1),(17,77,1),(18,78,1.5),(19.5,74,.5),(20,72,1),(21,70,3)]
m2=[(0,79,2),(2,77,1),(3,74,2),(5,70,1),(6,75,1.5),(7.5,74,.5),(8,72,1),(9,74,3),(12,79,2),(14,82,1),(15,81,.5),(15.5,79,.5),(16,77,2),(18,75,1),(19,72,1),(20,69,1),(21,74,3)]
for o,m,g in((0,m1,.55),(24,m1,.6),(48,m2,.62),(72,m1,.6)):
    for t,n,d in m:
        T.add(reed(n,d*b*.96),(t+o)*b,g,-.25)
        if o in(24,72):T.add(reed(n-(4 if (n%12) in(2,7,10) else 3),d*b*.96,cut=1500),(t+o)*b,g*.45,.25)
T.out('musik_stadt',.2,1.6,.7)
# --- Wildnis
T=Tr(84);T.add(wind(T.n,200,700,.06),0,.42,-.5);T.add(wind(T.n,500,1600,.09),0,.16,.5)
for i,(n1,n2) in enumerate(((38,57),(38,53),(36,55),(41,60),(38,57),(34,53),(36,52))):
    for n in(n1,n1+12,n2):T.add(pad(n,16,520),i*12,.95,(n%3-1)*.4)
for t,n in((3,69),(4.2,74),(7,72),(14,65),(15.5,69),(20,67),(27,76),(28.1,74),(31,69),(39,72),(40.4,77),(43,76),(51,69),(52.2,74),(54,81),(62,65),(63.3,70),(66,69),(74,67),(75.4,64),(78,69)):T.add(pluck(n,4.5,.35),t,.5,np.sin(t)*.6)
for t,a,c in((9,110,190),(24,95,150),(36,140,240),(48,105,170),(58,150,230),(70,90,160)):T.add(whale(5,a,c),t,.55,np.cos(t)*.7)
for t in(11.5,33,34.2,56,81):T.add(metal(rng.uniform(140,260),3,1.4),t,.12,np.sin(t*3)*.8)
T.out('musik_wildnis',.5,4,.7)
# --- Kampf: 7/8, Schlaege auf Schiffsrumpf
b=60/152/1;T=Tr(b*7*16);
for i in range(16):
    o=i*7*b
    for k,g in((0,1),(3,.75),(5,.85)):T.add(drum(58,.5),o+k*b,.95*g)
    for k in(2,4,6):T.add(metal(190+30*(k%4),.6,.16),o+k*b,.24,.4 if k==4 else -.4)
    for k in np.arange(0,7,.5):T.add(hp(rng.normal(0,1,1600),5000)*np.exp(-np.arange(1600)/260),o+k*b,.10 if k%1 else .16,.5*(-1)**int(k*2))
    r=(38,38,41,36,38,38,34,37)[i//2%8]
    for k,q in((0,0),(1,0),(2,12),(3,0),(4,7),(5,0),(6,10)):T.add(lp(bass(r+q,b*1.1)*2.4,900),o+k*b,.5)
    if i%2==0:
        for n in(r+24,r+27,r+31):T.add(reed(n,b*2.6,cut=1300),o,.34,(n%3-1)*.5)
        for n in(r+24,r+27,r+33):T.add(reed(n,b*1.6,cut=1300),o+5*b,.30,(n%3-1)*.5)
for o,m in((28,[(0,74,2),(2,73,1),(3,74,2),(5,77,2),(7,76,3),(10,72,4),(14,74,2),(16,70,1),(17,69,4),(21,68,3),(24,69,4)]),(84,[(0,81,2),(2,79,1),(3,77,2),(5,76,2),(7,77,3),(10,74,4),(14,72,2),(16,74,1),(17,70,4),(21,73,3),(24,69,4)])):
    for t,n,d in m:T.add(reed(n,d*b*.95,cut=2600),(t+o)*b,.6,-.1)
T.out('musik_kampf',.15,1.2,.72)
# --- Effekte
def fx(n,y,v=.8):y=np.asarray(y);save('fx_'+n,y/np.abs(y).max()*v,'3')
def N(d):return rng.normal(0,1,int(d*SR))
def E(d,x):return np.exp(-np.arange(int(d*SR))/SR/x)
for i in range(4):
    y=np.zeros(int(.16*SR))
    for k in range(26):
        j=int(rng.uniform(0,.09)*SR);m=int(.012*SR);y[j:j+m]+=bp(N(.012),1500+rng.uniform(0,900),5200)*np.exp(-np.arange(m)/70)*rng.uniform(.3,1)
    fx(f'schritt{i}',y+lp(N(.16),260)*E(.16,.03)*1.4,.35)
fx('hieb',bp(N(.2),500,2600)*np.sin(np.linspace(0,np.pi,int(.2*SR)))**2,.45)
fx('treffer',lp(N(.25),900)*E(.25,.04)*2+drum(95,.25),.8);fx('blech',metal(330,.8,.25),.6);fx('daneben',bp(N(.25),1800,5000)*E(.25,.05),.3)
fx('nagler',np.r_[hp(N(.05),1500)*E(.05,.012)*1.6,bp(N(.3),900,3500)*E(.3,.08)*.6],.6)
t=np.arange(int(.6*SR))/SR;fx('harpune',np.sin(2*np.pi*(70+160*np.exp(-t/.05))*t)*np.exp(-t/.16)+hp(N(.6),2000)*np.exp(-t/.05)*.5,.75)
fx('leucht',bp(N(1.1),500,3800)*E(1.1,.35)+np.r_[drum(80,.4),np.zeros(int(1.1*SR)-int(.4*SR))]*2,.7)
fx('boje',np.sin(2*np.pi*np.cumsum(900*np.exp(-t/.09)+110)/SR)*np.exp(-t/.14)+N(.6)*np.exp(-t/.03)*.4,.65)
y=np.zeros(int(.5*SR))
for k in range(9):
    j=int((.02+k*.045+rng.uniform(0,.015))*SR);z=metal(rng.uniform(1500,2600),.06,.01);y[j:j+len(z)]+=z
fx('krabbe',y,.5)
def ton(ns,d,st=.09,f=lambda n,d:metal(mf(n),d,.35)):
    y=np.zeros(int((d+st*len(ns))*SR))
    for i,n in enumerate(ns):z=f(n,d);j=int(i*st*SR);y[j:j+len(z)]+=z
    return y
fx('klick',ton([88],.07,f=lambda n,d:metal(mf(n),d,.02)),.3);fx('nehmen',ton([76,83],.25,.06,lambda n,d:pluck(n,d,.8)),.45);fx('kiste',np.r_[lp(N(.12),700)*E(.12,.04)*2,bp(N(.3),300,900)*np.sin(np.linspace(0,60,int(.3*SR)))*.6],.5)
fx('quest',ton([62,69,74,77],1.4,.13,lambda n,d:reed(n,d,cut=2200)*E(d,.7)[:int(d*SR)]),.55);fx('stufe',ton([67,71,74,79,83],1.6,.1),.55);fx('fehler',ton([50,49],.18,.09,lambda n,d:reed(n,d)),.4);fx('heilen',ton([69,72,76],.9,.1,lambda n,d:pluck(n+12,d,.3)),.5)
fx('tod',np.r_[drum(60,.5)*1.2,lp(N(.3),500)*E(.3,.1)],.7);fx('zug',metal(520,1.0,.45),.35);fx('glocke',metal(392,2.6,1.2),.6)
t=np.arange(int(6*SR))/SR;fx('flut',lp(N(6),700)*np.sin(np.pi*(t/6)**.6)**2*1.5+bp(N(6),900,4000)*np.sin(np.pi*t/6)**3*.4,.8);fx('funk',bp(N(.9),900,2800)*(np.sin(2*np.pi*7*t[:int(.9*SR)])>0)*.4+np.sin(2*np.pi*880*t[:int(.9*SR)])*(np.sin(2*np.pi*5*t[:int(.9*SR)])>0),.35)
