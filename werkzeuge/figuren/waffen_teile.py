"""Waffen fuer die Hand der Spielfigur und Bilder der Wurfsachen. python3 waffen_teile.py [m|w|mw] [Teil...]
Rechnet in einem Rahmen je Griffart: t entlang der Waffe (0 = Faust), u zur Schneide oder nach oben, e zur Seite."""
from ruestung_teile import *
HOLZ=lack('#6b4a2c','#3c2a1a',.72,.5,.4,12); WEISS=lack('#cfc7b2','#55504a',.5,.8,.5,13); PET=lack('#3f6f73','#4b4b49',.5,.8,.5,14); SCHNEIDE=metall('#c3c9cf',.20,.10,15); GELBG=glut('#d08a10'); TUCH=stoff('#7d4a35',0,.5,16,.9,'#4d2d20'); GLAS=glas('#3c5f3a')
# alte Waffe, die denselben Griff benutzt: (Name, wo die Faust liegt, Vorzeichen fuer "oben"/Schneide)
GRIFF={'klinge':('haken',-.01,-1),'stange':('stange',-.15,1),'axt':('axt',-.174,1),'nadler':('nadler',-.268,-1),'harpune':('harpune',-.445,None),'pistole':('pistole',-.169,-1)}
B2={}; ALT={}
def waffe(griff,alt=None):
    def d(f): B2[f.__name__]=(f,griff); return f
    return d
class Hand:
    K=None
    def __init__(s,L,T,griff):
        s.L,s.T=L,T; g=L.g; s.k='wrist.R'
        if Hand.K is None or Hand.K[0]!=g: Hand.K=(g,json.load(open(R+g+'.json')),open(R+g+'.bin','rb').read())
        n,h,vz=GRIFF[griff]; P=s.netz(n)[0]; c=P.mean(0); _,_,vt=np.linalg.svd(P-c,full_matrices=False); a=vt[0]; a=-a if a[1]>0 else a; b=vt[1]; t=(P-c)@a; d=(P-c)@b
        if griff in('nadler','pistole'): # der Griff sitzt hinten und zeigt nach unten
            m=t<h+.09; b=b if abs(d[m].max())>abs(d[m].min()) else -b; u=-b
        elif griff=='harpune': u=b if b[1]<0 else -b
        elif griff=='axt': m=t>.08; u=-b if d[m].max()>-d[m].min() else b # die Klinge sitzt auf der kuerzeren Seite
        elif griff=='klinge': m=t>.28; u=b if d[m].max()>-d[m].min() else -b # wohin der Haken zeigt
        else: u=b
        s.a,s.u,s.e=a,u,np.cross(a,u); s.o=c+a*h; s.F=np.stack([s.u,s.e,s.a],1) # Spalten: x=u, y=e, z=t
        if griff=='klinge': s.o=c-a*.01+0*u
    def netz(s,n):
        _,K,Bi=Hand.K; k=K['teile'][f'waffe_{n}_v']; h=lambda q,t:np.frombuffer(Bi[k[q][0]:k[q][0]+k[q][1]],t)
        return h('P',np.float32).reshape(-1,3).astype(float),h('N',np.float32).reshape(-1,3).astype(float),h('C',np.uint8).reshape(-1,4)/255.,h('V',np.float32).reshape(-1,2).astype(float),h('T',np.int32).reshape(-1,3).astype(int)
    def alt(s,n,ton=(1,1,1),hell=1.,wo=None):
        P,N,C,V,T_=s.netz(n); c=np.clip(C[:,:3]*hell*np.array(ton)/.80,0,1); me=np.clip(V[:,1],0,2); s.T.dazu(P,N,T_,c,V[:,0],me,C[:,3],s.k)
    def p(s,t,u=0.,e=0.): return s.o+s.a*t+s.u*u+s.e*e
    def box(s,t,u,e,lt,lu,le,mat,rund=.006,n=7,form=None): kasten(s.T,s.p(t,u,e),(lu,le,lt),mat,s.k,s.F,rund,n,form)
    def rund(s,t0,t1,r,mat,u=0.,e=0.,n=20,r1=None): r1=r if r1 is None else r1; f=min(.003,r*.3); l=t1-t0; dreh(s.T,s.p(t0,u,e),s.a,[(0,0),(r-f,0),(r,f),(r1,l-f),(r1-f,l),(0,l)],mat,s.k,n)
    def quer(s,t,u,b,r,mat,n=20): dreh(s.T,s.p(t,u,-b/2),s.e,[(0,0),(r-.002,0),(r,.002),(r,b-.002),(r-.002,b),(0,b)],mat,s.k,n)
    def ring(s,t,R_,r,mat,u=0.,e=0.,n=26): wulst(s.T,s.p(t,u,e),s.a,R_,r,mat,s.k,n,7)
    def rohr(s,l,r,mat,n=40,m=8): rohr(s.T,[s.p(*q) for q in l],r,mat,s.k,m,n)
    def griff(s,t0,t1,r,mat,rillen=6):
        s.rund(t0,t1,r,mat); [s.ring(t0+(t1-t0)*(i+.5)/rillen,r,.0022,SCHWARZ) for i in range(rillen)]
    def blatt(s,t0,t1,breit,dick,mat,schneide,spitz=.35,krumm=0.,u0=0.,n=26,glueh=None):
        """Klinge: Ruecken bei u0-breit/2, Schneide bei u0+breit/2, zur Spitze hin schmaler"""
        k=np.linspace(0,1,n); br=breit*np.clip((1-k)/spitz,0,1)**.55; br=np.where(k>1-spitz,br,breit); mi=u0+krumm*k**2; q=np.array([-1.,-.93,-.5,.15,.62,1.]); h=np.array([.25,1.,1.,1.,.42,.0])
        x=np.concatenate([q,q[::-1]]); y=np.concatenate([h,-h[::-1]])*dick/2; hint=mi-breit/2; U=hint[:,None]+br[:,None]*(x[None]+1)/2; Y=y[None]*np.clip(br/breit*1.6,0,1)[:,None]; X=s.o+s.a*(t0+(t1-t0)*k)[:,None,None]+s.u*U[...,None]+s.e*Y[...,None]
        N=normale(X,True,s.e*np.sign(y+1e-9)[None,:,None]+s.u*(x*.02)[None,:,None]); P=X.reshape(-1,3); sch=np.tile(x>.55,n); C,r,m=mat(P,np.zeros(len(P))); C2,r2,m2=schneide(P,np.zeros(len(P))); C=np.where(sch[:,None],C2,C); r=np.where(sch,r2,r); m=np.where(sch,m2,m); s.T.dazu(P,N.reshape(-1,3),gitter(n,12,True),C,r,m,None,s.k)
        if glueh: rohr(s.T,X[:-1,5],.0024,glueh,s.k,6,60)
        return X
# ===== Faust ===============================================================================
def faust(h):
    """Rahmen vor den Knoecheln: x laengs der Knoechel, y Handruecken, z nach vorn"""
    J=h.L.J; k=(J['finger2-1.R']+J['finger5-1.R'])/2; m=nm(k-J['wrist.R']); x=J['finger2-1.R']-J['finger5-1.R']; x=nm(x-m*(x@m)); y=np.cross(m,x); y=-y if (h.o-k)@y>0 else y; return k,np.stack([x,np.cross(m,x) if np.cross(m,x)@y>0 else np.cross(m,x),m],1),(1 if np.cross(m,x)@y>0 else -1)
@waffe('klinge')
def schlagring(h):
    k,F,r=faust(h); c=k+F[:,2]*.014; X,Y,Z_=F.T
    for i,q in enumerate(np.linspace(-.040,.040,4)): wulst(h.T,c+X*q+Z_*(-.004*abs(i-1.5)),nm(X*.15+Y*0+Z_*0+np.cross(X,Z_)*0+X),.0165,.0052,STAHL,h.k,22,8,(1,1.05)); kasten(h.T,c+X*q+Z_*(.019-.004*abs(i-1.5)),(.017,.020,.012),STAHL,h.k,F,.004,5)
    kasten(h.T,c+Z_*.012,(.105,.015,.010),DUNKEL,h.k,F,.004,7); [dreh(h.T,c+X*q+Z_*.012,X*np.sign(q),[(0,.016),(.007,.015),(.009,.010),(.009,-.004)],MESSING,h.k,6) for q in(-.050,.050)]
@waffe('klinge')
def schockfaust(h):
    k,F,r=faust(h); X,Y,Z_=F.T; Y=Y*r; c=k-Z_*.045+Y*.026; kasten(h.T,c,(.088,.020,.085),GRAPHIT,h.k,F,.008,7); kasten(h.T,c+Y*.013,(.050,.012,.050),PET,h.k,F,.004,6); kasten(h.T,k+Z_*.016,(.104,.034,.016),GRAPHIT,h.k,F,.006,7)
    for q in(-.030,.030): rohr(h.T,[c+X*q+Y*.010-Z_*.02,c+X*q+Y*.022+Z_*.03,k+X*q+Y*.024+Z_*.02,k+X*q+Z_*.030],.0045,KUPFER,h.k,7,30); dreh(h.T,k+X*q+Z_*.022,Z_,[(0,.032),(.003,.030),(.007,.010),(.009,0),(.009,-.006)],STAHL,h.k,12); wulst(h.T,k+X*q+Z_*.036,Z_,.0085,.0024,CY,h.k,18,6)
    rohr(h.T,[k+X*(-.030)+Z_*.052,k+X*(-.010)+Z_*.060+Y*.004,k+X*.010+Z_*.050-Y*.003,k+X*.030+Z_*.052],.0016,CY,h.k,5,24); [kasten(h.T,c+Y*.020+X*q,(.006,.003,.030),CY,h.k,F,.001,4) for q in(-.012,0,.012)]
    rohr(h.T,[c-Z_*.045+X*.02,c-Z_*.10+X*.03+Y*.02,c-Z_*.15+X*.01+Y*.01],.0055,GUMMI,h.k,7,24)
@waffe('klinge')
def kolbenfaust(h):
    k,F,r=faust(h); X,Y,Z_=F.T; Y=Y*r; m=lack('#a3701e','#4a4a4a',.45,.9,.6,3); c=k-Z_*.060+Y*.034
    kasten(h.T,k+Z_*.030,(.128,.092,.040),DUNKEL,h.k,F,.012,8); kasten(h.T,k+Z_*.058,(.112,.078,.018),STAHL,h.k,F,.006,8); [dreh(h.T,k+Z_*.066+X*x+Y*y,Z_,[(0,.014),(.004,.012),(.012,0),(.012,-.004)],STAHL,h.k,8) for x in(-.036,0,.036) for y in(-.022,.022)]
    kasten(h.T,c,(.112,.048,.100),m,h.k,F,.014,8); 
    for x in(-.034,.034): dreh(h.T,c+X*x+Y*.034-Z_*.075,Z_,[(0,0),(.018,0),(.021,.004),(.021,.105),(.018,.110),(.011,.112),(.011,.150),(0,.150)],GRAPHIT,h.k,20); wulst(h.T,c+X*x+Y*.034+Z_*.010,Z_,.0215,.0032,OR,h.k,24,7); dreh(h.T,c+X*x+Y*.034+Z_*.035,Z_,[(.0085,0),(.0085,.055)],SCHNEIDE,h.k,14)
    rohr(h.T,[c+X*.034+Y*.034-Z_*.075,c+X*.03+Y*.05-Z_*.13,c-X*.0+Y*.03-Z_*.17],.007,GUMMI,h.k,8,24); rohr(h.T,[c-X*.034+Y*.034-Z_*.075,c-X*.03+Y*.05-Z_*.13,c-X*.0+Y*.03-Z_*.17],.007,GUMMI,h.k,8,24)
# ===== Klingen =============================================================================
@waffe('klinge')
def messer(h):
    h.griff(-.075,.065,.0135,GUMMI,7); h.rund(-.090,-.075,.0155,STAHL); h.box(.072,0,0,.014,.052,.026,DUNKEL,.005); h.blatt(.078,.330,.036,.0055,metall('#70767c',.3,.25,2),SCHNEIDE,.38,.010,.0,26,CY); h.box(.105,-.004,0,.050,.020,.014,GRAPHIT,.004)
@waffe('klinge')
def saebel(h):
    h.griff(-.080,.070,.014,TUCH,8); h.rund(-.096,-.080,.017,STAHL); h.rohr([(-.085,.0),(-.07,.045),(0,.062),(.06,.048),(.078,.0)],.0045,STAHL,40)
    X=h.blatt(.075,.60,.030,.007,metall('#5c6167',.45,.45,3),metall('#5c6167',.45,.45,3),.12,.030,.0,34); n=31 # Fahrradkette auf der Schneide
    for i in range(n):
        k=i/(n-1)*.93+.01; t=.085+(.60-.085)*k; u=.018+.030*k*k-.004*(k>.88); g=.030*2*k/.52; s_=h.a+h.u*g; s_=nm(s_); q=h.p(t,u); dreh(h.T,q-h.e*.0065,h.e,[(0,0),(.0052,0),(.0052,.013),(0,.013)],DUNKEL,h.k,8)
        if i%2==0: F=np.stack([np.cross(h.e,s_),h.e,s_],1); [kasten(h.T,q+s_*.012+h.e*y,(.013,.0024,.034),STAHL,h.k,F,.0011,4) for y in(-.0062,.0062)]; kasten(h.T,q+s_*.012+h.u*.010,(.014,.005,.012),SCHNEIDE,h.k,F,.001,5,lambda x:np.stack([x[...,0],x[...,1],x[...,2]*np.clip(.6-.6*x[...,0],0.05,1)],-1))
@waffe('klinge')
def klinge2(h):
    h.griff(-.090,.075,.0135,SCHWARZ,9); h.rund(-.108,-.090,.016,GRAPHIT); h.ring(-.098,.0162,.0022,MA); h.box(.085,0,0,.022,.050,.032,GRAPHIT,.006,8); h.box(.085,.0,0,.006,.053,.034,MA,.002,5)
    h.blatt(.095,.72,.030,.0042,metall('#2b3036',.22,.05,2),metall('#aab4c0',.12,.0,2),.14,.022,.0,36,MA); h.box(.16,-.012,0,.13,.010,.009,GRAPHIT,.003)
# ===== Stangen =============================================================================
@waffe('stange')
def gabel(h):
    h.rund(-.95,.62,.0145,PET,n=16); [h.rund(t,t+.10,.0175,GUMMI) for t in(-.06,-.30)]; [h.ring(t,.0155,.0035,DUNKEL) for t in(-.94,-.5,.1,.35)]; h.rund(.55,.66,.022,STAHL,n=18); h.box(.67,0,0,.026,.20,.028,STAHL,.008,9)
    for x in(-.088,0,.088): h.rohr([(.67,x*1.0),(.72,x*1.06),(.80,x*.96),(.93,x*.80)],.0075,STAHL,30); h.rund(.915,.99,.0105,SCHNEIDE,x*.80,0,12,.0012); h.box(.93,x*.80+(.010 if x>=0 else -.010),0,.030,.016,.005,SCHNEIDE,.002,5); h.ring(.80,.0105,.0032,CY,x*.96)
    h.rohr([(.60,.02),(.45,.030),(.2,.018),(-.1,.026),(-.4,.017),(-.75,.03),(-.93,.01)],.005,SCHWARZ,80); h.box(.44,.034,0,.12,.036,.040,GRAPHIT,.008,7); h.box(.44,.054,0,.07,.004,.010,CY,.001,4)
@waffe('stange')
def haken2(h):
    h.alt('stange',(.80,.86,1.0),.80); h.rund(.36,.62,.020,GRAPHIT); [h.ring(.385+i*.045,.026,.0055,KUPFER) for i in range(5)]; [h.ring(.408+i*.045,.0215,.0030,CY) for i in range(5)]
    h.rund(.62,.95,.0085,SCHNEIDE,0,0,14,.0015); [h.rohr([(.60,.0,.0),(.66,.045*np.cos(w),.045*np.sin(w)),(.78,.040*np.cos(w),.040*np.sin(w)),(.86,.022*np.cos(w),.022*np.sin(w))],.0045,STAHL,30) for w in(0,2.09,4.19)]; h.ring(.80,.012,.003,CY)
# ===== Aexte ===============================================================================
@waffe('axt')
def hammer(h):
    h.rund(-.24,.46,.0165,HOLZ,n=16); [h.ring(-.18+i*.026,.0168,.0036,TUCH) for i in range(10)]; h.rund(-.26,-.235,.021,STAHL); h.box(.45,.0,0,.13,.10,.110,DUNKEL,.012,9)
    h.box(.45,.115,0,.118,.13,.104,lack('#a3701e','#4a4a4a',.45,.9,.6,3),.012,9); h.box(.45,.190,0,.132,.030,.118,STAHL,.008,9); h.box(.45,-.085,0,.09,.09,.080,GRAPHIT,.012,8); h.quer(.45,-.100,.112,.030,STAHL,18)
    [h.quer(.45+q*.040,.045,.122,.009,MESSING,6) for q in(-1,1)]; [h.box(.45+q,.115,.0525,.012,.10,.004,OR,.001,4) for q in(-.03,.03)]; [h.box(.45+q,.115,-.0525,.012,.10,.004,OR,.001,4) for q in(-.03,.03)]
    h.rohr([(.40,-.11,.02),(.30,-.075,.02),(.15,-.03,.01),(.0,-.02,0)],.006,GUMMI,40)
@waffe('axt')
def beil2(h):
    h.alt('axt',(1.0,.86,.80),.72); P=h.netz('axt')[0]; t=(P-h.o)@h.a; u=(P-h.o)@h.u; k=[]
    for x in np.linspace(t[u>.095].min()+.008,t[u>.095].max()-.008,18): m=(abs(t-x)<.022)&(u>.05); k.append((x,u[m].max()+.004))
    k=[k[i] for i in range(0,18)]; k=np.array(k); k[:,1]=np.maximum(k[:,1],np.convolve(np.pad(k[:,1],2,'edge'),np.ones(5)/5,'valid')); h.rohr([(a,b,0) for a,b in k],.0062,glut('#ff5a10'),70,8); h.rohr([(a,b-.014,0) for a,b in k],.0085,glut('#c03a08'),70,8)
    z=float(k[:,0].mean()); h.quer(z,.02,.085,.024,GRAPHIT,18); h.quer(z,.02,.092,.014,OR,16); h.rund(-.14,-.02,.021,GRAPHIT); [h.ring(-.12+i*.028,.0212,.0025,OR) for i in range(4)]
# ===== Nadler ==============================================================================
def _griffstueck(h,mat,t=0.,neig=.35,lang=.115,dick=.030):
    """Pistolengriff nach unten, leicht nach hinten"""
    h.rohr([(t+.012,-.010),(t+.0,-.045),(t-.012*neig*3,-lang)],dick*.62,mat,20,12); h.rohr([(t+.030,-.030),(t+.055,-.062),(t+.045,-.078),(t+.010,-.078)],.0035,DUNKEL,24,6)
@waffe('nadler')
def streuer(h):
    h.box(.12,.028,0,.24,.062,.066,GELB,.012,9); h.box(-.10,.022,0,.20,.044,.040,GRAPHIT,.012,8); h.box(-.20,.004,0,.026,.10,.048,GUMMI,.010,7); _griffstueck(h,GUMMI)
    h.rund(.235,.262,.052,DUNKEL,.030,0,28); [h.rund(.25,.47,.0125,STAHL,.030+.030*np.cos(w),.030*np.sin(w),14) for w in np.arange(6)*pi/3]; h.rund(.25,.45,.0125,DUNKEL,.030,0,14); [h.rund(t,t+.016,.049,DUNKEL,.030,0,28) for t in(.34,.45)]
    h.quer(.14,-.030,.085,.050,lack('#8e2a20','#55524e',.42,.7,.4,4),26); h.quer(.14,-.030,.092,.018,STAHL,16); h.rohr([(.02,.055,.03),(-.06,.075,.045),(-.13,.05,.03),(-.17,.02,.02)],.007,GUMMI,40); h.rohr([(.05,.06),(.07,.095),(.17,.095),(.19,.06)],.006,DUNKEL,40)
@waffe('nadler')
def nagler2(h):
    h.alt('nadler',(.80,.95,1.0),.80); P=h.netz('nadler')[0]; e=((P-h.o)@h.a).max(); u=float(np.median(((P-h.o)@h.u)[((P-h.o)@h.a)>e-.12])); h.rund(e-.30,e+.09,.0125,STAHL,u+.036); h.rund(e-.02,e+.09,.0125,STAHL,u); [h.box(e-.30+i*.10,u+.018,0,.022,.075,.044,GRAPHIT,.006,7) for i in range(4)]
    [h.ring(e+.085,.0125,.0030,CY,x) for x in(u,u+.036)]; h.rund(e-.52,e-.31,.026,PET,u+.052,0,20); h.ring(e-.42,.0262,.003,CY,u+.052)
# ===== Harpunen ============================================================================
@waffe('harpune')
def gummiharpune(h):
    h.box(.30,.010,0,1.02,.034,.030,HOLZ,.009,9); h.box(-.17,-.006,0,.12,.070,.030,HOLZ,.010,8); h.rohr([(.0,-.012),(-.012,-.05),(-.026,-.105)],.0165,TUCH,20,12); h.rohr([(.028,-.02),(.05,-.055),(.04,-.07),(.005,-.07)],.0035,DUNKEL,24,6)
    h.rund(-.02,1.02,.0048,STAHL,.034,0,10); h.rund(1.0,1.09,.010,SCHNEIDE,.034,0,10,.001); h.box(1.0,.045,0,.035,.020,.004,SCHNEIDE,.001,5); h.box(.80,.012,0,.03,.03,.13,STAHL,.006,8); rot=lack('#7c2a22','#5a2a22',.8,.2,.4,9)
    [h.rohr([(.80,.018,x),(.55,.026,x*.8),(.25,.034,x*.45),(.03,.040,0)],.0062,rot,50,8) for x in(-.060,.060)]; [h.ring(t,.024,.004,TUCH,.012) for t in(.60,.615,.45,.13,.145)]; h.quer(-.10,-.045,.034,.030,DUNKEL,20); h.ring(-.0,.02,.003,TUCH,.012)
@waffe('harpune')
def harpune2(h):
    h.alt('harpune',(.86,.92,1.0),.72); P=h.netz('harpune')[0]; t=(P-h.o)@h.a; u=(P-h.o)@h.u; e=t.max(); m=float(np.median(u[t>e-.25])); 
    for i in range(6): x=e-.50+i*.085; h.rund(x,x+.034,.050,KUPFER,m,0,26); h.ring(x+.017,.0505,.0042,CY,m)
    [h.box(e-.22,m+q*.062,0,.60,.010,.026,GRAPHIT,.004,8) for q in(-1,1)]; h.rund(e-.02,e+.10,.034,GRAPHIT,m,0,24,.028); h.ring(e+.098,.024,.005,CY,m); h.rund(e-.66,e-.50,.028,GRAPHIT,m+.085,0,20); h.rund(e-.505,e-.495,.024,glas('#1a3f52'),m+.085,0,20)
# ===== Pistolen ============================================================================
@waffe('pistole')
def zuender(h):
    _griffstueck(h,GUMMI,0,.3,.105,.028); h.box(.045,.010,0,.115,.036,.032,lack('#8e2a20','#55524e',.42,.7,.4,4),.008,8); h.rund(-.10,.055,.024,PET,.048,0,22); h.rund(-.115,-.095,.012,MESSING,.048); h.rohr([(.055,.048),(.085,.052),(.10,.03),(.10,.012)],.005,MESSING,30)
    h.rund(.10,.215,.0095,MESSING,.010); h.rund(.205,.255,.0165,STAHL,.010,0,18,.0125); h.ring(.255,.0105,.0035,OR,.010); h.quer(.06,.030,.040,.009,MESSING,12); h.box(-.015,.048,0,.030,.052,.052,DUNKEL,.004,7)
@waffe('pistole')
def pistole2(h):
    h.alt('pistole',(1.0,.86,.78),.74); P=h.netz('pistole')[0]; t=(P-h.o)@h.a; u=(P-h.o)@h.u; e=t.max(); m=float(np.median(u[t>e-.06])); h.rund(e-.12,e+.06,.027,GRAPHIT,m,0,20); [h.ring(e-.10+i*.026,.0285,.0040,glut('#ff5a10')) if 0 else h.ring(e-.10+i*.026,.0285,.0040,glut('#ff5a10'),m) for i in range(6)]
    h.rund(e+.055,e+.085,.022,STAHL,m,0,20,.030); h.rund(e+.080,e+.086,.024,glut('#ff7a20'),m,0,20); h.rund(e-.25,e-.13,.020,glas('#4a1a08'),m+.040,0,20); h.rund(e-.235,e-.145,.0215,glut('#e04808'),m+.040,0,20)
# ===== Wurfsachen (nur fuer die Bilder) ======================================================
@waffe('klinge')
def rauchdose(h):
    h.rund(-.075,.075,.036,PET,n=34); [h.ring(t,.0362,.0032,STAHL) for t in(-.073,.073)]; h.rund(-.02,.025,.0368,WEISS,n=34); h.rund(.074,.090,.016,DUNKEL); h.rohr([(.088,.0),(.100,.022),(.075,.046),(.03,.048)],.0042,STAHL,30); wulst(h.T,h.p(.104,-.026,0),h.e,.017,.0026,MESSING,h.k,28,6); [h.rund(.0745,.079,.005,SCHWARZ,.024*np.cos(w),.024*np.sin(w),10) for w in np.arange(6)*pi/3]
@waffe('klinge')
def brandflasche(h):
    dreh(h.T,h.p(-.10),h.a,[(0,0),(.034,0),(.038,.006),(.038,.110),(.034,.130),(.016,.158),(.0135,.170),(.0135,.200),(.0155,.202),(.0155,.212),(0,.212)],lack('#4b6b3a','#39502c',.16,.0,.2,21),h.k,34); h.rund(-.055,-.005,.0386,WEISS,n=34)
    h.rohr([(.10,0),(.125,.004),(.15,.016),(.165,.034),(.155,.052)],.0095,TUCH,30,9); h.rohr([(.155,.052),(.175,.056),(.20,.050)],.007,glut('#ff7a20'),16,8); h.ring(.075,.015,.003,DUNKEL)
@waffe('klinge')
def schockkugel(h):
    dreh(h.T,h.p(0),h.a,[(.0455*np.sin(w),-.0455*np.cos(w)) for w in np.linspace(.001,pi-.001,24)],GRAPHIT,h.k,38); h.ring(0,.0445,.0040,CY,n=44); [wulst(h.T,h.p(q*.026),h.a,.0378,.0040,STAHL,h.k,40,7) for q in(-1,1)]
    for w in np.arange(6)*pi/3: h.box(0,.046*np.cos(w),.046*np.sin(w),.052,.010,.010,STAHL,.003,5)
    h.rund(.040,.056,.012,KUPFER); h.rund(-.056,-.040,.012,KUPFER); h.ring(.052,.012,.0024,CY)
@waffe('klinge')
def nagelbombe(h):
    h.rund(-.055,.055,.040,metall('#a0a4a6',.3,.4,2),n=36); [h.ring(t,.0402,.0032,STAHL,n=40) for t in(-.053,-.02,.0,.02,.053)]; rng=np.random.default_rng(3); h.rund(-.034,.034,.0412,lack('#b03a26','#7a6a58',.6,.7,.5,4),n=36)
    for i in range(26): w=rng.uniform(0,2*pi); t=rng.uniform(-.045,.045); c,s_=np.cos(w),np.sin(w); d=nm(h.u*c+h.e*s_+h.a*rng.uniform(-.3,.3)); q=h.p(t,.034*c,.034*s_); dreh(h.T,q,d,[(0,.034),(.0008,.030),(.0021,.022),(.0021,0)],STAHL,h.k,6)
    h.rund(.054,.066,.014,DUNKEL); h.rohr([(.062,0),(.080,.006),(.092,.022),(.088,.040)],.0030,KUPFER,24,6); h.rohr([(.0885,.038),(.086,.046),(.090,.052)],.0042,OR,10,6)
@waffe('klinge')
def fangnetz(h):
    m=stoff('#7f7358',0,.5,30,.9,'#544a36'); rng=np.random.default_rng(5)
    for i in range(20): a1,a2=rng.uniform(0,2*pi),rng.uniform(-.9,.9); ax=nm(v(np.cos(a1),np.sin(a1),a2*.9)); ax=h.F@ax; wulst(h.T,h.p(rng.uniform(-.012,.012),rng.uniform(-.012,.012),rng.uniform(-.01,.01)),ax,.052+rng.uniform(-.008,.006),.0032,m,h.k,40,6,(1.1,.86))
    for i in range(9): w=i*2*pi/9; q=h.p(-.045+.012*np.sin(i*3),.062*np.cos(w),.055*np.sin(w)); dreh(h.T,q,h.a,[(0,.012),(.007,.010),(.010,0),(.007,-.010),(0,-.012)],DUNKEL,h.k,12)
    wulst(h.T,h.p(.055),h.u,.024,.0045,ROT,h.k,30,7)
if __name__=='__main__':
    a=sys.argv[1:]; gs=a[0] if a else 'mw'; nur=a[1:] or list(B2)
    for g in gs:
        L=Leib(g)
        for n in nur:
            if g=='w' and n in('rauchdose','brandflasche','schockkugel','nagelbombe','fangnetz'): continue
            T=Teil(L); f,gr_=B2[n]; f(Hand(L,T,gr_)); print(g,n,*T.speichere('w_'+n),flush=True)
