"""Icons fuer Material und Toves Liste, 128 x 128, im Licht der uebrigen Icons (warm von links, Cyan und Magenta am Rand)."""
import numpy as np, cv2, os, sys
Z=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../icons/'); N=320
L=lambda a:np.sqrt((a*a).sum(-1))
v=lambda *a:np.array(a,np.float32)
def rot(p,ax,w):
    c,s=np.cos(w),np.sin(w); q=p.copy(); i,j=[(1,2),(2,0),(0,1)][ax]; q[...,i]=c*p[...,i]+s*p[...,j]; q[...,j]=-s*p[...,i]+c*p[...,j]; return q
def kugel(p,c,r): return L(p-v(*c))-r
def ell(p,c,r): q=(p-v(*c))/v(*r); return (L(q)-1)*min(r)
def kiste(p,c,b,r=.03):
    q=np.abs(p-v(*c))-v(*b)+r; return L(np.maximum(q,0))+np.minimum(q.max(-1),0)-r
def torus(p,c,R,r,ax=1):
    q=p-v(*c); o=[i for i in range(3) if i!=ax]; k=np.sqrt(q[...,o[0]]**2+q[...,o[1]]**2)-R; return np.sqrt(k*k+q[...,ax]**2)-r
def zyl(p,c,r,h,ax=1,rd=.02):
    q=p-v(*c); o=[i for i in range(3) if i!=ax]; a=np.sqrt(q[...,o[0]]**2+q[...,o[1]]**2)-r+rd; b=np.abs(q[...,ax])-h+rd; return np.minimum(np.maximum(a,b),0)+np.sqrt(np.maximum(a,0)**2+np.maximum(b,0)**2)-rd
def sechs(p,c,r,h,ax=1):
    q=p-v(*c); o=[i for i in range(3) if i!=ax]; a,b=np.abs(q[...,o[0]]),np.abs(q[...,o[1]]); return np.maximum(np.maximum(a*.866+b*.5,b)-r,np.abs(q[...,ax])-h)-.02
def kap(p,a,b,r):
    a,b=v(*a),v(*b); pa=p-a; ba=b-a; h=np.clip((pa*ba).sum(-1)/(ba*ba).sum(),0,1)[...,None]; return L(pa-ba*h)-r
def U(*t):
    d=t[0][0]; m=np.zeros(d.shape,int)
    for i,x in enumerate(t[1:],1): k=x[0]<d; d=np.where(k,x[0],d); m=np.where(k,i,m)
    return d,m
KU=(.62,.30,.16); WE=(.80,.79,.76); SCH=(.07,.08,.10); CY=(.2,1.6,1.8); MA=(1.8,.25,.95); GO=(.75,.55,.2); OR=(.85,.42,.12)
S={}
S['draht']=lambda p:(lambda q:U((torus(q,(0,.20,0),.62,.10),KU),(torus(q,(.05,.02,.03),.60,.10),KU),(torus(q,(-.03,-.17,-.02),.63,.10),KU),(torus(rot(q,0,.25),(.02,.1,0),.55,.08),KU),(torus(q,(.62,0,0),.24,.05,2),SCH),(kap(q,(.5,-.2,.5),(.95,-.35,.75),.07),KU)))(rot(rot(p,1,.4),0,.55))
S['gewebe']=lambda p:(lambda q:U((kiste(q,(0,-.32,0),(.80,.12,.56),.11)+.012*np.sin(q[...,0]*34)*np.sin(q[...,2]*34),WE),(kiste(q,(.03,-.06,.02),(.76,.12,.53),.11)+.012*np.sin(q[...,0]*34)*np.sin(q[...,2]*34),(.66,.70,.70)),(kiste(q,(-.02,.20,0),(.72,.11,.50),.1)+.012*np.sin(q[...,0]*34)*np.sin(q[...,2]*34),WE),(kiste(q,(.3,-.06,.02),(.09,.41,.60),.05),CY)))(rot(rot(p,1,.5),0,.5))
S['zelle']=lambda p:(lambda q:U((sechs(q,(0,-.05,0),.52,.62),(.80,.36,.12)),(sechs(q,(0,.05,0),.545,.10),CY),(sechs(q,(0,-.32,0),.55,.05),SCH),(sechs(q,(0,.62,0),.42,.08),SCH),(zyl(q,(-.17,.76,0),.09,.10),GO),(zyl(q,(.17,.76,0),.09,.10),GO)))(rot(rot(p,1,.3),0,.35))
S['keramik']=lambda p:(lambda q:U((sechs(rot(q,1,.2),(-.22,-.25,.1),.62,.07),(.60,.36,.26)),(sechs(q,(.18,.05,-.05),.62,.08),WE),(sechs(q,(.18,.13,-.05),.36,.06),(.66,.65,.62)),(zyl(q,(.18,.2,-.05),.09,.05),SCH)))(rot(rot(p,1,.35),0,.95))
S['schaltung']=lambda p:(lambda q:U((kiste(q,(0,-.05,0),(.78,.05,.55),.03),(.07,.30,.24)),(kiste(q,(-.15,.07,0),(.27,.08,.25),.02),SCH),(kiste(q,(.42,.05,-.22),(.14,.07,.12),.02),(.45,.46,.5)),(zyl(q,(.45,.10,.22),.11,.13),(.55,.25,.15)),(kiste(q,(-.15,.155,0),(.12,.006,.02),.004),CY),*[(kiste(q,(-.60+i*.2,.0,.55),(.05,.035,.09),.01),GO) for i in range(7)]))(rot(rot(p,1,.45),0,.85))
def facett(q,r):
    d=-9; g=(1+5**.5)/2
    for a in [(1,1,1),(1,1,-1),(1,-1,1),(-1,1,1),(0,1/g,g),(0,-1/g,g),(1/g,g,0),(-1/g,g,0),(g,0,1/g),(g,0,-1/g)]: n=v(*a); n=n/np.linalg.norm(n); d=np.maximum(d,np.abs((q*n).sum(-1)))
    return d-r
S['spiegelkern']=lambda p:(lambda q:U((facett(q,.60),(1.0,1.0,1.05)),(torus(q,(0,0,0),.76,.055),SCH),(torus(q,(0,0,0),.80,.02),MA),(kap(q,(0,.6,0),(0,.86,0),.07),GO),(kap(q,(0,-.6,0),(0,-.86,0),.07),GO)))(rot(rot(p,1,.3),2,.35))
S['t_muschel']=lambda p:(lambda q:U(*[(ell(q,(-.40+.62*(1-.80**i)*1.55,.0+.05*np.sin(i),0),(.36*.82**i,.44*.80**i,.42*.80**i)),(.86-.03*i,.66-.03*i,.52)) for i in range(8)],(ell(q,(-.52,-.16,.22),(.30,.30,.22)),(.95,.62,.52))))(rot(rot(p,2,-.45),1,-.3))
S['t_murmel']=lambda p:U((kugel(p,(0,-.05,0),.62),(.12,.30,.34)))
S['t_kassette']=lambda p:(lambda q:U((kiste(q,(0,0,0),(.82,.54,.09),.05),(.13,.13,.15)),(kiste(q,(0,.12,.09),(.70,.28,.015),.01),(.85,.80,.68)),(kiste(q,(0,.10,.11),(.36,.12,.012),.01),SCH),(torus(q,(-.22,.10,.12),.075,.028,2),WE),(torus(q,(.22,.10,.12),.075,.028,2),WE),(kiste(q,(0,.33,.108),(.6,.03,.008),.005),(.9,.2,.35)),(kiste(q,(0,-.42,.09),(.45,.09,.03),.02),(.2,.2,.23))))(rot(rot(p,1,.35),0,.2))
S['t_schnee']=lambda p:(lambda q:U((kugel(q,(0,.16,0),.56),(.34,.44,.50)),(zyl(q,(0,-.52,0),.52,.17,1,.06),(.45,.16,.10)),(zyl(q,(0,-.42,0),.545,.03),GO)))(rot(p,0,.25))
S['t_karte']=lambda p:(lambda q:U((kiste(q,(0,0,0),(.48,.80,.025),.02),(.86,.76,.50)),(kiste(q,(0,.58,.02),(.44,.12,.012),.005),(.75,.25,.12)),*[(kiste(q,(-.06*(i%2),.25-i*.17,.02),(.32-.05*(i%3),.028,.01),.005),(.2,.18,.16)) for i in range(4)],(torus(q,(.2,-.58,.02),.11,.018,2),(.25,.25,.6))))(rot(rot(p,2,-.35),1,.35))
S['t_feder']=lambda p:(lambda q:(lambda k:U((np.maximum(ell(k,(0,.12,0),(.25,.80,.05)),-(np.abs(np.sin(k[...,1]*9+np.abs(k[...,0])*7))*0+1))+.012*np.sin((k[...,1]-np.abs(k[...,0])*1.1)*60),(.74,.76,.80)),(kap(k,(0,-.98,0),(0,.80,.03),.022),(.9,.86,.75))))(np.stack([q[...,0]-.18*q[...,1]**2,q[...,1],q[...,2]],-1)))(rot(rot(p,2,-.6),1,.35))
S['t_kern']=lambda p:(lambda q:U((ell(q,(0,.0-.0,0),(.36+0*0,.66,.20)),(.10,.10,.11))))(rot(rot(p,2,-.5),0,-.2))
S['t_brille']=lambda p:(lambda q:U((ell(q,(-.40,0,0),(.33,.27,.05)),(.10,.05,.10)),(ell(q,(.40,0,0),(.33,.27,.05)),(.10,.05,.10)),(torus(q*v(1,1.2,1),(-.40,0,0),.33,.035,2),(.8,.55,.2)),(torus(q*v(1,1.2,1),(.40,0,0),.33,.035,2),(.8,.55,.2)),(kap(q,(-.09,.07,0),(.09,.07,0),.03),(.8,.55,.2)),(kap(q,(-.73,.05,0),(-.70,.12,-.9),.03),(.8,.55,.2)),(kap(q,(.73,.05,0),(.70,.12,-.9),.03),(.8,.55,.2))))(rot(rot(p,1,.5),0,.4))
S['t_zapfen']=lambda p:(lambda q:U((ell(q,(0,0,0),(.46,.70,.46))+.07*np.sin(np.arctan2(q[...,2],q[...,0])*8+np.floor(q[...,1]*8)*np.pi)*np.abs(np.cos(q[...,1]*8*np.pi/1))-.02,(.40,.25,.15)),(kap(q,(0,.66,0),(0,.86,0),.05),(.3,.2,.12))))(rot(rot(p,2,.4),0,.2))
S['t_stein']=lambda p:(lambda q:U((ell(q,(0,0,0),(.66,.50,.44))+.035*np.sin(q[...,0]*6+1)*np.sin(q[...,1]*7)*np.sin(q[...,2]*5+2),(1.05,.52,.08))))(rot(p,2,.3))
S['t_hase']=lambda p:(lambda q:U((ell(q,(0,-.42,0),(.36,.42,.30)),(.62,.52,.45)),(ell(q,(0,.14,.04),(.31,.27,.27)),(.68,.58,.50)),(ell(rot(q,2,.18),(-.02,.62,0),(.10,.36,.07)),(.62,.52,.45)),(ell(rot(q-v(.22,.30,0),2,1.15),(0,.26,0),(.10,.34,.07)),(.62,.52,.45)),(kugel(q,(-.11,.18,.29),.038),SCH),(kugel(q,(.12,.18,.29),.045),(.55,.12,.12)),(ell(q,(0,.08,.30),(.05,.035,.03)),(.85,.45,.45)),(ell(q,(-.33,-.32,.12),(.11,.25,.11)),(.62,.52,.45)),(ell(q,(.33,-.32,.12),(.11,.25,.11)),(.62,.52,.45)),(ell(q,(-.2,-.80,.18),(.15,.12,.22)),(.68,.58,.50)),(ell(q,(.2,-.80,.18),(.15,.12,.22)),(.68,.58,.50))))(rot(p,1,.25)*1.02)
S['t_sterne']=lambda p:(lambda q:U((kiste(q,(0,0,0),(.76,.62,.03),.02)+0*q[...,0],(.05,.09,.20)),(torus(q,(0,0,.03),.46,.013,2),(.7,.75,.8)),(torus(q,(0,0,.03),.28,.010,2),(.5,.55,.65)),*[(kugel(q,(.5*np.sin(i*2.4)*(.4+i*.05),.42*np.cos(i*2.4)*(.4+i*.05),.03),.022+.012*(i%3==0)),(1.5,1.5,1.35)) for i in range(13)],(kugel(q,(.18,.12,.04),.05),(1.9,.35,.12))))(rot(rot(p,1,.35),2,.12))
yy,xx=np.mgrid[0:N,0:N].astype(np.float32); xx=(xx+.5)/N*2-1; yy=1-(yy+.5)/N*2
def bild(n,f):
    o=np.stack([xx*1.08,yy*1.08,np.full_like(xx,3.0)],-1); t=np.zeros_like(xx)
    g=lambda p:U(*[(a,) for a in [0]]) if 0 else f(p)
    def d(p):
        r=szene(p,f); return r
    for _ in range(90):
        q=o.copy(); q[...,2]-=t; e,_m=d(q); t+=np.clip(e,-.05,.4)*.72
    q=o.copy(); q[...,2]-=t; e,m=d(q); hit=(np.abs(e)<.02)&(t<5); h=.004
    n_=np.stack([d(q+v(h,0,0))[0]-d(q-v(h,0,0))[0],d(q+v(0,h,0))[0]-d(q-v(0,h,0))[0],d(q+v(0,0,h))[0]-d(q-v(0,0,h))[0]],-1); n_/=np.maximum(L(n_),1e-6)[...,None]
    fa=farben(f)[m]
    if n=='t_murmel':
        w=np.arctan2(q[...,1]+.05,q[...,0])+L(q)*2+q[...,0]*3; s=np.clip(np.sin(w*2.0)*3,0,1)[...,None]*np.clip(1.2-L(q[...,:2])*1.4,0,1)[...,None]; fa=fa*(1-s)+v(.95,.35,.10)*s*1.2
    if n=='t_kern': s=(np.sin(np.arctan2(q[...,0]*1.0,q[...,2]+.25)*16)>.35)[...,None]; fa=np.where(s,v(.72,.70,.64),fa)
    if n=='t_schnee':
        s=(q[...,1]<.02+.10*np.sin(q[...,0]*4))[...,None]&(m==0)[...,None]; fa=np.where(s,v(.92,.95,1.0),fa); z=rs(q); fa=np.where((z>.985)[...,None]&(m==0)[...,None],v(1.5,1.5,1.5),fa)
        tw=((np.abs(q[...,0])<.022)&(q[...,1]>-.02)&(q[...,1]<.58))|(np.hypot(q[...,0],q[...,1]-.33)<.085); fa=np.where((tw&(m==0))[...,None],v(.30,.32,.36),fa)
    if n=='t_stein': z=(np.hypot(q[...,0]-.05,(q[...,1]+.02)*1.8)<.10)|(np.abs(np.hypot(q[...,0]-.05,q[...,1])-.13)<.012)&(np.abs(q[...,1])<.09); fa=np.where(z[...,None],v(.15,.07,.02),fa)
    li=lambda a:np.clip((n_*(v(*a)/np.linalg.norm(a))).sum(-1),0,1)
    k=li((-.6,.8,.7)); r1=li((1,.2,-.25))**1.3; r2=li((-1,-.3,-.2))**1.3; re=2*n_[...,2:3]*n_-v(0,0,1); gl=np.clip((re*(v(-.5,.75,.5)/np.linalg.norm([.5,.75,.5]))).sum(-1),0,1)
    spg={'spiegelkern':1.0,'t_murmel':.9,'t_schnee':.8,'t_brille':.7,'t_stein':.6}.get(n,.22)
    c=fa*(.20+.95*k)[...,None]+fa*.12*np.clip(n_[...,1:2],0,1)+(r1[...,None]*v(.05,.55,.65)+r2[...,None]*v(.60,.10,.38))*.62+(gl**24*spg)[...,None]
    if n=='spiegelkern': um=np.clip(re[...,1]*.5+.5,0,1)[...,None]; c=np.where((m==0)[...,None],(v(.10,.14,.20)*(1-um)+v(.80,.92,1.0)*um**2+(re[...,0:1]>.5)*v(.0,.5,.6)+(re[...,0:1]<-.6)*v(.6,.1,.4))*(.5+.6*k[...,None]),c)
    glow=(fa.max(-1)>1.4); c=np.where(glow[...,None],fa*.72,c)
    c=np.clip(c,0,None); c=c/(1+c*.18); c=np.clip(c,0,1)**(1/1.55)
    a=hit.astype(np.float32); rgb=c*a[...,None]
    a=cv2.resize(a,(128,128),interpolation=cv2.INTER_AREA); rgb=cv2.resize(rgb.astype(np.float32),(128,128),interpolation=cv2.INTER_AREA)/np.maximum(a,1e-3)[...,None]
    cv2.imwrite(Z+n+'.png',(np.dstack([rgb[...,::-1],a]).clip(0,1)*255).round().astype(np.uint8))
def rs(q): return np.modf(np.abs(np.sin(np.floor(q[...,0]*36)*12.9898+np.floor(q[...,1]*36)*78.233)*43758.5453))[0]
_f={}
def szene(p,f):
    global _letzt
    r=[None]; 
    return f(p)
def farben(f): return np.array(_f[f],np.float32)
_U=U
def U(*t):
    global _akt; _akt=[x[1] for x in t]; return _U(*t)
nur=sys.argv[1:]
for n,f in S.items():
    if nur and n not in nur: continue
    f(np.zeros((1,3),np.float32)); _f[f]=_akt; bild(n,f)
f=list(S); im=np.full((3*134,6*134,3),(58,42,29),np.uint8)
for i,n in enumerate(f):
    a=cv2.imread(Z+n+'.png',-1); al=a[...,3:]/255; y,x=i//6*134,i%6*134; im[y:y+128,x:x+128]=(a[...,:3]*al+im[y:y+128,x:x+128]*(1-al)).astype(np.uint8)
cv2.imwrite('/tmp/icons2.png',im)
