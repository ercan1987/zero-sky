"""Klangwerkstatt fuer Zero Sky: mischt alle Soundeffekte aus freien Aufnahmen und gerechneten Schichten.
Aufruf: python3 werkzeuge/ton/klang.py <Ordner mit Quellen> [Name ...]   Quellen: siehe audio/QUELLEN.md
Jeder Effekt bekommt mehrere Fassungen audio/fx_<name>_<i>.ogg und einen Eintrag in skripte/tonliste.gd."""
import numpy as np, subprocess, sys, os, glob, functools, zlib
from scipy.signal import butter,sosfilt,fftconvolve,resample_poly
from fractions import Fraction
SR=44100; Q=sys.argv[1]; HIER=os.path.dirname(os.path.abspath(__file__)); AUS=os.path.join(HIER,'../../audio/')
rg=np.random.default_rng(1)
# --- Bausteine ---------------------------------------------------------------
@functools.lru_cache(None)
def roh(n):
    f=glob.glob(f'{Q}/{n}.*'); assert f,n
    x=np.frombuffer(subprocess.run(['ffmpeg','-v','error','-i',f[0],'-ac','1','-ar',str(SR),'-f','f32le','-'],capture_output=True).stdout,np.float32).astype(np.float64)
    a=np.where(np.abs(x)>.02*np.abs(x).max())[0]; x=x[a[0]:a[-1]+1]; return x/np.abs(x).max()
def hoehe(x,f):
    """schneller und hoeher (f>1) oder langsamer und tiefer"""
    if abs(f-1)<.004: return x
    n=int(len(x)/f); return np.interp(np.arange(n)*f,np.arange(len(x)),x)
def q(n,f=1.,ab=0.,bis=None): x=roh(n); x=x[int(ab*SR):None if bis is None else int(bis*SR)].copy(); m=min(200,len(x)//4); x[-m:]*=np.linspace(1,0,m); return hoehe(x,f)
def fil(x,typ,f,o=2): return sosfilt(butter(o,np.array(f)/(SR/2) if np.ndim(f) else min(f/(SR/2),.98),typ,output='sos'),x)
tp=lambda x,f,o=2: fil(x,'lowpass',f,o); hp=lambda x,f,o=2: fil(x,'highpass',f,o); bp=lambda x,a,b,o=2: fil(x,'bandpass',(a,b),o)
def zeit(s): return np.arange(int(s*SR))/SR
def rausch(s): return rg.standard_normal(int(s*SR))
def huelle(x,an,ab,halt=0.): t=np.arange(len(x))/SR; return x*np.minimum(1,t/max(an,1e-4))*np.where(t<an+halt,1,np.exp(-(t-an-halt)/ab))
def satt(x,k): return np.tanh(x*k)/np.tanh(k)
def druck(f0,f1,s,ab): t=zeit(s); f=f1+(f0-f1)*np.exp(-t/.035); return np.sin(2*np.pi*np.cumsum(f)/SR)*np.exp(-t/ab)*np.minimum(1,t/.002)
def metall(f,s,ab,n=9,streu=.02,hell=.75):
    t=zeit(s); v=[1,2.76,5.40,8.93,1.52,3.47,4.12,6.8,11.3,13.1][:n]; return sum(hell**i*np.sin(2*np.pi*f*r*(1+rg.normal()*streu)*t+rg.random()*6)*np.exp(-t/(ab/(1+.55*i))) for i,r in enumerate(v))*np.minimum(1,t/.0006)
def strom(s,dichte=60,f=2400):
    """Lichtbogen: unregelmaessige Entladungen, dazu ein raues Brodeln im Takt des Netzes"""
    n=int(s*SR); x=np.zeros(n)
    for i in range(int(dichte*s*1.6)):
        a=rg.integers(0,n); l=int(SR*rg.uniform(.0008,.012)); b=rg.standard_normal(l)*np.exp(-np.arange(l)/l*5)*rg.uniform(.15,1)**2; b[:3]+=rg.choice([-3,3])*rg.random(); x[a:a+l]+=b[:max(0,n-a)]
    t=np.arange(n)/SR; takt=np.clip(np.sin(2*np.pi*100*t+2.5*tp(rg.standard_normal(n),12)*30),0,1)**3; br=bp(rg.standard_normal(n),300,f*1.6)*takt*(.3+np.abs(tp(rg.standard_normal(n),14)*14)); return hp(x,900)+.9*br
def misch(*L):
    """(Klang, Start s, dB)"""
    n=max(int(a*SR)+len(x) for x,a,_ in L); y=np.zeros(n)
    for x,a,db in L: i=int(a*SR); y[i:i+len(x)]+=x*10**(db/20)
    return y
def norm(x): return x/(np.abs(x).max()+1e-9)
@functools.lru_cache(None)
def raum(art):
    """Nachhall: einzelne Rueckwuerfe von Mauern, dahinter ein Schweif, dessen Hoehen schneller sterben"""
    r_=np.random.default_rng(5); s,ab,dunkel,echos={'gasse':(1.6,.30,3200,[(.023,.55),(.041,.45),(.067,.36),(.103,.26),(.151,.17)]),'weite':(3.,.62,1700,[(.13,.40),(.21,.34),(.37,.24),(.58,.14)]),'raum':(.6,.11,5200,[(.007,.6),(.013,.5),(.019,.4),(.031,.3)]),'halle':(3.2,.80,2600,[(.031,.45),(.053,.4),(.089,.3),(.14,.2)])}[art]
    n=int(s*SR); t=np.arange(n)/SR; x=np.zeros(n)
    for u,o,k in((90,350,1.15),(350,1200,1.),(1200,3500,.62),(3500,9000,.33)): x+=sosfilt(butter(2,(u/(SR/2),o/(SR/2)),'bandpass',output='sos'),r_.standard_normal(n))*np.exp(-t/(ab*k))*(1 if o<=dunkel*1.4 else .4)
    x*=np.minimum(1,t/(.012+ab*.05)); x/=np.sqrt((x*x).sum()); y=np.zeros(n)
    for a_,g in echos:
        for k in range(5): y[int((a_+r_.uniform(-.004,.004))*SR)]+=g*r_.uniform(.3,1)*r_.choice([-1,1])/2
    y=sosfilt(butter(1,dunkel/(SR/2),output='sos'),y); return sosfilt(butter(1,dunkel*.8/(SR/2),output='sos'),x)*.42+y/np.sqrt((y*y).sum())*.5
def hall(x,art,db=-9.): h=fftconvolve(x,raum(art))*10**(db/20); h[:len(x)]+=x; return h
def r(a,b): return rg.uniform(a,b)
def w(*L): return L[rg.integers(len(L))]
# --- Ausgabe -----------------------------------------------------------------
def laut(x):
    """lautestes Zehntel nach Gehoer (K-Bewertung grob)"""
    y=hp(x,60)+.55*hp(x,1700); n=int(.1*SR)
    if len(y)<n: y=np.pad(y,(0,n-len(y)))
    e=np.convolve(y*y,np.ones(n)/n,'valid'); return 10*np.log10(e.max()+1e-12)
LISTE={}
def fertig(x,ziel=-14.,ende=.004):
    x=hp(x,28); a=np.where(np.abs(x)>1e-3*np.abs(x).max())[0]; x=x[max(0,a[0]-20):]
    e=np.abs(x)>ende*np.abs(x).max(); x=x[:np.where(e)[0][-1]+1]; m=min(int(.03*SR),len(x)//5); x=x.copy(); x[-m:]*=np.linspace(1,0,m)**2
    x*=10**((ziel-laut(x))/20); g=np.abs(x); s=.80; return np.where(g>s,np.sign(x)*(s+(1-s)*.93*np.tanh((g-s)/(1-s))),x)
def raus(name,i,x,ziel,guete=4):
    x=fertig(x,ziel); f=f'{AUS}fx_{name}_{i}.ogg'
    subprocess.run(['ffmpeg','-v','error','-y','-f','f32le','-ar',str(SR),'-ac','1','-i','-','-c:a','libvorbis','-q:a',str(guete),f],input=x.astype(np.float32).tobytes(),check=True); return x
FX={}
def fx(name,n,ziel=-14.):
    def d(f): FX[name]=(f,n,ziel); return f
    return d
# --- Waffen ------------------------------------------------------------------
@fx('schuss_nagler',4,-13)
def _(i): # Druckluft, Bolzen, Hebel, Stahlnadel
    luft=huelle(bp(rausch(.5),900,7500),.001,.05)+.5*huelle(hp(rausch(.5),4000),.004,.11)
    return hall(satt(misch((luft,0,-3),(q('cc0/opengameart/reload-4',r(.8,.95)),0,-1),(q('lq/soldier/sattck1',r(1.35,1.55),0,.5),0,-2),(q('cc0/impact-sounds/impactMetal_medium_003',r(1.,1.2)),.006,-9),(q('cc0/opengameart/reload-3',r(1.,1.15)),r(.16,.2),-12)),1.6),'gasse',-9)
def _(i): # Druckluft, Bolzen, Hebel, Stahlnadel
    luft=huelle(bp(rausch(.5),900,7500),.001,.055)+.5*huelle(hp(rausch(.5),4000),.004,.12); klack=q(w('cc0/impact-sounds/impactMetal_medium_001','cc0/impact-sounds/impactMetal_medium_003','cc0/impact-sounds/impactPlate_medium_002'),r(1.1,1.3))
    return hall(satt(misch((luft,0,-2),(druck(260,70,.25,.05),0,0),(q('fd/dspistol',r(1.25,1.4)),0,-3),(klack,.004,-8),(q('lq/weapons/tink1',r(.8,1)),.05,-12),(q('cc0/opengameart/reload-3',r(1.,1.15)),r(.16,.2),-13)),1.6),'gasse',-10)
@fx('schuss_harpune',3,-11)
def _(i): # Spulen laden, Knall, Bolzen zieht weg
    t=zeit(.16); lad=bp(rausch(.16),500,4000)*(t/.16)**3+.25*np.sin(2*np.pi*np.cumsum(180+4200*(t/.16)**2.6)/SR)*(t/.16)**3
    knall=misch((q('lq/weapons/guncock',r(.72,.8)),0,0),(q('cc0/opengameart/gunshot-1',r(.8,.9),0,1.2),0,-3),(druck(180,34,.7,.15),0,-1),(huelle(hp(rausch(.2),2500),.0005,.02),0,-4))
    return hall(misch((lad,0,-10),(satt(knall,2.2),.155,0),(q('lq/weapons/bounce',r(.55,.65)),.18,-13),(strom(.4,70),.17,-15),(q('cc0/opengameart/reload-2',r(.85,.95)),.62,-15)),'weite',-8)
def _(i): # Spulen laden, Knall, Bolzen zieht weg
    t=zeit(.16); lad=np.sin(2*np.pi*np.cumsum(180+5200*(t/.16)**2.6)/SR)*(t/.16)**2; knall=misch((q('cc0/opengameart/gunshot-3',r(.72,.8)),0,-2),(druck(210,34,.7,.17),0,1),(huelle(hp(rausch(.2),2500),.0005,.02),0,-4),(q('cc0/sci-fi-sounds/laserLarge_000',r(.5,.6)),0,-12))
    return hall(misch((satt(lad,2),0,-15),(satt(knall,2.4),.155,0),(metall(r(300,340),1.,.22),.16,-17),(strom(.5,70),.17,-18),(q('cc0/opengameart/reload-2',r(.85,.95)),.62,-17)),'weite',-9)
@fx('schuss_pistole',4,-12)
def _(i): # Leuchtpatrone: dumpfer Schuss, Fauchen, Huelse
    return hall(misch((satt(misch((q('fd/dsshotgn',r(.95,1.1),0,.7),0,0),(q('lq/weapons/sgun1',r(1.,1.15),0,.6),0,-3),(druck(170,44,.35,.08),0,-3)),2.),0,0),(huelle(bp(rausch(.9),350,3800)*(1+.6*tp(rausch(.9),30)*6),.03,.15),.02,-12),(q('cc0/freesound/casing-1',r(.95,1.1),0,1.1),r(.38,.5),-19)),'weite',-10)
def _(i): # Leuchtpatrone: dumpfer Schuss, Fauchen, Huelse
    return hall(misch((satt(misch((q('fd/dspistol',r(.78,.88)),0,0),(q('cc0/opengameart/gunshot-4',r(.8,.9)),0,-4),(druck(190,42,.4,.10),0,0)),2.2),0,0),(huelle(bp(rausch(.9),350,3800)*(1+.6*tp(rausch(.9),30)*6),.03,.17),.02,-9),(q('fd/dsflame',r(1.1,1.3),0,.6),.03,-11),(q('cc0/freesound/casing-1',r(.95,1.1),0,1.1),r(.38,.5),-21)),'weite',-11)
@fx('schuss_drohne',3,-13)
def _(i): # Wachdrohne: zwei harte Stoesse aus altem Geraet
    s=satt(misch((q('cc0/opengameart/turret-1',r(.8,.95),0,.16),0,0),(q('lq/doors/latch2',1.5,0,.25),0,-6),(druck(260,60,.2,.04),0,-3),(strom(.2,90),0,-6)),2)
    return hall(misch((s,0,0),(s,r(.11,.13),-1.5),(q('lq/doors/hydro2',1.4,0,.4),.3,-15)),'gasse',-9)
def _(i): # Wachdrohne: zwei harte Stoesse aus altem Geraet
    s=satt(misch((q('fd/dsplasma',r(1.5,1.7),0,.45),0,-3),(q('cc0/impact-sounds/impactMetal_heavy_002',r(.7,.8)),0,-6),(druck(420,60,.25,.05),0,0),(strom(.2,90),0,-8)),2)
    return hall(misch((s,0,0),(s,r(.11,.13),-1.5),(q('lq/doors/hydro2',1.4,0,.4),.3,-17)),'gasse',-10)
@fx('schuss_blitz',3,-13)
def _(i): return hall(satt(misch((q('lq/soldier/sattck1',r(1.1,1.3),0,.4),0,-5),(strom(.6,190,3600)*np.exp(-zeit(.6)/.18),0,2),(huelle(hp(rausch(.3),2500),.0005,.03),0,-2),(q('cc0/opengameart/whip-1',r(.9,1.1)),0,-5),(q('cc0/opengameart/electric-1',r(.8,1.),r(0,2.5),None)[:int(.35*SR)],0,-9)),1.8),'gasse',-9)
def _(i): return hall(satt(misch((q('fd/dssgtatk',r(1.1,1.3),0,.35),0,-7),(strom(.55,150,3600)*np.exp(-zeit(.55)/.16),0,0),(druck(900,90,.3,.06),0,-3),(huelle(hp(rausch(.3),3000),.0005,.035),0,-3)),1.8),'gasse',-10)
@fx('leer',2,-22)
def _(i): return hall(misch((q('cc0/opengameart/lever-1',r(1.1,1.2)),0,0),(q('lq/weapons/tink1',.7),.02,-14)),'raum',-14)
@fx('nachladen',3,-18)
def _(i): return hall(misch((q('cc0/opengameart/reload-1',r(.9,1.)),0,0),(q('fd/dssgcock',r(.9,1.)),.28,-5),(q('cc0/impact-sounds/impactMetal_light_002',.8),.3,-14)),'raum',-13)
def luftzug(tief,s): x=rausch(s); t=np.arange(len(x))/len(x); a=bp(x,tief,tief*2.6)*np.sin(np.pi*t)**3; b=bp(x,tief*2.4,tief*6)*np.exp(-((t-.55)/.13)**2); return a+.55*b
@fx('schwung',4,-20)
def _(i): return misch((luftzug(r(380,520),r(.24,.30)),0,0),(q('cc0/rpg-audio/cloth3',r(.95,1.15)),0,-13))
@fx('schwung_schwer',3,-18)
def _(i): return misch((luftzug(r(190,250),r(.36,.44)),0,0),(q('cc0/rpg-audio/clothBelt2',r(.8,.9)),0,-12),(q('cc0/opengameart/chain-4',r(.8,.95)),.02,-19))
fleisch=lambda: w('cc0/opengameart/squish-2','cc0/opengameart/squish-3','cc0/opengameart/squish-5','cc0/opengameart/squish-1')
@fx('hieb_faust',4,-14)
def _(i): return hall(satt(misch((q(w('cc0/impact-sounds/impactPunch_heavy_000','cc0/impact-sounds/impactPunch_heavy_002','cc0/impact-sounds/impactPunch_heavy_004'),r(.82,.98)),0,0),(q('fd/dspunch',r(.85,1.05)),0,-3),(druck(150,48,.2,.05),0,-3),(q('cc0/impact-sounds/impactSoft_heavy_002',r(.9,1.1)),.004,-7)),1.8),'raum',-15)
@fx('hieb_klinge',4,-14)
def _(i): return hall(misch((q(w('cc0/rpg-audio/drawKnife2','cc0/rpg-audio/knifeSlice'),r(1.1,1.35),0,.25),0,-7),(q('cc0/opengameart/chop_food-1',r(.7,.85)),.02,-1),(q(w('cc0/opengameart/eat-4','cc0/opengameart/eat-5'),r(.8,1.),0,.22),.03,-4),(q(fleisch(),r(.85,1.05)),.04,-1),(q('cc0/impact-sounds/impactPunch_medium_003',r(.9,1.)),.03,-5)),'raum',-14)
def _(i): return hall(misch((q(w('cc0/rpg-audio/knifeSlice','cc0/rpg-audio/knifeSlice2'),r(.85,1.)),0,-2),(q(w('lq/knight/sword1','lq/hknight/slash1'),r(1.,1.2)),0,-7),(q(fleisch(),r(.85,1.05)),.045,-1),(q('cc0/impact-sounds/impactPunch_medium_003',r(.9,1.)),.04,-5),(metall(r(1900,2300),.3,.05,5),.01,-20)),'raum',-15)
@fx('hieb_axt',4,-12)
def _(i): return hall(satt(misch((q('lq/player/axhit2',r(.6,.75)),0,-4),(q('lq/player/land',r(.8,.95)),0,0),(q('cc0/opengameart/eat-3',r(.6,.75),0,.3),.01,-5),(q(fleisch(),r(.6,.75)),.02,-1),(q('cc0/rpg-audio/chop',r(.7,.85)),0,-2),(huelle(bp(rausch(.5),1400,6500)*(1+tp(rausch(.5),60)*5),.01,.10),.03,-17)),1.7),'gasse',-13)
def _(i): return hall(satt(misch((q('lq/player/axhit1',r(.7,.85)),0,-6),(q('cc0/impact-sounds/impactPlate_heavy_003',r(.65,.8)),0,-6),(druck(130,38,.35,.09),0,0),(q(fleisch(),r(.6,.75)),.02,0),(q('cc0/opengameart/chop_food-2',r(.6,.7)),.01,-4),(huelle(bp(rausch(.6),1400,6500)*(1+tp(rausch(.6),60)*5),.01,.13),.03,-15)),1.7),'gasse',-14)
@fx('hieb_schock',4,-13)
def _(i): return hall(satt(misch((strom(.5,220,3200)*np.exp(-zeit(.5)/.15),0,2),(q('cc0/impact-sounds/impactPunch_heavy_001',r(.85,1.)),0,-3),(q('cc0/opengameart/whip-1',r(.8,1.)),0,-6),(q('lq/player/land',r(.9,1.1)),0,-5),(strom(.35,40),.18,-9)),1.7),'raum',-13)
def _(i): return hall(satt(misch((strom(.42,170,3200)*np.exp(-zeit(.42)/.14),0,0),(q('cc0/impact-sounds/impactPunch_heavy_001',r(.85,1.)),0,-2),(druck(700,60,.25,.05),0,-3),(strom(.35,30),.18,-12)),1.7),'raum',-13)
@fx('biss',4,-14)
def _(i): return hall(misch((q('lq/fish/bite',r(1.,1.2),0,.4),0,-3),(q('cc0/opengameart/twig_snap-1',r(.6,.8)),.03,-9),(q(fleisch(),r(.75,.95)),.05,0),(q('cc0/impact-sounds/impactSoft_heavy_003',r(.8,1.)),.02,-5)),'raum',-15)
@fx('schere',4,-14)
def _(i): return hall(misch((q('cc0/impact-sounds/impactWood_heavy_002',r(1.3,1.6)),0,-1),(q('cc0/impact-sounds/impactPlate_light_001',r(1.1,1.4)),.0,-6),(q('cc0/opengameart/twig_snap-2',r(.7,.9)),.02,-5),(q('fd/dsclaw',r(.8,1.)),.02,-7)),'raum',-14)
@fx('daneben',4,-16)
def _(i): return hall(misch((q(w('lq/weapons/ric1','lq/weapons/ric2','lq/weapons/ric3'),r(.9,1.25)),.03,0),(q(w('cc0/impact-sounds/impactMining_000','cc0/impact-sounds/impactMining_003'),r(1.,1.3)),0,-6),(huelle(hp(rausch(.06),2500),.001,.012),0,-9)),'weite',-10)
# --- Treffer -------------------------------------------------------------------
@fx('treffer_fleisch',6,-14)
def _(i): return hall(satt(misch((q(fleisch(),r(.7,1.)),0,0),(q(['lq/player/drown2','cc0/rpg-audio/bookPlace3','cc0/rpg-audio/chop'][i%3],r(.85,1.05),0,.2),0,-1),(q('cc0/impact-sounds/impactSoft_heavy_004',r(.75,.95)),0,-3),(q(w('cc0/opengameart/eat-2','cc0/opengameart/eat-3'),r(.6,.8),0,.18),.01,-9),(q('lq/misc/h2ohit1',r(1.1,1.4),0,.25),.02,-9)),1.6),'raum',-17)
def _(i): return hall(satt(misch((q(fleisch(),r(.7,1.05)),0,0),(q(w('cc0/impact-sounds/impactSoft_heavy_000','cc0/impact-sounds/impactSoft_heavy_004','cc0/impact-sounds/impactPunch_medium_001'),r(.75,.95)),0,-2),(druck(170,55,.15,.035),0,-5),(huelle(bp(rausch(.12),800,3800),.001,.018),0,-9)),1.6),'raum',-17)
@fx('treffer_blech',5,-14)
def _(i): return hall(satt(misch((q(['cc0/impact-sounds/impactMetal_medium_003','cc0/impact-sounds/impactMetal_light_000','cc0/impact-sounds/impactPlate_light_004','cc0/impact-sounds/impactMetal_light_003','cc0/impact-sounds/impactPlate_light_003'][i],r(.55,.75)),0,0),(q('fd/dsmetal',r(1.1,1.4)),0,-2),(q('lq/player/axhit2',r(.8,1.)),0,-6),(huelle(hp(rausch(.05),3500),.0005,.008),0,-6),(strom(.3,50),.03,-10)),1.4),'gasse',-12)
def _(i): return hall(misch((q(w('cc0/impact-sounds/impactPlate_heavy_000','cc0/impact-sounds/impactMetal_heavy_001','cc0/impact-sounds/impactMetal_heavy_004','cc0/impact-sounds/impactTin_medium_002'),r(.75,1.)),0,0),(metall(r(210,420),.9,.13),0,-9),(huelle(hp(rausch(.05),3500),.0005,.008),0,-6),(strom(.3,40),.03,-14)),'gasse',-12)
@fx('treffer_kaefer',4,-14)
def _(i): return hall(misch((q(f'cc0/opengameart/eat-{i+2}',r(.5,.65),0,.4),0,0),(q('cc0/opengameart/twig_snap-2',r(.55,.7)),0,-1),(q('cc0/impact-sounds/impactWood_light_002',r(.7,.9)),0,-5),(q(fleisch(),r(.9,1.2)),.03,-4)),'raum',-16)
def _(i): return hall(misch((q(w('cc0/opengameart/twig_snap-1','cc0/opengameart/twig_snap-2','cc0/opengameart/plastic-2'),r(.55,.8)),0,0),(q('cc0/impact-sounds/impactWood_light_002',r(.7,.9)),0,-4),(q(fleisch(),r(.9,1.2)),.03,-3),(q('cc0/opengameart/eat-2',r(.7,.9),0,.35),.02,-7)),'raum',-16)
@fx('platsch',4,-16)
def _(i): return misch((q(w('lq/misc/h2ohit1','lq/fish/bite'),r(.9,1.1),0,.6),0,0),(q('cc0/opengameart/squish-4',r(.6,.8)),.02,-2),(q('cc0/opengameart/splash-3',r(.8,1.),0,.4),.03,-6),(q('cc0/opengameart/bubbles-1',r(.7,.9),0,.6),.2,-10))
def _(i): return misch((q(w('fd/dsslop','lq/shambler/smack'),r(.9,1.15),0,.55),0,0),(q('cc0/opengameart/squish-4',r(.6,.8)),.02,-3),(q('cc0/freesound/drip-1',r(1.,1.3),0,.8),.3,-17))
@fx('sturz',4,-15)
def _(i): return hall(misch((tp(q('fd/dsskepch',r(1.,1.2),0,.35),900),0,0),(tp(q('lq/player/land',r(.75,.9)),1500),0,-2),(q('cc0/impact-sounds/impactSoft_heavy_001',r(.75,.9)),0,-2),(q(w('cc0/rpg-audio/dropLeather','cc0/rpg-audio/cloth4'),r(.8,.95)),.0,-4),(q('cc0/rpg-audio/bookPlace2',r(.6,.75)),r(.12,.17),-6),(q('cc0/opengameart/ice-1',r(.7,.9),0,.25),.03,-13)),'gasse',-15)
@fx('sturz_blech',3,-13)
def _(i): return hall(misch((q('cc0/opengameart/car_crash-2',r(1.,1.2),0,1.),0,-1),(q('fd/dsmetal',r(.8,.95)),0,0),(druck(110,36,.4,.08),0,-3),(q('cc0/opengameart/ground_slam-5',r(.7,.85)),.03,-5),(q('cc0/impact-sounds/impactTin_medium_004',r(.6,.75)),r(.2,.26),-9),(q('cc0/freesound/casing-2',r(.6,.8),0,1.2),r(.3,.4),-13),(strom(.9,40),.15,-11)),'gasse',-11)
def _(i): return hall(misch((q('cc0/opengameart/car_crash-2',r(1.2,1.4),0,.8),0,-3),(druck(110,36,.4,.10),0,0),(q('cc0/impact-sounds/impactMetal_heavy_000',r(.6,.7)),0,-3),(q('cc0/impact-sounds/impactTin_medium_004',r(.7,.9)),r(.2,.26),-6),(q('cc0/impact-sounds/impactPlate_light_003',r(.7,.9)),r(.38,.46),-11),(strom(.9,28),.15,-15)),'gasse',-11)
@fx('waffe_faellt',3,-18)
def _(i): return hall(misch((q('cc0/impact-sounds/impactMetal_medium_003',r(.7,.8)),0,0),(q('cc0/opengameart/clang-4',r(.75,.9)),.01,-6),(q('cc0/impact-sounds/impactMetal_light_000',r(.75,.9)),r(.13,.17),-5),(q('cc0/impact-sounds/impactMetal_light_003',r(.8,.95)),r(.23,.28),-9),(q('cc0/freesound/casing-2',r(.7,.9),0,.7),.2,-12)),'gasse',-14)
def _(i): return hall(misch(*[(q(w('cc0/impact-sounds/impactMetal_medium_002','cc0/impact-sounds/impactPlate_medium_000','cc0/opengameart/clang-4'),r(.8,1.05)),a,db) for a,db in((0,0),(r(.13,.17),-6),(r(.23,.28),-11),(r(.31,.34),-16))]),'gasse',-13)
@fx('knall',2,-8)
def _(i): return hall(satt(misch((q('lq/weapons/sgun1',r(.5,.58)),0,0),(q('cc0/freesound/firework-4',r(.6,.7),0,1.6),0,-1),(q('fd/dsrxplod',r(.85,.95),0,2.8),0,-3),(druck(120,26,1.2,.32),0,2),(huelle(hp(rausch(.2),1800),.0005,.03),0,-3),(q('cc0/opengameart/car_crash-1',r(.8,.95)),.25,-10),(q('cc0/impact-sounds/impactTin_medium_001',.6),.7,-14),(q('cc0/impact-sounds/impactPlate_light_000',.7),1.05,-18)),2.3),'weite',-8)
@fx('feuer',3,-17)
def _(i): return misch((q('cc0/opengameart/campfire-3',r(.8,.95),0,1.2),0,0),(huelle(bp(rausch(.9),160,1500)*(1+tp(rausch(.9),14)*9),.05,.28),0,-2),(q('fd/dsflamst',r(.8,.95)),0,-5))
# --- Stimmen: Menschen ----------------------------------------------------------
def kehle(x,db=-13): return hall(satt(hp(x,90),1.25),'gasse',db)
WEH_M=['cc0/opengameart/zombie-5','lq/soldier/pain2','fd/dspopain','fd/dsplpain','lq/knight/khurt','cc0/opengameart/zombie-3','cc0/opengameart/zombie-4']
@fx('weh_m',7,-15)
def _(i): return kehle(q(WEH_M[i],r(.93,1.03),0,.8))
@fx('weh_w',5,-15)
def _(i): return kehle(hp(q(['lq/soldier/pain2','fd/dspopain','lq/knight/khurt','cc0/freesound/gasp-1','lq/soldier/pain1'][i],[1.34,1.42,1.38,1.0,1.36][i]*r(.98,1.03),0,1.),170))
TOD_M=['fd/dsmandth','fd/dspodth1','fd/dspodth2','fd/dspodth3','lq/knight/kdeath','fd/dspldeth','lq/player/udeath']
@fx('tod_m',7,-14)
def _(i): return hall(misch((satt(hp(q(TOD_M[i],r(.92,1.)),80),1.3),0,0),(q('cc0/opengameart/breath-1',r(.6,.75)),r(.75,.95),-15)),'gasse',-11)
@fx('tod_w',4,-14)
def _(i): return hall(misch((satt(hp(q(['cc0/opengameart/scream-1','fd/dspdiehi','fd/dspldeth','fd/dspodth3'][i],[1.,1.1,1.30,1.4][i]*r(.98,1.02)),170),1.2),0,0),(q('cc0/opengameart/breath-1',r(.85,1.)),r(.8,1.),-16)),'gasse',-11)
@fx('ruf_m',4,-17)
def _(i): return kehle(q(['fd/dsposit1','fd/dsposit2','fd/dsposit3','lq/soldier/sight1'][i],r(.93,1.02)))
@fx('ruf_w',3,-17)
def _(i): return kehle(hp(q(['fd/dsposit2','fd/dsposit3','lq/soldier/sight1'][i],r(1.34,1.42)),170))
# --- Stimmen: Tiere, Kaefer, Maschinen ---------------------------------------------
def tier(name,an,weh,tod,art='gasse'):
    for k,L,z in(('an',an,-14),('weh',weh,-15),('tod',tod,-13)):
        def f(i,L=L): x=L[i]; return hall(satt(misch(*[(q(n,h*r(.96,1.04),0,b),a,db) for n,h,a,db,b in x]),1.35),art,-12)
        FX[f'{name}_{k}']=(f,len(L),z)
tier('hund',[[('lq/dog/dattack1',.9,0,0,1.2)],[('lq/dog/dsight',.8,0,0,None),('cc0/opengameart/roar-4',.9,0,-8,None)],[('cc0/opengameart/dog-3',.66,0,0,None),('cc0/opengameart/dog-1',.62,.24,-1,None),('lq/dog/dattack1',.95,.1,-7,1.)]],
 [[('fd/dspepain',1.2,0,0,.6)],[('cc0/opengameart/dog-2',.85,0,0,None),('cc0/freesound/wolf_howl-1',1.7,.12,-6,.5)]],[[('fd/dspepain',.95,0,0,None),('cc0/opengameart/dog-3',.6,0,-4,None)],[('cc0/opengameart/dog-1',.6,0,-2,None),('fd/dsdmpain',.8,.1,0,None)]])
tier('katze',[[('fd/dsmansit',1.25,0,0,None)],[('fd/dsmanatk',1.3,0,0,None)],[('lq/ogre/ogidle',1.35,0,0,None)]],
 [[('cc0/opengameart/cat-3',.55,0,0,.9),('lq/demon/dpain1',.9,0,-6,None)],[('fd/dsdmpain',1.1,0,0,.6)]],[[('lq/shambler/sdeath',1.15,0,0,None)],[('fd/dssgtdth',.9,0,0,None),('cc0/opengameart/roar-5',.85,.3,-6,None)]])
tier('affe',[[('cc0/freesound/monkey-1',1.,0,0,1.2)],[('cc0/freesound/monkey-1',.92,0,0,1.4)]],[[('cc0/freesound/monkey-1',1.15,0,0,.7)],[('fd/dspdiehi',1.3,0,0,.5)]],[[('fd/dspdiehi',1.2,0,0,None),('cc0/freesound/monkey-1',.8,.1,-6,1.)],[('cc0/freesound/monkey-1',.75,0,0,1.6)]])
tier('krabbe',[[('cc0/opengameart/wrench-2',.9,0,-3,.8),('fd/dsbspwlk',.9,0,0,None),('cc0/opengameart/hiss-1',.75,.05,-6,None),('cc0/impact-sounds/impactWood_light_001',1.2,.12,-6,None)],[('fd/dsbspact',.8,0,0,None),('cc0/opengameart/wrench-1',.9,0,-9,.6)]],
 [[('fd/dskeenpn',.6,0,0,None),('cc0/impact-sounds/impactPlate_light_002',.8,0,-4,None)],[('fd/dsbspsit',1.3,0,0,.4),('cc0/impact-sounds/impactTin_medium_000',.8,0,-6,None)]],[[('fd/dskeendt',.7,0,0,None),('cc0/opengameart/hiss-3',.6,.1,-6,None),('cc0/opengameart/eat-3',.5,.25,-5,.5)],[('fd/dskeendt',.55,.05,0,None),('fd/dsbspsit',.6,0,-3,None),('cc0/freesound/casing-2',.7,.5,-10,1.)]])
tier('kaefer',[[('cc0/opengameart/chain-1',.75,0,0,1.),('fd/dsbspsit',.85,.05,-4,None)],[('cc0/opengameart/crickets-2',.6,0,0,1.),('fd/dsbspwlk',1.2,.1,-2,None)]],[[('fd/dsbspact',1.25,0,0,None)],[('lq/demon/idle1',1.15,0,0,None),('cc0/opengameart/chain-1',1.3,0,-6,.4)]],
 [[('lq/demon/ddeath',.6,0,0,None),('cc0/opengameart/eat-2',.5,.3,-3,.5)],[('fd/dsbspsit',.55,0,0,None),('cc0/opengameart/twig_snap-2',.5,.2,-2,None),('cc0/opengameart/hiss-4',.5,.4,-8,None)]])
tier('molch',[[('lq/blob/sight1',.8,0,0,1.2),('cc0/opengameart/bubbles-2',.7,0,-5,None)],[('cc0/opengameart/zombie-1',.72,0,0,1.6),('cc0/opengameart/bubbles-2',.6,.1,-6,None)]],[[('lq/fish/death',1.1,0,0,.6)],[('lq/fish/idle',1.05,0,0,.7)]],[[('lq/fish/death_alt',.6,0,0,None),('lq/blob/death1',.9,.2,-5,1.4)],[('lq/fish/death',.6,0,0,None),('cc0/opengameart/squish-2',.5,.4,-4,None)]])
tier('kaiman',[[('cc0/opengameart/roar-2',.75,0,0,1.6),('cc0/opengameart/hiss-3',.55,0,-5,None)],[('lq/boss1/sight1',.85,.1,0,2.6),('cc0/opengameart/hiss-1',.6,.0,-6,None)]],[[('lq/ogre/ogpain1',.7,0,0,.7)],[('cc0/opengameart/roar-5',.65,0,0,None)]],[[('cc0/opengameart/roar-3',.7,0,0,None)],[('fd/dsskedth',.8,0,0,None),('cc0/opengameart/hiss-3',.5,.6,-8,None)]])
tier('falke',[[('cc0/opengameart/seagull-2',.72,0,0,1.),('cc0/opengameart/wing_flap-1',.9,0,-4,.8),('fd/dssklatk',1.3,0,-12,.5)],[('cc0/opengameart/crow-1',.75,0,0,None),('cc0/opengameart/wing_flap-2',.9,.1,-3,None)]],[[('cc0/opengameart/seagull-4',.85,0,0,.5),('cc0/impact-sounds/impactTin_medium_001',1.1,0,-5,None)],[('cc0/opengameart/crow-1',1.05,0,0,None),('cc0/impact-sounds/impactPlate_light_004',1.,0,-6,None)]],
 [[('cc0/opengameart/seagull-5',.6,0,0,None),('cc0/opengameart/wing_flap-1',.7,.1,-4,1.),('cc0/sci-fi-sounds/computerNoise_002',.4,.5,-14,.8)],[('cc0/opengameart/seagull-2',.55,0,0,None),('cc0/opengameart/wing_flap-2',.7,.3,-3,None)]])
@fx('maschine_an',3,-15)
def _(i): return hall(misch((q('lq/doors/hydro1',r(.9,1.1),0,.9),0,-2),(q(['cc0/sci-fi-sounds/computerNoise_000','cc0/sci-fi-sounds/computerNoise_003','cc0/sci-fi-sounds/computerNoise_001'][i],r(.5,.7),0,.5),.1,-9),(q('lq/enforcer/enfstop',r(1.2,1.5),0,.5),0,-6)),'gasse',-12)
@fx('maschine_weh',3,-15)
def _(i): return hall(misch((strom(.45,200),0,1),(q('fd/dsmetal',r(1.,1.2)),0,-1),(q('cc0/impact-sounds/impactPlate_light_004',r(.5,.65)),0,-5),(q('cc0/sci-fi-sounds/computerNoise_002',r(.35,.5),0,.18),.05,-8)),'gasse',-12)
@fx('maschine_tod',3,-12)
def _(i): # Laufwerk faellt aus: Ton sackt ab, Funken, letzter Schlag
    t=zeit(1.5); f=r(190,240)*np.exp(-t/.55)+22; s=satt(np.sin(2*np.pi*np.cumsum(f)/SR)+.5*np.sign(np.sin(2*np.pi*np.cumsum(f*1.503)/SR)),1.2)*np.exp(-t/.7)
    return hall(misch((bp(s,60,2400),0,-3),(strom(1.3,70)*np.exp(-zeit(1.3)/.6),0,-3),(q('cc0/sci-fi-sounds/explosionCrunch_002',r(.7,.85)),.05,-3),(q('lq/doors/hydro2',r(.5,.6)),.5,-7),(q('cc0/sci-fi-sounds/computerNoise_000',r(.25,.3),0,.25),.4,-12)),'gasse',-11)
# --- Schritte --------------------------------------------------------------------
@fx('schritt_schutt',7,-16)
def _(i): # Ferse, dann Ballen; Broesel darunter
    k=lambda f: tp(q(w('cc0/opengameart/ice-1','cc0/opengameart/ice-2','cc0/opengameart/page_turn-2','cc0/impact-sounds/footstep_grass_003','cc0/impact-sounds/footstep_snow_002'),f,0,.16),6500); return misch((q(f'cc0/impact-sounds/footstep_concrete_00{i%5}',r(.68,.8)),0,0),(q('lq/player/land',r(1.1,1.3),0,.1),0,-9),(k(r(.8,1.)),.01,-8),(q(f'cc0/impact-sounds/footstep_concrete_00{(i+2)%5}',r(.85,.98)),r(.075,.095),-7),(k(r(1.,1.2)),r(.08,.10),-10),(q(f'cc0/rpg-audio/footstep0{i}',r(.8,.9),0,.2),0,-8))
def _(i): return misch((q(f'cc0/impact-sounds/footstep_concrete_00{i%5}',r(.78,.92)),0,0),(tp(q(w('cc0/impact-sounds/footstep_grass_000','cc0/impact-sounds/footstep_grass_003','cc0/impact-sounds/footstep_snow_002'),r(.7,.9)),5200),.008,-3),(druck(120,55,.09,.022),0,-7),(q('cc0/opengameart/leaves-2',r(1.1,1.5),0,.12),.03,-15))
@fx('schritt_innen',6,-16)
def _(i): return hall(misch((q(f'cc0/rpg-audio/footstep0{i+3}',r(.78,.9)),0,0),(q(f'cc0/impact-sounds/footstep_wood_00{i%5}',r(.72,.85)),0,-3),(q(f'cc0/impact-sounds/footstep_concrete_00{(i+2)%5}',r(.85,.95)),r(.07,.09),-7),(q('cc0/rpg-audio/creak2',r(.9,1.3),0,.25),.03,-24 if i%3 else -15)),'raum',-11)
def _(i): return hall(misch((q(f'cc0/impact-sounds/footstep_wood_00{i%5}',r(.75,.88)),0,0),(q(f'cc0/impact-sounds/footstep_concrete_00{(i+2)%5}',r(.85,.95)),0,-5),(q('cc0/rpg-audio/creak2',r(.9,1.3),0,.25),.03,-20 if i%3 else -13)),'raum',-10)
@fx('schritt_wasser',6,-17)
def _(i): return misch((q(w('cc0/opengameart/splash-1','cc0/opengameart/splash-3','cc0/opengameart/splash-4','lq/misc/h2ohit1'),r(1.,1.3),0,.45),0,0),(tp(q(f'cc0/impact-sounds/footstep_snow_00{i%5}',r(.6,.75)),1800),0,-5),(q('cc0/opengameart/bubbles-1',r(.9,1.3),0,.35),.10,-9),(q('lq/misc/water1',r(1.,1.3),0,.3),.06,-10))
def _(i): return misch((q(w('cc0/opengameart/splash-2','cc0/opengameart/splash-4','cc0/opengameart/splash-5'),r(1.05,1.4),0,.4),0,0),(tp(q(f'cc0/impact-sounds/footstep_snow_00{i%5}',r(.6,.75)),1800),0,-3),(q('cc0/opengameart/bubbles-1',r(1.,1.5),0,.2),.06,-14))
@fx('schritt_blech',4,-14)
def _(i): return hall(satt(misch((q('fd/dsmetal',r(.75,.95)),0,0),(q('fd/dshoof',r(1.2,1.5),0,.35),0,-3),(q('cc0/impact-sounds/impactPlate_light_00%d'%i,r(.5,.6)),.02,-9),(q('lq/doors/hydro2',r(1.5,1.9),0,.3),.05,-9),(q('cc0/opengameart/ice-2',.8,0,.15),.03,-13)),1.3),'gasse',-14)
def _(i): return hall(misch((q(f'cc0/impact-sounds/impactMetal_heavy_00{i}',r(.5,.62)),0,0),(q('lq/doors/hydro2',r(1.6,2.),0,.25),0,-10),(druck(90,40,.15,.04),0,-2)),'gasse',-13)
@fx('krabbeln',6,-17)
def _(i): return misch(*[(q(w('cc0/impact-sounds/impactWood_light_000','cc0/impact-sounds/impactWood_light_003','cc0/impact-sounds/impactGeneric_light_002','cc0/impact-sounds/impactPlate_light_004'),r(1.5,2.3)),a+r(0,.02),r(-8,0)) for a in(0,.045,.09,.15,.19)])
@fx('pfoten',5,-18)
def _(i): return misch((tp(q(w('cc0/impact-sounds/footstep_carpet_001','cc0/impact-sounds/footstep_carpet_003','cc0/impact-sounds/footstep_carpet_004'),r(.9,1.1)),3000),0,0),(q('cc0/impact-sounds/impactGeneric_light_001',r(1.9,2.4)),.01,-13),(q('cc0/impact-sounds/footstep_grass_001',r(1.2,1.5)),r(.09,.12),-7))
# --- Dinge -----------------------------------------------------------------------
@fx('nehmen',4,-18)
def _(i): return misch((q(['cc0/rpg-audio/handleSmallLeather','cc0/rpg-audio/cloth1','cc0/rpg-audio/handleSmallLeather2','cc0/rpg-audio/beltHandle1'][i],r(.85,.95)),0,0),(q(w('cc0/rpg-audio/metalClick','cc0/impact-sounds/impactMetal_light_001'),r(.75,.9)),r(.1,.15),-7))
@fx('munition',2,-18)
def _(i): return misch((q('cc0/casino-audio/chips-handle-3',r(.7,.8)),0,-3),(q('cc0/freesound/casing-2',r(1.,1.1),0,.8),.05,-3),(q('cc0/rpg-audio/handleSmallLeather',.9),0,-3))
@fx('geld',3,-18)
def _(i): return misch((q(w('cc0/rpg-audio/handleCoins','cc0/rpg-audio/handleCoins2'),r(.7,.8)),0,0),(q('cc0/ui-audio/switch21',.7),.02,-10),(strom(.12,60),.1,-20))
@fx('kiste',3,-15)
def _(i): return hall(misch((q('cc0/rpg-audio/metalLatch',r(.8,.9)),0,-2),(q(['cc0/rpg-audio/creak1','cc0/rpg-audio/creak3','cc0/freesound/gate-2'][i],r(.75,.9),0,.9),.12,-3),(q('cc0/impact-sounds/impactPlate_medium_004',r(.6,.7)),.55,-5),(q('cc0/rpg-audio/cloth2',.9),.62,-9)),'raum',-11)
@fx('schloss_zu',2,-16)
def _(i): return hall(misch((q('cc0/rpg-audio/metalLatch',r(.9,1.)),0,-3),(q('cc0/opengameart/chain-4',r(.7,.8)),.05,-4),(q('lq/doors/latch2',r(.95,1.1),0,.35),.16,0),(q('lq/buttons/switch04',r(.8,.9)),.34,-4)),'raum',-12)
@fx('schloss_auf',2,-16)
def _(i): return hall(misch((q('cc0/opengameart/unlock-3',r(.8,.95)),0,0),(q('cc0/opengameart/lever-2',r(.6,.75)),.3,-1),(q('cc0/impact-sounds/impactMetal_medium_000',.6),.42,-4)),'raum',-12)
@fx('tuer',4,-17)
def _(i): return hall(misch((q(['cc0/rpg-audio/doorOpen_1','cc0/rpg-audio/doorOpen_2','cc0/freesound/gate-3','cc0/rpg-audio/creak3'][i],r(.7,.85),0,.9),0,0),(q(w('cc0/rpg-audio/doorClose_2','cc0/rpg-audio/doorClose_4'),r(.65,.75)),.62,-5)),'raum',-9)
@fx('heilen',3,-17)
def _(i): return misch((q('cc0/rpg-audio/cloth2',r(.9,1.)),0,-3),(huelle(bp(rausch(.35),2500,9000),.03,.09),.18,-9),(q('cc0/opengameart/plastic-1',r(.9,1.1),0,.3),.05,-7),(q('cc0/opengameart/breath-3',r(.95,1.05),0,1.3),.42,-3),(q('cc0/opengameart/heartbeat-1',r(.8,.9)),.35,-8))
@fx('funk',3,-16)
def _(i): # Hacken: Relais, Datenrauschen, tiefer Netzton
    t=zeit(.7); d=np.sign(np.sin(2*np.pi*np.cumsum(np.repeat(rg.choice([340,520,680,910,1220],40),len(t)//40+1)[:len(t)])/SR)); return hall(misch((bp(d,300,2600)*np.exp(-t/.4),.05,-9),(strom(.6,60),0,-5),(q('cc0/interface-sounds/glitch_002',.5),0,-4),(q('fd/dsradio',.7,0,.5),.1,-9),(druck(70,48,.6,.3),0,-5)),'raum',-13)
@fx('strom',3,-14)
def _(i): return hall(satt(misch((strom(.7,220,3000)*np.exp(-zeit(.7)/.24),0,2),(q('cc0/opengameart/whip-1',r(.7,.9)),0,-5),(druck(240,55,.25,.04),0,-8),(q('cc0/opengameart/electric-1',r(.7,.9),r(0,2),None)[:int(.5*SR)],0,-5)),1.6),'gasse',-12)
# --- Bedienung: Relais, Schalter, Roehre -----------------------------------------------
@fx('klick',4,-22)
def _(i): return misch((q(w('cc0/ui-audio/switch3','cc0/ui-audio/switch13','cc0/ui-audio/switch22'),r(.62,.75)),0,0),(q('cc0/impact-sounds/impactMetal_light_003',r(1.2,1.5),0,.05),0,-9))
@fx('fehler',2,-20)
def _(i): t=zeit(.26); return misch((bp(np.sign(np.sin(2*np.pi*(92+6*i)*t))*np.exp(-t/.10),80,1300),0,-2),(q('cc0/ui-audio/switch3',.45),0,-3),(strom(.15,60),.02,-14))
@fx('fenster_auf',2,-21)
def _(i): t=zeit(.35); return misch((q('cc0/opengameart/lever-2',r(.7,.8)),0,0),(bp(rausch(.35),1200,6000)*np.minimum(1,t/.05)*np.exp(-t/.09),.02,-18),(np.sin(2*np.pi*120*t)*np.exp(-t/.12)*np.minimum(1,t/.02),.02,-14))
@fx('fenster_zu',2,-22)
def _(i): return misch((q('cc0/opengameart/lever-1',r(.65,.75)),0,0),(q('cc0/ui-audio/switch13',.55),.03,-6))
@fx('zug',2,-21)
def _(i): return hall(misch((q('cc0/ui-audio/switch22',.5),0,0),(q('cc0/ui-audio/switch3',.6),.09,-3),(druck(160,82,.3,.08),.09,-6)),'raum',-12)
def ton_(f,s,ab,ff=0): t=zeit(s); return (np.sin(2*np.pi*f*t+1.4*np.sin(2*np.pi*f*2.01*t)*np.exp(-t/.10))+.3*np.sin(2*np.pi*f*.5*t))*np.exp(-t/ab)*np.minimum(1,t/.004)
@fx('quest',1,-19)
def _(i): return hall(misch((q('cc0/opengameart/typewriter-3',.8,0,.3),0,-8),(ton_(146.8,1.4,.42),.05,0),(ton_(220,1.4,.45),.19,-2),(ton_(174.6,1.8,.6),.36,0),(strom(.25,40),0,-20)),'halle',-9)
@fx('stufe',1,-17)
def _(i): return hall(misch((q('lq/doors/hydro1',.7),0,-9),(ton_(110,2.4,.9),0,0),(ton_(164.8,2.2,.8),.16,-2),(ton_(220,2.2,.8),.32,-2),(ton_(277.2,2.4,.9),.5,-3),(q('cc0/impact-sounds/impactMetal_heavy_002',.45),0,-7)),'halle',-7)
@fx('kampf_an',2,-14)
def _(i): return hall(misch((q('cc0/impact-sounds/impactMetal_heavy_000',.35),0,0),(druck(95,32,1.,.3),0,0),(q('fd/dssgcock',.75),.18,-8),(huelle(tp(rausch(1.),500),.25,.2),0,-9)),'halle',-7)
@fx('kampf_aus',1,-18)
def _(i): return hall(misch((druck(70,38,1.2,.4),0,0),(q('cc0/opengameart/breath-3',.85,0,1.4),.2,-6),(q('cc0/impact-sounds/impactMetal_medium_001',.45),0,-7)),'halle',-8)
@fx('niederlage',1,-14)
def _(i): return hall(misch((q('cc0/opengameart/heartbeat-2',.6),0,0),(druck(60,24,3.,1.1),.3,0),(q('cc0/sci-fi-sounds/lowFrequency_explosion_000',.5),.3,-4),(q('lq/ambience/windfly',.7),.4,-8)),'halle',-6)
@fx('glocke',2,-15)
def _(i): f=[.5,.42][i]; return hall(misch((q('cc0/opengameart/bell-1',f),0,0),(q('cc0/impact-sounds/impactBell_heavy_002',f),0,-4),(q('cc0/impact-sounds/impactMetal_medium_003',.4),0,-12)),'weite',-7)
def _(i): t=zeit(4.5); f=[98,82][i]; return hall(misch((sum(a*np.sin(2*np.pi*f*m*t+p)*np.exp(-t/d) for m,a,d,p in((.5,.5,2.6,0),(1,1,2.1,1),(1.19,.7,1.5,2),(1.5,.4,1.2,0),(2,.7,1.0,1),(2.52,.4,.6,0),(3.01,.35,.5,2),(4.1,.25,.3,1),(5.4,.2,.2,0)))*np.minimum(1,t/.002),0,0),(q('cc0/impact-sounds/impactBell_heavy_002',.5),0,-8),(q('cc0/impact-sounds/impactMetal_heavy_001',.5),0,-9)),'weite',-9)
@fx('flut',1,-11)
def _(i): t=zeit(5.); return hall(misch((tp(rausch(5.),420)*np.minimum(1,t/1.2)*np.exp(-np.maximum(0,t-1.8)/1.2),0,0),(q('cc0/opengameart/ocean_wave-2',.6),.2,-2),(druck(52,24,4.,1.5),.8,0),(q('cc0/opengameart/thunder-1',.7),.6,-5),(q('fd/dsdorcls',.5),.5,-7),(q('cc0/opengameart/splash-1',.5),.9,-8),(q('lq/ambience/windfly',.6),0,-7)),'halle',-8)
@fx('boje',2,-18)
def _(i): t=zeit(1.6); return hall(misch((metall(r(520,560),1.6,.45,6),0,-2),(q('cc0/impact-sounds/impactTin_medium_002',.8),0,-5),(q('cc0/opengameart/water_flow-2',.9,0,1.2),0,-12)),'weite',-7)
# --- Umgebung: einzelne Laute aus der Ferne ------------------------------------------------
def fern(x,f=1400,db=-3): return hall(tp(x,f),'weite',db)
@fx('fern_donner',4,-17)
def _(i): return misch((tp(q('cc0/opengameart/thunder-1' if i%2 else 'lq/ambience/thunder1',r(.5,.75)),[700,420,900,300][i]),0,0),(tp(huelle(rausch(4.5)*(1+tp(rausch(4.5),3)*14),.5,1.3),150),0,-4))
@fx('fern_metall',5,-19)
def _(i): return fern(q(['cc0/freesound/gate-1','fd/dsdorcls','cc0/opengameart/clang-2','lq/doors/stndr2','lq/plats/train2'][i],r(.55,.7)),1900,-4)
def _(i): return fern(q(['cc0/freesound/gate-1','cc0/freesound/gate-4','cc0/opengameart/clang-2','cc0/opengameart/steam_whistle-2','lq/doors/winch2'][i],r(.38,.55)),1700)
@fx('fern_schuss',3,-19)
def _(i): s=q(w('lq/weapons/sgun1','lq/soldier/sattck1','cc0/opengameart/gunshot-1'),r(.75,.9),0,1.); return fern(misch(*[(s,a,r(-4,0)) for a in ([0],[0,r(.3,.5)],[0,.22,.44,r(.9,1.2)])[i]]),1100,-2)
def _(i): s=q(w('cc0/opengameart/gunshot-1','cc0/opengameart/gunshot-2'),r(.7,.85),0,1.4); return fern(misch(*[(s,a,r(-4,0)) for a in ([0],[0,r(.3,.5)],[0,.22,.44,r(.9,1.2)])[i]]),700,0)
@fx('fern_hund',4,-20)
def _(i): return fern(misch(*[(q(f'cc0/opengameart/dog-{1+(i+k)%5}',r(.8,.9)),a,r(-5,0)) for k,a in enumerate([0,.34,.9,1.25][:2+i])]) if i<2 else q('cc0/freesound/wolf_howl-%d'%(i-1),.92),2200,-6)
def _(i): return fern(misch(*[(q(f'cc0/opengameart/dog-{1+(i+k)%5}',r(.75,.85)),a,r(-5,0)) for k,a in enumerate([0,.34,.9,1.25][:2+i])]) if i<2 else q('cc0/freesound/wolf_howl-1',.85),1300,0)
@fx('fern_moewe',4,-21)
def _(i): return fern(q(['cc0/opengameart/seagull-5','cc0/opengameart/seagull-2','cc0/opengameart/seagull-3','cc0/opengameart/crow-1'][i],r(.85,.95)),3200,-5)
def _(i): return fern(q(['cc0/opengameart/seagull-1','cc0/opengameart/seagull-2','cc0/opengameart/seagull-3','cc0/opengameart/crow-1'][i],r(.75,.9)),2600)
@fx('fern_ruf',3,-21)
def _(i): return fern(q(['fd/dspdiehi','fd/dsposit2','cc0/opengameart/laugh-1'][i],r(.9,1.)),1700,-4)
def _(i): return fern(q(['cc0/opengameart/scream-1','fd/dsposit2','cc0/opengameart/laugh-1'][i],r(.85,.95)),1100,1)
@fx('fern_sirene',1,-22)
def _(i): x=q('cc0/opengameart/siren-1',.72,0,8.); t=np.linspace(0,1,len(x)); return fern(x*np.sin(np.pi*t)**.6,900,-1)
def _(i): t=zeit(7.); f=330+190*np.sin(np.pi*np.minimum(1,t/6.5))**1.5; return fern(bp(satt(np.sin(2*np.pi*np.cumsum(f)/SR),3),250,1800)*np.sin(np.pi*t/7)**.7,1000,2)
@fx('truemmer',4,-19)
def _(i): return hall(tp(misch((tp(q(w('cc0/opengameart/ground_slam-5','cc0/opengameart/ground_slam-4'),r(.5,.6)),1800),0,-7),(q('cc0/opengameart/ice-1',r(.5,.65)),.05,-3),*[(q(w('cc0/opengameart/ice-2','cc0/impact-sounds/impactGeneric_light_000','cc0/impact-sounds/impactMining_002','cc0/opengameart/dig-1'),r(.7,1.2),0,.3),r(.1,1.),r(-14,-5)) for k in range(7)]),2600),'gasse',-9)
def _(i): return hall(misch((q(w('cc0/impact-sounds/impactMining_001','cc0/impact-sounds/impactMining_004'),r(.6,.8)),0,-3),*[(q(w('cc0/impact-sounds/impactGeneric_light_000','cc0/impact-sounds/impactMining_002','cc0/impact-sounds/impactGeneric_light_004'),r(.7,1.3)),r(.05,.9),r(-14,-4)) for k in range(7)]),'gasse',-7)
@fx('tropfen',4,-21)
def _(i): return hall(misch((q(['cc0/freesound/drip-1','cc0/opengameart/pour-2','cc0/freesound/drip-3','lq/misc/water1'][i],r(.85,1.),0,[1.6,.35,1.6,.5][i]),0,0),(q('lq/misc/water1',r(1.2,1.6)),r(.7,1.2),-6)),'halle',-7)
def _(i): return hall(q(f'cc0/freesound/drip-{i+1}',r(.8,1.),0,1.6),'halle',-3)
@fx('knarren',4,-20)
def _(i): return hall(q(['cc0/freesound/gate-1','cc0/freesound/gate-2','cc0/rpg-audio/doorClose_4','lq/demon/dhit2'][i],r(.55,.7),0,1.4),'halle',-8)
def _(i): return hall(q(['cc0/rpg-audio/creak1','cc0/rpg-audio/creak2','cc0/rpg-audio/creak3','lq/doors/stndr1'][i],r(.5,.65),0,1.3),'halle',-5)
@fx('wind_stoss',3,-20)
def _(i): return tp(q(['lq/ambience/windfly','cc0/opengameart/wind-3','cc0/opengameart/wind-1'][i],r(.6,.75),0,3.2)*1.,2400)
# --- Teppiche ------------------------------------------------------------------------
def schleife(x,s,nah=2.): n=int(s*SR); m=int(nah*SR); x=np.resize(x,n+m) if len(x)<n+m else x[:n+m]; y=x[:n].copy(); r_=np.linspace(0,1,m); y[:m]=y[:m]*np.sqrt(r_)+x[n:n+m]*np.sqrt(1-r_); return y
def glatt(x,s):
    """kurze Aufnahme ohne hoerbare Naht verlaengern: Stuecke zufaellig ueberlagern"""
    n=int(s*SR); y=np.zeros(n+SR*4); l=min(len(x),int(4*SR)); f=np.sin(np.pi*np.arange(l)/l); a=0
    while a<n: o=rg.integers(0,len(x)-l+1); y[a:a+l]+=x[o:o+l]*f; a+=l//2
    return y[:n]
def teppich(name,x,ziel=-26.):
    L=[]
    for c in x: c=hp(c,35); L.append(c)
    m=(L[0]+L[1])/2; g=10**((ziel-10*np.log10((m*m).mean()+1e-12))/20); y=np.stack([np.tanh(c*g*1.1)/1.1 for c in L],1).astype(np.float32); subprocess.run(['ffmpeg','-v','error','-y','-f','f32le','-ar',str(SR),'-ac','2','-i','-','-c:a','libvorbis','-q:a','2.2',f'{AUS}{name}.ogg'],input=y.tobytes(),check=True)
def teppiche():
    S=34
    def seite(fak,lok): # zwei Seiten, gleicher Ort, anderer Zufall
        return [schleife(fak(),S) for _ in(0,1)] if lok is None else [schleife(a+lok_,S) for a,lok_ in((fak(),lok),(fak(),lok))]
    T=S+2.01; t=zeit(T); zug=lambda: .55+.45*np.interp(t,np.linspace(0,T,14),rg.random(14))
    wind=lambda: glatt(roh('lq/ambience/wind2'),T)*zug()+.5*tp(glatt(roh('cc0/opengameart/wind-4'),T),1800)*zug()+.05*bp(rausch(T),380,620)*zug()**3
    teppich('klang_wind',seite(wind,None),-27)
    brumm=bp(glatt(roh('cc0/freesound/generator-2'),T),50,900)
    teppich('klang_alex',seite(lambda: .8*wind()+.35*tp(glatt(roh('cc0/opengameart/water_flow-1'),T),2600),.10*norm(brumm)),-27)
    teppich('klang_innen',seite(lambda: tp(glatt(roh('lq/ambience/wind2'),T),320)*zug()*1.2+.03*rausch(T)*.2,.35*norm(tp(glatt(roh('lq/ambience/fl_hum1'),T),700))),-33)
# --- Der Abholer ---------------------------------------------------------------
@fx('sonar',1,-16)
def _(i): # ein sauberer Ton unter Wasser, der langsam zurueckkommt
    t=zeit(3.2); a=np.sin(2*np.pi*(1180*t-26*t*t))*np.exp(-t/.34)*np.minimum(1,t/.006); b=np.sin(2*np.pi*590*t)*np.exp(-t/.55)*.35; e=np.sin(2*np.pi*(1168*t))*np.exp(-np.maximum(0,t-.62)/.5)*(t>.62)*.18
    return hall(misch((a+b,0,0),(e,0,0),(tp(rausch(3.2),260)*np.exp(-t/1.1),0,-22)),'weite',-5)
@fx('schlauch',2,-13)
def _(i): # Gummi reisst, Luft entweicht, etwas peitscht
    t=zeit(1.5); zisch=huelle(hp(rausch(1.5),2600),.004,.42)*(1+.35*np.sin(2*np.pi*(17+4*i)*t)); return hall(misch((zisch,0,-3),(huelle(bp(rausch(.3),300,1600),.001,.05),0,0),(druck(180,60,.4,.09),0,-3),(q('cc0/impact-sounds/impactMetal_medium_003',r(.7,.8)),.01,-10)),'halle',-12)
if __name__=='__main__':
    nur=sys.argv[2:]
    for n,(f,k,z) in FX.items():
        LISTE[n]=k
        if nur and n not in nur: continue
        rg=np.random.default_rng(zlib.crc32(n.encode()))
        for i in range(k): raus(n,i,f(i),z)
    if not nur or 'teppich' in nur: rg=np.random.default_rng(3); teppiche()
    open(os.path.join(HIER,'../../skripte/tonliste.gd'),'w').write('class_name Tonliste extends RefCounted\n## Wie viele Fassungen es von jedem Effekt gibt. Geschrieben von werkzeuge/ton/klang.py\nconst N := {'+', '.join(f'"{a}": {b}' for a,b in LISTE.items())+'}\n')
    print(len(LISTE),'Effekte',sum(LISTE.values()),'Dateien')
