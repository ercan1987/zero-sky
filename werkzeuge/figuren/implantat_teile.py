"""Implantate, nur fuer die Bilder in der Tasche. python3 implantat_teile.py [Teil...] -> w_i_<id>, dann tracht_import und kleider.tscn -- waffensymbole i"""
from waffen_teile import *
B3={}
def imp(f): B3[f.__name__]=f; return f
FLEISCH=lack('#8a4a3c','#6a3028',.25,.0,.5,7); GOLD=metall('#c79a4a',.25,.15,4); PLATTE=lack('#263a34','#1b2723',.45,.1,.4,8); GRUEN=glut('#5dff9a'); ROT_=glut('#ff3a30'); BLAU=glut('#4aa0ff')
def kugel(h,t,u,e,r,mat,n=30,hoehe=1.): dreh(h.T,h.p(t,u,e),h.a,[(r*np.sin(w),-r*hoehe*np.cos(w)) for w in np.linspace(.001,pi-.001,18)],mat,h.k,n)
def stifte(h,l,mat,u0,u1,e,r=.0022,lang=.03): [h.rohr([(t,u0,e),(t,u1,e)],r,mat,6,6) for t in l]
def wende(h): h.u,h.e=-h.u,-h.e; h.F=np.stack([h.u,h.e,h.a],1) # die Oberseite zur Kamera
def chip(h,licht,gross=1.):
    wende(h)
    b=.052*gross; h.box(0,0,0,2*b,.012,1.5*b,PLATTE,.003,8); h.box(0,.010,0,.050,.010,.044,SCHWARZ,.003,7); h.box(0,.0165,0,.026,.004,.020,licht,.0015,5)
    for e in np.linspace(-.030,.030,7): h.rohr([(b-.002,.002,e),(b+.022,.0,e)],.0024,GOLD,6,6); h.rohr([(-b+.002,.002,e),(-b-.022,.0,e)],.0024,GOLD,6,6)
    for q in(-1,1): h.rund(-.036,-.026,.006,KUPFER,.012,q*.028,12); h.box(.036,.010,q*.028,.012,.008,.008,KUPFER,.001,4)
def auge(h,licht,schale):
    kugel(h,0,0,0,.040,WEISS); h.rund(.028,.043,.026,schale,n=30); h.ring(.043,.0225,.004,STAHL,n=30); h.rund(.034,.0445,.019,SCHWARZ,n=26); h.rund(.040,.0465,.011,licht,n=22); h.ring(.046,.0145,.0014,licht,n=26)
    h.rohr([(-.036,0,0),(-.060,.006,.002),(-.080,.024,0),(-.105,.018,.006)],.0062,FLEISCH,30,9); [h.rohr([(-.034,.008*np.cos(w),.008*np.sin(w)),(-.065,.016*np.cos(w)+.006,.016*np.sin(w)),(-.110,.022*np.cos(w)+.018,.020*np.sin(w))],.0022,m,30,6) for w,m in((.4,CY),(2.5,KUPFER),(4.4,SCHWARZ))]
def pumpe(h,koerper,licht,rohre=3,r=.036):
    kugel(h,0,0,0,r,koerper,34,1.25); h.ring(0,r*1.01,.005,STAHL,n=34); [h.ring(t,r*.83,.0035,DUNKEL,n=30) for t in(-.026,.026)]; h.rund(-.012,.012,.011,DUNKEL,r-.002); h.box(0,r*.98,0,.020,.012,.020,licht,.003,6)
    for i in range(rohre): w=i*2*pi/rohre+.5; h.rohr([(.034,.012*np.cos(w),.012*np.sin(w)),(.062,.018*np.cos(w),.018*np.sin(w)),(.082,.040*np.cos(w),.036*np.sin(w))],.0085,FLEISCH if i%2==0 else GUMMI,26,10); h.ring(.066,.010,.0025,STAHL,.022*np.cos(w),.022*np.sin(w),18)
    h.rohr([(-.036,0,0),(-.060,.010,0),(-.075,.034,.006)],.0095,FLEISCH,26,10)
def platte(h,mat,licht,n_=3):
    for i in range(n_):
        for j in range(3): h.box(-.044+i*.044,.006*(1-abs(j-1))-.003*abs(i-1),-.040+j*.040,.041,.008,.037,mat,.003,7,lambda x:np.stack([x[...,0],x[...,1],x[...,2]],-1))
    for i in range(n_-1): h.rohr([(-.022+i*.044,.004,-.058),(-.022+i*.044,.010,0),(-.022+i*.044,.004,.058)],.0022,licht,30,6)
    [h.rund(t-.002,t+.004,.004,STAHL,-.002,e,8) for t in(-.060,.060) for e in(-.05,.05)]
def gelenk(h,licht,mat,lang=.07):
    h.quer(0,0,.052,.026,GRAPHIT,28); h.quer(0,0,.058,.014,licht,22); h.quer(0,0,.062,.007,STAHL,14); h.box(.052,.0,.0,.034,lang,.030,mat,.008,8); h.box(-.046,.016,0,.030,.060,.026,mat,.008,8)
    [h.rohr([(.080,.018,q),(.030,.032,q),(-.030,.034,q),(-.070,.030,q)],.0042,STAHL,30,8) for q in(-.012,.012)]; h.rund(.084,.104,.011,FLEISCH); h.rund(-.092,-.072,.010,FLEISCH,.018)
@imp
def windleser(h): auge(h,GELBG,GELB)
@imp
def kaltauge(h): auge(h,BLAU,SCHNEIDE)
@imp
def traumauge(h): auge(h,MA,PET)
@imp
def salzhaut(h): platte(h,WEISS,GUMMI)
@imp
def spiegelhaut(h): platte(h,metall('#e4ebf0',.05,.0,2),CY)
@imp
def schattenhaut(h): platte(h,lack('#15181d','#0c0e11',.7,.1,.2,3),MA)
@imp
def feinmech(h): chip(h,CY)
@imp
def taktgefuehl(h):
    chip(h,GELBG,.8); [h.rohr([((.030+q*.013)*np.cos(w),.022,(.030+q*.013)*np.sin(w)) for w in np.linspace(-.9,.9,7)],.0032,GELBG,24,7) for q in range(3)]
@imp
def zweitstimme(h):
    chip(h,MA,.8); h.quer(0,.036,.030,.020,GRAPHIT,24); h.quer(0,.036,.034,.014,MA,20); h.rohr([(.030,.012,0),(.036,.040,.010),(.010,.060,.012)],.0025,KUPFER,20,6)
@imp
def wache(h):
    chip(h,ROT_,.7); wende(h); [h.rohr([(q*.030,.012,0),(q*.050,.040,.006),(q*.030,.066,0),(0,.076,0)],.0045,KUPFER,26,8) for q in(-1,1)]; h.rund(-.008,.008,.014,GRAPHIT,.078,0,20); h.ring(0,.0145,.003,ROT_,.078)
@imp
def zaeh(h): pumpe(h,FLEISCH,ROT_,3)
@imp
def adrenalin(h):
    pumpe(h,GELB,OR,2,.030); h.rund(-.030,.030,.013,GLAS,.048,0,20); h.rund(-.024,.012,.0136,GELBG,.048,0,20); [h.ring(t,.0136,.003,STAHL,.048) for t in(-.030,.030)]
@imp
def nanoblut(h):
    h.rund(-.055,.045,.026,glas('#1d5c58'),n=30); h.rund(-.050,.022,.0268,glut('#28c7b0'),n=30); [h.ring(t,.0272,.005,STAHL,n=30) for t in(-.056,.046)]; h.rund(.045,.066,.014,GRAPHIT); h.rohr([(.064,0),(.085,.012),(.080,.040),(.050,.050)],.0045,GUMMI,30,8); [kugel(h,-.035+i*.012,.0268*np.cos(i*1.7),.0268*np.sin(i*1.7),.0035,WEISS,10) for i in range(6)]
@imp
def eisenlunge(h):
    for q in(-1,1): kugel(h,-.012,0,q*.032,.030,lack('#4a5157','#7a4a30',.6,.5,.5,5+q),26,1.55); [h.ring(-.012+t,.0285-abs(t)*.25,.003,STAHL,0,q*.032,26) for t in(-.022,0,.022)]; h.rohr([(.050,0,0),(.040,0,q*.012),(.024,0,q*.026)],.0085,GUMMI,20,9); h.box(-.012,.030,q*.032,.018,.004,.010,GRUEN,.001,4)
    h.rund(.046,.095,.0095,STAHL); [h.ring(.054+i*.010,.0098,.0022,DUNKEL) for i in range(4)]
@imp
def seebeine(h):
    h.box(0,0,0,.150,.012,.058,GUMMI,.006,9,lambda x:np.stack([x[...,0]*(1-.25*x[...,2]**2),x[...,1],x[...,2]],-1)); [h.rund(t,t+.018,.0,STAHL) if 0 else dreh(h.T,h.p(t,-.006,0),-h.u,[(0,.010),(.016,.010),(.019,.006),(.019,0)],m,h.k,22) for t,m in((-.048,KUPFER),(0,KUPFER),(.048,KUPFER))]; [dreh(h.T,h.p(t,.007,0),h.u,[(.012,0),(.012,.004),(0,.005)],CY,h.k,18) for t in(-.048,0,.048)]; h.rohr([(-.05,.012,.02),(0,.022,.026),(.05,.012,.02)],.003,SCHWARZ,24,6)
@imp
def kielholer(h): gelenk(h,CY,GRAPHIT,.045); [h.rohr([(.066+i*.012,-.020,-.012),(.074+i*.012,-.032,0),(.066+i*.012,-.020,.012)],.0024,CY,14,6) for i in range(3)]
@imp
def hydraulik(h):
    gelenk(h,OR,lack('#a3701e','#4a4a4a',.45,.9,.6,3),.066); h.rund(-.060,.020,.013,GRAPHIT,-.040,0,20); h.rund(.018,.082,.0070,SCHNEIDE,-.040,0,14); [h.ring(t,.0135,.003,OR,-.040) for t in(-.052,.014)]
@imp
def klettfinger(h):
    for i,(e,l) in enumerate(((-.036,.050),(-.012,.064),(.012,.060),(.036,.044))):
        z=-.045
        for k in range(3): d=l*(.52,.40,.34)[k]; h.box(z+d/2,0,e,.018-.002*k,d*.92,.017-.002*k,GRAPHIT if k<2 else PET,.005,7); h.quer(z,0+0*e,.0,.0,STAHL) if 0 else None; z+=d
        [h.box(-.02+j*.012,-.010,e,.004,.005,.013,GRUEN,.001,4) for j in range(3)]
    h.box(-.062,0,0,.024,.036,.096,DUNKEL,.007,8); h.rohr([(-.078,0,.02),(-.10,.010,.01),(-.12,.0,.02)],.005,FLEISCH,20,8)
@imp
def ballast(h):
    h.rund(-.075,.075,.016,WEISS,n=22,r1=.016); [kugel(h,q*.080,s_*.012,0,.021,WEISS,22,.9) for q in(-1,1) for s_ in(-1,1)]; [h.ring(t,.0165,.0055,DUNKEL,n=24) for t in(-.045,-.015,.015,.045)]; h.box(0,.018,0,.012,.080,.014,STAHL,.003,7); [h.rund(t-.003,t+.003,.004,MESSING,.026,0,8) for t in(-.03,.03)]
@imp
def totmann(h):
    wende(h)
    h.box(0,0,0,.076,.024,.060,GELB,.007,9); h.rund(-.001,.001,.0,ROT) if 0 else dreh(h.T,h.p(.006,.012,0),h.u,[(.021,0),(.021,.006),(.018,.007),(.018,.016),(.015,.020),(0,.021)],ROT,h.k,28); dreh(h.T,h.p(.006,.013,0),h.u,[(.026,0),(.026,.003),(.021,.003)],STAHL,h.k,28); h.box(-.028,.013,0,.004,.010,.040,ROT_,.001,4)
    [h.rohr([(.036,0,q*.016),(.060,.008,q*.022),(.085,.0,q*.010)],.0035,m,22,7) for q,m in((-1,SCHWARZ),(0,KUPFER),(1,CY))]
@imp
def marktader(h):
    h.rohr([(-.085,-.010,0),(-.045,.012,.008),(0,0,0),(.045,-.012,-.008),(.085,.010,0)],.013,FLEISCH,50,14); [h.ring(t,.0155,.005,GOLD,u,e,24) for t,u,e in((-.048,.011,.008),(0,0,0),(.048,-.011,-.008))]; h.box(0,.020,0,.018,.046,.032,GRAPHIT,.004,8); h.box(0,.030,0,.003,.034,.022,GRUEN,.001,5); h.rohr([(-.02,.024,.014),(-.05,.036,.016),(-.075,.020,.006)],.0028,GOLD,24,6)
if __name__=='__main__':
    L=Leib('m')
    for n in sys.argv[1:] or list(B3): T=Teil(L); B3[n](Hand(L,T,'klinge')); print(n,*T.speichere('w_i_'+n),flush=True)
