"""Die 28 Stuecke aus skripte/tracht.gd. python3 ruestung_teile.py [m|w|mw] [Teil...]"""
from ruestung import *
SCHWARZ=stoff('#1c1f23',420,.35); GUMMI=lack('#23272a','#3b3f42',.62,.3,.4,7); LEDER=stoff('#4a3524',0,.5,8,.7,'#2e2017'); KER=lack('#c9c3b4','#5d5b57',.34,.7,.45,1); GRAPHIT=lack('#33383d','#7b7d7f',.42,.7,.35,2); STAHL=metall('#8b9096',.36,.22); DUNKEL=metall('#474c52',.42,.25,5); MESSING=metall('#a9803c',.32,.18,6); KUPFER=metall('#b0643a',.34,.12,9); GELB=lack('#c08a22','#4c4c4c',.45,.8,.55,3); ROT=lack('#8e2a20','#55524e',.42,.7,.4,4)
CY,MA,OR,GR,RT=glut('#0f93b0'),glut('#ff2e88'),glut('#b8420a'),glut('#2f9a48'),glut('#c01408')
class Huellen:
    def __init__(s,L):
        J=L.J; s.L=L; z0=J['root'][2]; s.z0=z0; nk=J['neck01']; s.hals=nk[2]-z0; r=L.wahl('spine','breast','pelvis','root','clavicle','shoulder')&(L.P[:,2]<nk[2]-.015)
        s.zk=J['spine01'][2]-z0-.01; s.rumpf=Rohr(L,(0,.015,z0),(0,.015,nk[2]),(0,-1,0),r,-.14,s.zk+.17*pi/2,72,120,(s.zk,.17),.004,3.0)
        s.oben=s.zk+.17*1.02                                  # Hoehe des Halsausschnitts
        b=L.wahl('spine','pelvis','root','upperleg'); s.rock=Rohr(L,(0,.015,z0),(0,.015,nk[2]),(0,-1,0),b,-.46,.30,70,120,None,.012,5.)
        zc=J['head'][2]+.045; s.kz=zc; ko=np.zeros(len(L.P),bool); ko[-len(L.kopfhaut):]=True; ko&=L.P[:,2]>J['neck03'][2]; s.kopf=Rohr(L,(0,-.045,zc),(0,-.045,zc+1),(0,-1,0),ko,-.13,.12*pi/2,60,120,(0.,.12),.004,1.6)
        s.kopf.H=np.maximum(s.kopf.H,.085)
        s.arm,s.unter,s.schenkel,s.bein,s.fuss={}, {}, {}, {}, {}
        for S,q in(('L',1),('R',-1)):
            f=lambda n:J[f'{n}.{S}']; hier=L.P[:,0]*q>0
            s.arm[S]=Rohr(L,f('upperarm01'),f('lowerarm01'),(q,-.1,.8),L.wahl('upperarm','shoulder')&hier,-.06,np.linalg.norm(f('lowerarm01')-f('upperarm01'))+.02,40,72,weit=.12)
            s.unter[S]=Rohr(L,f('lowerarm01'),f('wrist'),(q*.75,-.15,.9),L.wahl('lowerarm')&hier,-.03,np.linalg.norm(f('wrist')-f('lowerarm01'))+.03,40,72,weit=.10)
            s.schenkel[S]=Rohr(L,f('upperleg01'),f('lowerleg01'),(.35*q,-1,0),L.wahl('upperleg')&hier,.05,np.linalg.norm(f('lowerleg01')-f('upperleg01'))+.04,50,72,weit=.118)
            s.bein[S]=Rohr(L,f('lowerleg01'),f('foot'),(.15*q,-1,0),L.wahl('lowerleg','upperleg02')&hier&(L.P[:,2]>f('foot')[2]+.02),-.09,np.linalg.norm(f('foot')-f('lowerleg01'))+.0,50,72,weit=.115)
            fu=f('foot'); ze=J[f'toe2-1.{S}']; ri=ze-fu; ri[2]=0; ri/=np.linalg.norm(ri); m=v(fu[0],fu[1],0)+ri*0; m[2]=fu[2]-.035; s.fuss[S]=Rohr(L,m-ri*.075,m+ri*.22,(0,0,1),L.wahl('foot','toe')&hier&(L.P[:,2]<fu[2]+.05),-.02,.225+.075*pi/2,50,64,(.225,.075),.003,1.6)
B={}
def gleich(H):
    """links und rechts dieselbe Huelle: Der Anzug hat links eine Tasche am Knie, die sonst jede Schiene verbeult"""
    for d in(H.arm,H.unter,H.schenkel,H.bein):
        n=d['L'].na; j=(n-np.arange(n))%n; a,b=d['L'].H,d['R'].H; m=np.minimum(a,b[:,j]); d['L'].H=m; d['R'].H=m[:,j]
def teil(f): B[f.__name__]=f; return f
beide=lambda f:[f(S,q) for S,q in(('L',1),('R',-1))]
# ===== Kopf =====
def _kapuze(T,H,m1,kante,futter,glueh=None):
    K=H.kopf; fa=lambda s,q,t,a:.006*np.sin(a*9+t*30)*np.clip(1-(t+.02)/.12,0,1)+.022*st(.5,1,abs(a)/pi)*st(.16,-.02,t)+.010*np.exp(-((abs(a)-1.05)/.16)**2)
    auf=lambda s:gr(72)+gr(18)*np.sin(np.clip(s,0,1)*pi*.9)-gr(60)*st(.62,1.0,s)
    flicken(T,K,-.115,.12*pi/2-.002,lambda s:auf(s),lambda s:2*pi-auf(s),m1,.016,.010,.012,.05,46,90,fa,'head')
    Z_=H.rumpf; flicken(T,Z_,H.zk+.045,H.oben+.030,-pi,pi,m1,.012,.010,.012,0,16,96,lambda s,q,t,a:.007*np.sin(a*11+2)+.012*s) # Schulterkragen
    s=np.linspace(0,.93,26); weg=[(-.115+(.12*pi/2+.113)*x,float(auf(np.array(x)))) for x in s]; P=[K.ort(np.array([t]),np.array([a]),.028)[0] for t,a in weg]; Q=[K.ort(np.array([t]),np.array([-a]),.028)[0] for t,a in weg]
    rohr(T,P+Q[::-1],.0065,kante,'head',8,90)
    if glueh: rohr(T,[p+v(0,-.004,.002) for p in P+Q[::-1]],.0028,glueh,'head',6,90)
@teil
def kapuze(T,H):
    def m(p,k,uv=None):
        C,r,me=stoff('#4b4f4a',0,.4,3,.9,'#34373a')(p,k); a=np.sin(p[:,2]*260+np.sin(p[:,0]*150)*1.2); C=C*(.72+.42*(a>0))[:,None]; o=(fbm(p,26,11)>.63)[:,None]; C=np.where(o,hx('#a8622a')*.8,C); o=(fbm(p,26,31)>.66)[:,None]; return np.where(o,hx('#2f7f8c')*.8,C),r,me
    _kapuze(T,H,m,LEDER,None)
@teil
def geisterkapuze(T,H): _kapuze(T,H,stoff('#17191e',300,.12,6,.7,'#0f1116'),DUNKEL,None,CY)
@teil
def helm(T,H):
    K=H.kopf; o=.12*pi/2-.002
    def streif(c,uv,p): return np.where((abs(p[:,0])<.011)[:,None],hx('#a33422')*.85,c)
    dome=lack('#c9c3b4','#5d5b57',.34,.8,.45,1,streif=streif); flicken(T,K,.030,o,-pi,pi,dome,.022,.014,.014,0,30,84,lambda s,q,t,a:.006*np.exp(-((t-.05)/.012)**2)+.004*(abs(np.sin(a))<.12),'head')
    flicken(T,K,-.085,.034,gr(68),2*pi-gr(68),KER,.018,.012,.012,.30,24,60,None,'head'); flicken(T,K,.018,.042,-gr(74),gr(74),GRAPHIT,.034,.014,.007,.4,8,40,None,'head')
    for q in(-1,1): flicken(T,K,-.055,.030,q*gr(98)-gr(17),q*gr(98)+gr(17),GRAPHIT,.028,.012,.008,.6,14,14,None,'head'); p=K.ort(v(-.012),v(q*gr(98)),.040)[0]; dreh(T,p,(q,0,0),[(0,.008),(.012,.008),(.014,.004),(.014,-.006)],STAHL,'head',16)
    band(T,K,[(-.02,-gr(70)),(-.090,-gr(48)),(-.118,-gr(10)),(-.118,gr(10)),(-.090,gr(48)),(-.02,gr(70))],.016,LEDER,.004,.003,60,5,'head')
@teil
def exohelm(T,H):
    K=H.kopf; o=.12*pi/2-.002; dk=lack('#b98720','#454545',.42,.9,.5,3)
    flicken(T,K,.034,o,-pi,pi,dk,.034,.016,.014,0,28,84,lambda s,q,t,a:.010*np.exp(-(np.sin(a)/.20)**2)*(np.cos(a)>-9)+.004*np.round(np.sin(a*4)),'head')
    flicken(T,K,-.115,.036,-pi,pi,GRAPHIT,.026,.014,.012,0,30,84,lambda s,q,t,a:.020*np.exp(-(a/.42)**2)*st(-.02,-.07,t),'head')
    flicken(T,K,-.002,.026,-gr(78),gr(78),OR,.044,.004,.004,.5,8,50,None,'head'); flicken(T,K,.024,.044,-gr(88),gr(88),dk,.044,.016,.007,.4,8,50,None,'head'); flicken(T,K,-.024,-.002,-gr(82),gr(82),dk,.040,.014,.007,.4,8,50,None,'head')
    for i in range(3): flicken(T,K,-.100+i*.022,-.088+i*.022,-gr(26),gr(26),DUNKEL,.052,.010,.004,.5,6,20,None,'head')
    for q in(-1,1): p=K.ort(v(-.062),v(q*gr(62)),.030)[0]; d=nm(v(q*.8,-.55,-.1)); dreh(T,p,d,[(0,.030),(.020,.030),(.026,.024),(.026,.004),(.022,0),(.022,-.02)],STAHL,'head',22); dreh(T,p+d*.0305,d,[(0,.001),(.014,.001),(.015,-.002)],OR,'head',16)
@teil
def kupferhelm(T,H):
    c=v(0,-.030,H.kz+.012); r=.176; a=np.linspace(-.92,pi/2,26); dreh(T,c,(0,0,1),[(0,r)]+[(r*np.cos(x),r*np.sin(x)) for x in a[::-1]],KUPFER,'head',64); zk=c[2]-r*np.sin(.92)
    dreh(T,v(0,-.030,zk),(0,0,1),[(.106,.022),(.128,.018),(.134,.004),(.134,-.010),(.150,-.016),(.152,-.034),(.120,-.040)],MESSING,'head',56); bolzen(T,[v(.143*np.cos(x),-.030+.143*np.sin(x),zk-.018) for x in np.linspace(0,2*pi,12,endpoint=False)],[(0,0,1)]*12,.008,.008,STAHL,'head')
    for d,R_ in((v(0,-1,.02),.074),(v(1,-.34,.05),.050),(v(-1,-.34,.05),.050),(v(0,-.55,.86),.044)):
        d=nm(d); m=c+d*np.sqrt(r*r-R_*R_*.8); ml=np.sqrt(r*r-R_*R_*.8); dreh(T,m,d,[(x,np.sqrt(r*r-x*x)-ml+.004) for x in np.linspace(0,R_*.96,8)],glas('#0b2329'),'head',36); wulst(T,m,d,R_,.012,MESSING,'head',48,10); bolzen(T,[m+rahmen(d)@v(np.cos(x)*R_,np.sin(x)*R_,.010) for x in np.linspace(0,2*pi,8,endpoint=False)],[d]*8,.005,.006,STAHL,'head')
        F=rahmen(d); 
        for i in(-1,1): rohr(T,[m+F@v(i*R_*.34,y*R_*.9,.016+(1-y*y)*(r-ml)) for y in(-1,0,1)],.0042,MESSING,'head',7,8)
    p=c+nm(v(.75,.62,.35))*r; dreh(T,p,nm(v(.75,.62,.35)),[(0,.036),(.016,.034),(.018,.022),(.012,.018),(.012,-.01)],MESSING,'head',18); rohr(T,[c+nm(v(-.35,.95,.1))*(r-.005),c+v(-.09,.24,-.06),c+v(-.10,.21,-.24)],.015,GUMMI,'head',10,30)
# ===== Gesicht =====
@teil
def maske(T,H):
    K=H.kopf; m=lack('#2c3134','#54585a',.6,.4,.35,5); flicken(T,K,-.100,-.020,-gr(47),gr(47),m,.006,.016,.016,.75,26,34,lambda s,q,t,a:.020*np.exp(-(a/.34)**2),'head')
    p=K.ort(v(-.062),v(0.),.036)[0]; dreh(T,p,(0,-1,-.15),[(0,.012),(.013,.012),(.016,.008),(.016,-.012)],STAHL,'head',20)
    for q in(-1,1):
        p=K.ort(v(-.072),v(q*gr(38)),.020)[0]; d=nm(v(q*.78,-.60,-.22)); dreh(T,p,d,[(0,.034),(.017,.034),(.0215,.030),(.0215,.020),(.0195,.018),(.0215,.016),(.0215,.002),(.016,0),(.016,-.02)],lack('#7c8a84','#4c4f50',.5,.6,.5,6),'head',26); dreh(T,p+d*.0345,d,[(0,.0005),(.011,.0005),(.012,-.001)],hx_('#a33422'),'head',18)
        band(T,K,[(-.050,q*gr(44)),(-.030,q*gr(85)),(-.020,q*gr(130)),(-.018,q*gr(180))],.011,SCHWARZ,.004,.003,50,5,'head')
def hx_(f): return lack(f,'#555555',.5,.2,.2,2)
@teil
def zielvisier(T,H):
    K=H.kopf; flicken(T,K,-.024,.022,-gr(66),gr(66),glut('#b04a08'),.020,.006,.005,.5,14,50,lambda s,q,t,a:.006*np.cos(a*1.3),'head'); flicken(T,K,.014,.032,-gr(76),gr(76),GRAPHIT,.018,.016,.006,.5,8,46,None,'head'); flicken(T,K,-.032,-.020,-gr(66),gr(66),GRAPHIT,.018,.012,.005,.6,7,46,None,'head')
    for q in(-1,1): p=K.ort(v(.002),v(q*gr(82)),.016)[0]; kasten(T,p,(.022,.060,.040),GRAPHIT,'head',np.eye(3),.006); band(T,K,[(.004,q*gr(88)),(.010,q*gr(130)),(.012,q*gr(180))],.016,SCHWARZ,.004,.004,40,5,'head')
    p=K.ort(v(.020),v(gr(84)),.030)[0]; dreh(T,p,(0,-1,0),[(0,.036),(.009,.036),(.010,.030),(.010,-.03)],STAHL,'head',16); dreh(T,p+v(0,-.0365,0),(0,-1,0),[(0,.0005),(.007,.0005)],RT,'head',14)
@teil
def nachtauge(T,H):
    K=H.kopf; flicken(T,K,-.026,.026,-gr(58),gr(58),lack('#24282b','#5b5f61',.55,.5,.3,7),.012,.014,.012,.6,16,40,None,'head')
    for x,z,r in((-.033,.002,.020),(.033,.002,.020),(0,.040,.014)):
        p=v(x,H.kopf.ort(v(z),v(x*8),.0)[0][1]-.012,H.kz+z); d=nm(v(x*2.2,-1,z*1.5)); dreh(T,p,d,[(0,.030),(r*.8,.030),(r*.82,.034),(r,.034),(r,.018),(r*.88,.016),(r*.88,-.02)],DUNKEL,'head',26); dreh(T,p+d*.0302,d,[(0,.004),(r*.5,.003),(r*.80,0)],GR,'head',22)
    for q in(-1,1): band(T,K,[(.0,q*gr(55)),(.004,q*gr(95)),(.010,q*gr(140)),(.012,q*gr(180))],.020,LEDER,.004,.004,46,5,'head')
# ===== Koerper =====
def weste(T,H,m,unten=.004,dick=.006,t0=.03,ausschnitt=.0,seite=1.):
    """Stoffweste mit Armloechern: vorn und hinten je eine Bahn, an den Seiten verbunden"""
    ob=H.oben; arm=lambda s:gr(90)-gr(30)*st(.45,.95,s)*seite
    for c in(0,pi): flicken(T,H.rumpf,t0,(lambda q:ob+.034-(.055 if c==0 else -.012)*np.exp(-((q-.5)/.22)**2)),lambda s,c=c:c-arm(s),lambda s,c=c:c+arm(s),m,unten+(.010 if c else 0),dick,.010,.10,44,56,lambda s,q,t,a:.003*np.sin(t*60+np.sin(a*5)*2)*(1-s))
def aermel(T,H,m,unten=.006,dick=.006,bis=None,von=-.062,falten=.004):
    def f(S,q): A=H.arm[S]; flicken(T,A,von,(A.l+.01 if bis is None else bis),-pi,pi,m,unten,dick,.010,0,34,44,lambda s,q_,t,a:falten*2.6*(fbm(np.stack([np.cos(a)*1.4,np.sin(a)*1.4,t*34+np.sin(a)*1.1],-1),1.,5,3)-.5)*(1+1.2*np.exp(-((s-.96)/.16)**2)))
    beide(f)
def pauldron(T,H,m,dick=.018,unten=.016,t1=.115,w=95,rand=None):
    def f(S,q):
        A=H.arm[S]; flicken(T,A,-.075,t1,-gr(w),gr(w),m,unten,dick,.016,.55,26,40,lambda s,q_,t,a:.010*np.cos(a)*(1-s),f'upperarm01.{S}')
        if rand: flicken(T,A,t1-.022,t1+.012,-gr(w*.85),gr(w*.85),rand,unten-.004,dick*.8,.008,.5,10,36,None,f'upperarm01.{S}')
    beide(f)
@teil
def oelzeug(T,H):
    def streif(c,uv,p): return c
    def m(p,k,uv=None):
        C,r,me=stoff('#c4581a',0,.55,3,.55,'#9c4212')(p,k); z=p[:,2]; b=(abs(z-(H.z0+.135))<.017)|(abs(z-(H.z0+.255))<.014); C=np.where(b[:,None],hx('#c9ccb8')*(.8+.3*fbm(p,80,4))[:,None],C); vorn=(abs(p[:,0])<.006)&(p[:,1]<0); return np.where(vorn[:,None],hx('#22201d'),C),np.where(b,.3,r),me
    J_=H; ob=H.oben; arm=lambda s:gr(99)-gr(6)*st(.7,.98,s)
    for c in(0,pi): flicken(T,H.rumpf,-.105,ob+.030,lambda s,c=c:c-arm(s),lambda s,c=c:c+arm(s),m,.012,.010,.006,.0,60,64,lambda s,q,t,a:.022*(fbm(np.stack([a*2.2,0*a+c,t*17+np.sin(a*2)],-1),1.,3,4)-.5)*(1-s*.5)+.010*(1-s)**2)
    aermel(T,H,m,.010,.008,falten=.006); beide(lambda S,q:flicken(T,H.unter[S],-.02,H.unter[S].l*.80,-pi,pi,m,.008,.009,.012,0,30,40,lambda s,q_,t,a:.016*(fbm(np.stack([np.cos(a)*1.4,np.sin(a)*1.4,t*38+np.sin(a)],-1),1.,8,3)-.5)+.006*s))
    flicken(T,H.rumpf,ob+.004,ob+.052,gr(16),2*pi-gr(16),m,.010,.010,.010,.2,12,80,lambda s,q,t,a:.010*s)
    for q in(-1,1): flicken(T,H.rumpf,.02,.075,q*gr(34)-gr(17),q*gr(34)+gr(17),m,.018,.012,.008,.35,12,16)
@teil
def kette(T,H):
    weste(T,H,SCHWARZ,.004,.007,.02); Q=H.rumpf; o=H.zk; def_=lambda n:lack('#c9c3b4','#5d5b57',.34,.8,.5,n)
    for q in(-1,1): flicken(T,Q,o-.085,o+.085,min(q*gr(3),q*gr(52)),max(q*gr(3),q*gr(52)),def_(3+q),.014,.015,.007,.26,30,30,lambda s,q_,t,a:.004*np.cos((s-.45)*3)-.004*(abs(s-.62)<.03))
    for i in range(3): z=o-.135-i*.052; flicken(T,Q,z,z+.044,-gr(40-3*i),gr(40-3*i),def_(6+i),.012,.013,.010,.5,12,32)
    flicken(T,Q,o-.13,o+.080,pi-gr(50),pi+gr(50),def_(10),.014,.015,.014,.30,32,36,lambda s,q,t,a:.008*np.exp(-((a-pi)/.10)**2)); flicken(T,Q,o-.23,o-.14,pi-gr(36),pi+gr(36),def_(11),.012,.013,.012,.4,16,30)
    for q in(-1,1):
        flicken(T,Q,o-.20,o-.06,q*gr(82)-gr(22),q*gr(82)+gr(22),def_(12),.012,.012,.012,.45,22,20)
        band(T,Q,[(o+.06,q*gr(30)),(H.oben-.01,q*gr(48)),(H.oben+.012,q*gr(85)),(H.oben-.01,q*gr(130)),(o+.06,q*gr(152))],.040,SCHWARZ,.012,.006,50,7); band(T,Q,[(o-.10,q*gr(48)),(o-.10,q*gr(90)),(o-.10,q*gr(130))],.022,LEDER,.020,.004,40,5); p=Q.ort(v(o+.048),v(q*gr(31)),.030)[0]; kasten(T,p,(.030,.008,.022),STAHL,'spine01',rahmen((0,-1,.2)) @ np.array([[1,0,0],[0,0,-1],[0,1,0]]),.003,5)
@teil
def tauchanzug(T,H):
    m=lack('#3c4238','#1f2220',.58,.5,.5,8); Q=H.rumpf; ob=H.oben
    arm=lambda s:gr(99)-gr(6)*st(.7,.98,s)
    for c in(0,pi): flicken(T,Q,-.13,ob+.030,lambda s,c=c:c-arm(s),lambda s,c=c:c+arm(s),m,.014 if c==0 else .024,.010,.006,.0,60,64,lambda s,q,t,a:.022*(fbm(np.stack([a*2.0,0*a+c,t*15+np.sin(a*2)],-1),1.,6,4)-.5)*(1-s*.5))
    aermel(T,H,m,.012,.010,falten=.007); beide(lambda S,q:flicken(T,H.unter[S],-.02,H.unter[S].l*.9,-pi,pi,m,.010,.010,.012,0,30,40,lambda s,q_,t,a:.016*(fbm(np.stack([np.cos(a)*1.4,np.sin(a)*1.4,t*34+np.sin(a)],-1),1.,9,3)-.5)))
    nk=v(0,.0,H.z0+H.hals-.030); wulst(T,nk,(0,-.18,1),.112,.016,MESSING,'spine01',56,12,(1.05,.95)); wulst(T,nk-v(0,-.004,.020),(0,-.18,1),.128,.012,KUPFER,'spine01',56,10,(1.08,.95)); bolzen(T,[nk+rahmen((0,-.18,1))@v(.128*1.08*np.cos(x),.128*.95*np.sin(x),-.010) for x in np.linspace(0,2*pi,12,endpoint=False)],[(0,-.18,1)]*12,.008,.012,STAHL,'spine01')
    flicken(T,Q,H.zk-.10,H.zk+.045,-gr(34),gr(34),KUPFER,.020,.014,.014,.55,24,26,lambda s,q,t,a:.010*np.cos(a*2)); p=Q.ort(v(H.zk-.02),v(gr(14)),.036)[0]; dreh(T,p,(0,-1,.1),[(0,.020),(.012,.020),(.013,.008),(.020,.008),(.021,-.01)],MESSING,'spine02',20)
    flicken(T,Q,.035,.075,-pi,pi,LEDER,.022,.006,.006,0,8,90)
    for a in np.linspace(0,2*pi,9,endpoint=False)+.35: flicken(T,Q,.025,.085,a-gr(11),a+gr(11),blei(),.026,.024,.010,.4,12,12,None,'spine05')
    rohr(T,[Q.ort(v(H.zk+.02),v(gr(26)),.035)[0],Q.ort(v(H.zk+.05),v(gr(62)),.060)[0],Q.ort(v(H.zk-.02),v(gr(112)),.040)[0],Q.ort(v(H.zk-.04),v(gr(150)),.03)[0]],.013,GUMMI,None,9,46)
def _schwer(T,H,m1,m2,licht,dick,gross,kragen):
    Q=H.rumpf; o=H.zk; weste(T,H,SCHWARZ,.004,.008,.0)
    for q in(-1,1): flicken(T,Q,o-.10,o+.105,min(q*gr(2),q*gr(60)),max(q*gr(2),q*gr(60)),m1,.022,dick,.020,.30,30,30,lambda s,q_,t,a:gross*np.cos((s-.40)*2.6)*np.cos((abs(a)-.5)*1.4))
    flicken(T,Q,o-.075,o+.04,-gr(8),gr(8),m2,.040,dick*.8,.008,.4,18,12); p=Q.ort(v(o-.018),v(0.),.040+dick)[0]; dreh(T,p,(0,-1,.05),[(0,.004),(.018,.004),(.020,0),(.026,0),(.028,-.02)],STAHL,'spine02',26); dreh(T,p+v(0,-.0045,0),(0,-1,.05),[(0,.001),(.015,.001)],licht,'spine02',20)
    for i in range(3): z=o-.155-i*.056; flicken(T,Q,z,z+.050,-gr(50-4*i),gr(50-4*i),m1 if i%2 else m2,.018,dick*.7,.012,.45,12,34)
    flicken(T,Q,o-.15,H.oben-.012,pi-gr(58),pi+gr(58),m1,.022,dick,.018,.28,34,40,lambda s,q,t,a:gross*1.2*np.exp(-((a-pi)/.5)**2)*np.cos((s-.6)*2.4)); flicken(T,Q,o-.26,o-.16,pi-gr(44),pi+gr(44),m2,.018,dick*.8,.014,.4,18,34)
    for q in(-1,1):
        flicken(T,Q,o-.24,o-.07,q*gr(88)-gr(24),q*gr(88)+gr(24),m2,.018,dick*.8,.014,.4,24,20)
        for d in(-9,9): a=q*gr(88+d); rohr(T,[Q.ort(v(o-.235),v(a),.030+dick*.8)[0],Q.ort(v(o-.15),v(a),.036+dick*.8)[0],Q.ort(v(o-.075),v(a),.030+dick*.8)[0]],.0085,STAHL,'spine03',9,10)
        band(T,Q,[(o+.08,q*gr(30)),(H.oben,q*gr(50)),(H.oben+.018,q*gr(88)),(H.oben,q*gr(130)),(o+.08,q*gr(150))],.075,m2,.018,dick*.6,50,9,'spine01')
    if kragen: flicken(T,Q,H.oben-.030,H.oben+.045,gr(30),2*pi-gr(30),m1,.034,.016,.012,.3,16,80,lambda s,q,t,a:.034*s,'spine01')
    flicken(T,Q,-.075,.030,-gr(24),gr(24),m2,.020,dick*.7,.012,.55,18,20); [flicken(T,Q,-.085,.028,q*gr(68)-gr(24),q*gr(68)+gr(24),m1,.018,dick*.8,.014,.45,18,20) for q in(-1,1)]; flicken(T,Q,.022,.052,-pi,pi,LEDER,.022,.008,.006,0,8,90)
@teil
def taucher(T,H):
    def warn(c,uv,p): return np.where(((uv[:,0]<.16)&(np.sin((p[:,0]+p[:,2])*230)>0))[:,None],hx('#1d1d1c'),c)
    m=lack('#c08a22','#4c4c4c',.45,.9,.6,3,streif=warn); _schwer(T,H,m,GRAPHIT,OR,.022,.014,False); pauldron(T,H,GELB,.024,.018,.12,98,GRAPHIT)
    beide(lambda S,q:rohr(T,[H.rumpf.ort(v(H.zk+.02),v(pi-q*gr(40)),.05)[0],H.rumpf.ort(v(H.zk+.05),v(pi-q*gr(66)),.085)[0],H.arm[S].ort(v(.02),v(gr(170)),.05)[0]],.011,GUMMI,'spine01',9,26))
@teil
def bastion(T,H):
    m=lack('#3a4047','#8d9296',.38,.9,.35,2); r=lack('#7c241c','#77787a',.42,.8,.35,5); _schwer(T,H,m,lack('#23272c','#6e7377',.42,.7,.3,9),RT,.030,.018,True); pauldron(T,H,m,.034,.022,.135,108,r)
    beide(lambda S,q:flicken(T,H.arm[S],-.05,.05,-gr(34),gr(34),r,.052,.012,.010,.5,16,18,None,f'upperarm01.{S}')); beide(lambda S,q:flicken(T,H.arm[S],.135,H.arm[S].l-.01,-gr(80),gr(80),m,.014,.014,.012,.4,18,28))
@teil
def panzer3(T,H):
    m=lack('#34596a','#7a6a4a',.40,.9,.5,6); _schwer(T,H,m,MESSING,CY,.024,.030,False); pauldron(T,H,m,.034,.024,.125,112,MESSING)
    nk=v(0,.0,H.z0+H.hals-.020); wulst(T,nk,(0,-.16,1),.128,.022,MESSING,'spine01',56,12,(1.08,.98)); bolzen(T,[nk+rahmen((0,-.16,1))@v(.140*1.08*np.cos(x),.140*.98*np.sin(x),0) for x in np.linspace(0,2*pi,14,endpoint=False)],[(0,-.16,1)]*14,.008,.026,STAHL,'spine01')
    beide(lambda S,q:[wulst(T,H.arm[S].a+H.arm[S].d*(.15+i*.032),H.arm[S].d,.070-.003*i,.016,GUMMI,f'upperarm01.{S}',36,9) for i in range(3)])
@teil
def mantel(T,H):
    def m(p,k,uv=None):
        C,r,me=stoff('#20242a',0,.16,6,.42,'#171a1f')(p,k); w=((np.floor(p[:,0]*170+p[:,1]*170)+np.floor(p[:,2]*170))%2)[:,None]; C=C*(.72+.5*w); return C,np.full(len(p),.82),me
    Q=H.rumpf; ob=H.oben; arm=lambda s:gr(99)-gr(6)*st(.7,.98,s)
    for c in(0,pi): flicken(T,Q,.02,ob+.030,lambda s,c=c:c-arm(s),lambda s,c=c:c+arm(s),m,.012,.010,.006,.0,46,64,lambda s,q,t,a:.014*(fbm(np.stack([a*2.0,0*a+c,t*15+np.sin(a*2)],-1),1.,2,4)-.5))
    # Schoss: haengt am Becken und folgt den Beinen nur zum Teil
    K=H.rock; n=(56,120); L=T.L
    def schoss(a0,a1):
        T2=Teil(L); flicken(T2,K,-.44,.050,a0,a1,m,.014,.006,.010,.05,56,70,lambda s,q,t,a:(1-s)*.050+.012*(1-s)*np.sin(a*7+1)+.006*np.sin(a*13)*(1-s)); (P,N,Tr,C,ru,me,ao,ix,w,D)=T2.l[0]
        M=np.zeros((len(P),len(L.na))); t=st(H.z0+.03,H.z0-.38,P[:,2])*.55; li=st(-.09,.09,P[:,0]); M[:,L.k('spine05')]=(1-t); M[:,L.k('upperleg02.L')]=t*li; M[:,L.k('upperleg02.R')]=t*(1-li); ix,w=oben3(M); T.l.append((P,N,Tr,C,ru,me,ao,ix,w,D))
    schoss(gr(7),pi); schoss(pi+.0,2*pi-gr(7)); aermel(T,H,m,.010,.008,falten=.004); beide(lambda S,q:flicken(T,H.unter[S],-.02,H.unter[S].l*.84,-pi,pi,m,.009,.009,.010,0,30,40,lambda s,q_,t,a:.011*(fbm(np.stack([np.cos(a)*1.4,np.sin(a)*1.4,t*34+np.sin(a)],-1),1.,4,3)-.5)+.004*s))
    flicken(T,Q,ob-.012,ob+.070,gr(24),2*pi-gr(24),m,.014,.010,.010,.25,16,84,lambda s,q,t,a:.018*s); flicken(T,Q,.012,.044,-pi,pi,GRAPHIT,.020,.006,.006,0,8,90)
    for q in(-1,1): band(T,Q,[(.05,q*gr(7)),(H.zk,q*gr(9)),(ob+.02,q*gr(20))],.004,CY,.019,.002,60,3); band(T,H.arm['L' if q>0 else 'R'],[(-.01,0.),(.09,0.),(H.arm['L'].l-.01,0.)],.004,CY,.019,.002,40,3)
# ===== Arme =====
@teil
def wickel(T,H):
    def f(S,q):
        U=H.unter[S]; l=U.l
        def m(p,k,uv=None): C,r,me=stoff('#1f2123',0,.4,4,.5,'#2d3033')(p,k); s=(uv[:,0]*9+uv[:,1])%1; C=C*(.7+.5*st(.0,.12,s))[:,None]; return C,np.full(len(p),.45),me
        flicken(T,U,l*.12,l*.92,-pi,pi,m,.004,.007,.008,0,60,40,lambda s,q_,t,a:.003*np.sin(((s*9+q_)%1)*pi)); k=np.linspace(0,1,40)
        for j,(c,o) in enumerate((('#c8641e',0.),('#2b8a99',.5),('#b9b3a2',1.0))): rohr(T,[U.ort(v(l*(.24+.10*j+.34*x)),v((x*3.2*2*pi+o*4)%(2*pi)-pi),.016)[0] for x in k],.0042,lack(c,'#333333',.5,.2,.4,j),None,7,110)
        p=U.ort(v(l*.74),v(0.),.014)[0]; kasten(T,p,(.030,.044,.012),GRAPHIT,f'lowerarm02.{S}',rahmen(p-(U.a+U.d*(l*.74)),U.d)@np.array([[0,1,0],[1,0,0],[0,0,1]]),.004,5)
    beide(f)
def _schiene(T,H,m,dick,w=100,knochen=None,riemen=LEDER):
    def f(S,q):
        U=H.unter[S]; l=U.l; flicken(T,U,l*.10,l*.90,-gr(w),gr(w),m,.010,dick,.013,.38,32,34,lambda s,q_,t,a:.008*np.exp(-(a/.16)**2)*(1-s*.4)); [flicken(T,U,l*z,l*z+.018,-pi,pi,riemen,.005,.005,.005,0,7,36) for z in(.24,.68)]
        flicken(T,H.arm[S],H.arm[S].l-.075,H.arm[S].l+.015,-gr(62)+q*0,gr(62),m,.012,dick,.012,.7,18,24)
    beide(f)
@teil
def schienen(T,H): _schiene(T,H,KER,.012)
@teil
def exofaust(T,H):
    _schiene(T,H,GELB,.022,115,None,GRAPHIT); L=H.L
    def f(S,q):
        U=H.unter[S]; l=U.l
        for a in(-gr(128),gr(128)): rohr(T,[U.ort(v(l*.08),v(a),.026)[0],U.ort(v(l*.5),v(a),.032)[0],U.ort(v(l*.95),v(a),.026)[0]],.010,STAHL,f'lowerarm02.{S}',9,10)
        hr=L.J[f'finger3-1.{S}']; ha=L.J[f'wrist.{S}']; d=nm(hr-ha); aus=nm(v(q*.75,-.15,.9)-d*(v(q*.75,-.15,.9)@d)); F=np.stack([d,np.cross(aus,d),aus],1); m=(ha+hr)/2+aus*.030; kasten(T,m,(.082,.086,.026),GELB,f'wrist.{S}',F,.010,7); kasten(T,hr+aus*.024-d*.004,(.030,.092,.030),DUNKEL,f'wrist.{S}',F,.008,7); [kasten(T,hr+aus*.030+d*.010+F[:,1]*y,(.022,.016,.022),STAHL,f'wrist.{S}',F,.005,5) for y in(-.033,-.011,.011,.033)]
        dreh(T,m+aus*.013,aus,[(0,.004),(.010,.004),(.011,0),(.016,0),(.017,-.006)],DUNKEL,f'wrist.{S}',18); dreh(T,m+aus*.0175,aus,[(0,.0005),(.009,.0005)],OR,f'wrist.{S}',14)
    beide(f)
@teil
def tastfinger(T,H):
    L=H.L; m=lack('#23272c','#7a7f83',.36,.5,.15,5)
    def f(S,q):
        U=H.unter[S]; l=U.l; flicken(T,U,l*.55,l*.96,-gr(70),gr(70),m,.008,.010,.008,.45,20,26); [flicken(T,U,l*z,l*z+.010,-pi,pi,SCHWARZ,.005,.004,.004,0,6,36) for z in(.60,.86)]; [flicken(T,U,l*.63+i*.014,l*.63+i*.014+.007,-gr(30),gr(30),CY,.018,.002,.003,.5,5,14) for i in range(3)]
        ha=L.J[f'wrist.{S}']; hr=L.J[f'finger3-1.{S}']; d=nm(hr-ha); aus=nm(v(q*.75,-.15,.9)-d*(v(q*.75,-.15,.9)@d)); se=np.cross(aus,d); kasten(T,ha+d*.035+aus*.024,(.040,.050,.012),m,f'wrist.{S}',np.stack([d,se,aus],1),.004,5)
        for i in range(4):
            k=L.J[f'finger{i+2}-1.{S}']; e=L.J[f'finger{i+2}-3.{S}']; b=k+aus*.030; rohr(T,[ha+d*.045+aus*.028+se*(i-1.5)*.012*-q*0+(k-hr)*.4,b],.0026,STAHL,f'wrist.{S}',6,8); rohr(T,[b,k+d*.024+aus*.026,k+d*.046+aus*.008],.0022,CY if i%2 else STAHL,f'finger{i+2}-1.{S}',6,12)
    beide(f)
# ===== Beine =====
def _fuss(T,H,S,m,unten,dick,sohle,sd=.022,aus=.006):
    F=H.fuss[S]; flicken(T,F,-.015,.225+.075*pi/2-.002,-gr(140),gr(140),m,unten,dick,.004,.0,46,48)
    # Sohle: Umriss aus der Huelle
    t=np.linspace(-.02,.300,30); li=F.ort(t,np.full(30,gr(98)),unten+dick+aus); re=F.ort(t,np.full(30,-gr(98)),unten+dick+aus); zu=T.L.P[T.L.wahl('foot','toe')][:,2].min(); X=[]
    for z,k in((zu+.022,1.),(zu+.020,1.02),(zu+.022-sd,1.02),(zu+.020-sd,.96),(zu+.020-sd,.0)):
        mi=(li+re)/2; r=np.concatenate([mi+(li-mi)*k,(mi+(re-mi)*k)[::-1]]); r[:,2]=z; ec=np.r_[np.sin(np.linspace(0,pi,30)),np.sin(np.linspace(pi,0,30))]; r[:,:2]=np.concatenate([mi,mi[::-1]])[:,:2]+(r[:,:2]-np.concatenate([mi,mi[::-1]])[:,:2])*np.clip(ec*3.2,0,1)[:,None]**.5; X.append(r)
    X=np.array(X); au=X-X.mean(1,keepdims=True); au[...,2]=0; au[-2:]=v(0,0,-1); N=normale(X,True,au+1e-6); P=X.reshape(-1,3); C,ru,me=sohle(P,np.zeros(len(P))); T.dazu(P,N.reshape(-1,3),gitter(5,60,True),C,ru,me,None)
@teil
def gummistiefel(T,H):
    m=lack('#2b3a30','#4a564c',.34,.2,.55,7); g=lack('#b98a1e','#6d5c2a',.42,.3,.5,2)
    beide(lambda S,q:(flicken(T,H.bein[S],.075,H.bein[S].l,-pi,pi,m,.010,.010,.012,0,40,44,lambda s,q_,t,a:.006*np.sin(s*24)*st(.55,.95,s)+.010*(1-s)),flicken(T,H.bein[S],.062,.090,-pi,pi,g,.018,.012,.008,0,8,44),_fuss(T,H,S,m,.008,.010,g)))
def _knieplatte(T,H,m,dick,schiene=True,riemen=LEDER):
    def f(S,q):
        Q=H.bein[S]; l=Q.l; flicken(T,Q,-.070,.050,-gr(68),gr(68),m,.014,dick,.016,.75,24,28,lambda s,q_,t,a:.016*np.cos((s-.5)*2.6)*np.cos(a)); [flicken(T,Q,t,t+.018,-pi,pi,riemen,.005,.005,.005,0,7,40) for t in(-.055,.10,l*.80)]
        if schiene: flicken(T,Q,.065,l*.93,-gr(62),gr(62),m,.012,dick*.9,.014,.42,34,28,lambda s,q_,t,a:.009*np.exp(-(a/.16)**2))
    beide(f)
@teil
def knie(T,H): _knieplatte(T,H,KER,.013)
@teil
def exobeine(T,H):
    _knieplatte(T,H,GELB,.022,True,GRAPHIT)
    def f(S,q):
        O=H.schenkel[S]; Q=H.bein[S]; flicken(T,O,.12,O.l-.085,-gr(78),gr(78),GELB,.014,.020,.016,.38,30,32); [flicken(T,O,t,t+.022,-pi,pi,GRAPHIT,.006,.007,.006,0,7,44) for t in(.15,O.l-.12)]; a=-gr(96)*q
        for R_,x0,x1,k in((O,.10,O.l-.01,f'upperleg02.{S}'),(Q,.0,Q.l-.01,f'lowerleg01.{S}')): rohr(T,[R_.ort(v(x0),v(a),.036)[0],R_.ort(v((x0+x1)/2),v(a),.040)[0],R_.ort(v(x1),v(a),.034)[0]],.012,STAHL,k,10,12)
        p=Q.ort(v(0.),v(a),.040)[0]; dreh(T,p,p-Q.a,[(0,.014),(.020,.014),(.026,.008),(.026,-.02)],DUNKEL,f'lowerleg01.{S}',22); dreh(T,p+nm(p-Q.a)*.0145,p-Q.a,[(0,.0005),(.011,.0005)],OR,f'lowerleg01.{S}',14)
    beide(f)
@teil
def bleischuhe(T,H):
    def f(S,q):
        _fuss(T,H,S,LEDER,.010,.014,blei(7),.046,.012); F=H.fuss[S]; flicken(T,F,.185,.225+.075*pi/2-.002,-gr(118),gr(118),MESSING,.020,.010,.004,.0,22,36,None); [flicken(T,F,t,t+.022,-gr(128),gr(128),LEDER,.022,.007,.006,.3,7,34) for t in(.085,.140)]; Q=H.bein[S]; flicken(T,Q,Q.l-.17,Q.l,-pi,pi,LEDER,.008,.010,.010,0,16,44,lambda s,q_,t,a:.006*np.sin(s*20)); flicken(T,Q,Q.l-.13,Q.l-.105,-pi,pi,GUMMI,.018,.006,.005,0,7,44)
    beide(f)
@teil
def sprungsohlen(T,H):
    m=lack('#2a2f35','#8a9094',.34,.5,.2,5)
    def f(S,q):
        Q=H.bein[S]; l=Q.l; flicken(T,Q,.09,l*.80,-gr(34),gr(34),m,.010,.010,.010,.5,26,18); [flicken(T,Q,t,t+.014,-pi,pi,SCHWARZ,.005,.005,.004,0,6,40) for t in(.12,l*.66)]; band(T,Q,[(.11,0.),(l*.5,0.),(l*.77,0.)],.004,CY,.022,.002,40,3)
        fu=H.L.J[f'foot.{S}']; zu=H.L.P[H.L.wahl('foot','toe')][:,2].min(); ze=H.L.J[f'toe2-1.{S}']; r=ze-fu; r[2]=0; r=nm(r); se=np.cross(v(0,0,1),r); hi=v(fu[0],fu[1],0)
        w=[Q.ort(v(l*.62),v(pi),.022)[0],hi-r*.165+v(0,0,zu+.17),hi-r*.175+v(0,0,zu+.07),hi-r*.10+v(0,0,zu+.004),hi+r*.05+v(0,0,zu-.004),hi+r*.20+v(0,0,zu+.004)]
        for y in(-.020,.020): rohr(T,[p+se*y for p in w],.0062,STAHL,f'foot.{S}',8,60)
        for i in range(1,6): p=(np.array(w[i-1])+np.array(w[i]))/2; rohr(T,[p-se*.022,p+se*.022],.005,DUNKEL,f'foot.{S}',7,6)
        p=w[1]; dreh(T,p-se*.03*0,se,[(0,.030),(.012,.030),(.013,.026),(.013,-.026),(.012,-.030),(0,-.030)],DUNKEL,f'foot.{S}',18); wulst(T,p,se,.0135,.003,CY,f'foot.{S}',24,6)
    beide(f)
# ===== Ruecken =====
def _riemen(T,H,m=LEDER,b=.034):
    Q=H.rumpf; [band(T,Q,[(H.zk-.13,q*gr(118)),(H.zk-.10,q*gr(78)),(H.zk-.02,q*gr(42)),(H.zk+.07,q*gr(30)),(H.oben-.004,q*gr(46)),(H.oben+.018,q*gr(86)),(H.oben-.004,q*gr(130)),(H.zk+.05,q*gr(152))],b,m,.012,.005,80,6) for q in(-1,1)]
def _hinten(H,z): return H.rumpf.ort(v(z),v(pi),0.)[0]
@teil
def seesack(T,H):
    m=stoff('#6d6446',0,.6,5,.9,'#4c4630'); p=_hinten(H,H.zk-.06); c=v(0,p[1]+.085,p[2]+.0); f=lambda q:q*np.stack([1-.10*q[...,2]**2,1-.10*q[...,2]**2,1+0*q[...,0]],-1)+.03*np.stack([np.sin(q[...,2]*7+q[...,1]*3),np.sin(q[...,2]*9+q[...,0]*4),0*q[...,0]],-1); kasten(T,c,(.30,.17,.40),m,'spine02',np.eye(3),.07,17,f); kasten(T,c+v(0,.085,-.07),(.20,.06,.17),m,'spine02',np.eye(3),.03,11,f)
    rohr(T,[c+v(x,.0,.225) for x in np.linspace(-.17,.17,7)],.052,stoff('#3f5a5e',0,.5,8,.9),'spine02',16,30); [rohr(T,[c+v(x,-.05,.20),c+v(x,.02,.283),c+v(x,.075,.215),c+v(x,.105,.10),c+v(x,.115,-.02)],.007,LEDER,'spine02',7,40) for x in(-.10,.10)]; _riemen(T,H); kasten(T,c+v(.172,0,-.05),(.05,.07,.13),blei(3),'spine02',np.eye(3),.02,7)
@teil
def rueckenakku(T,H):
    p=_hinten(H,H.zk-.05); c=v(0,p[1]+.062,p[2]); kasten(T,c,(.25,.10,.32),GRAPHIT,'spine02',np.eye(3),.018,9); kasten(T,c+v(0,0,.165),(.20,.08,.03),STAHL,'spine02',np.eye(3),.010,7)
    for x in(-.062,.062): dreh(T,c+v(x,.052,-.005),(0,0,1),[(0,.128),(.034,.126),(.040,.118),(.040,-.118),(.034,-.126),(0,-.128)],lack('#8b9096','#444444',.4,.5,.3,4),'spine02',26); [wulst(T,c+v(x,.052,z),(0,0,1),.0405,.0045,CY,'spine02',30,6) for z in(-.07,-.02,.03,.08)]
    rohr(T,[c+v(.10,.02,.16),c+v(.16,.02,.22),c+v(.15,-.05,.26),H.rumpf.ort(v(H.oben-.01),v(gr(70)),.03)[0]],.011,GUMMI,'spine01',9,30); _riemen(T,H,SCHWARZ)
@teil
def tarnumhang(T,H):
    def m(p,k,uv=None):
        C,r,me=stoff('#63686a',0,.45,5,.92,'#3f4446')(p,k); g=fbm(p,16,21)[:,None]; C=np.where(g>.60,hx('#4a5046')*.9,C); C=np.where(g<.38,hx('#7b7f7c')*.9,C); return C*(.8+.35*fbm(p,90,4))[:,None],r,me
    L=T.L; Q=H.rumpf; K=H.rock; T2=Teil(L); n,k=64,72; s=np.linspace(0,1,n)[:,None]*np.ones((1,k)); a=pi+np.linspace(-1,1,k)[None]*gr(94)*(1-.12*s); z_o=H.oben+.012; oben=Q.ort(np.full((1,k),z_o)+0*a[:1],a[:1],.030)[0]
    # faellt von den Schultern: Radius waechst nach unten, Falten werden tiefer
    t=z_o-(z_o+.44)*s; r=np.where(t>.25,Q.rad(np.minimum(t,H.zk),a),0); r=np.maximum(np.maximum.accumulate(np.where(t>0,Q.rad(np.minimum(t,H.zk),a)*np.cos(np.clip((t-H.zk)/.17,0,pi/2)*.55),K.rad(t,a)),0),0)+.030+.055*s+.028*s*np.sin(a*9+s*2)+.010*np.sin(a*17+1)*s; di=np.cos(a)[...,None]*Q.f+np.sin(a)[...,None]*Q.q; zz=np.where(t>H.zk,H.zk+np.sin(np.clip((t-H.zk)/.17,0,pi/2))*.17,t); X=Q.a+Q.d*zz[...,None]+di*r[...,None]; X[...,2]-=(.05*np.maximum(0,rausch(np.stack([a*5,0*a,0*a],-1),1.,3)-.4)*st(.8,1,s)); X=np.where((s<.10)[...,None],X*(s/.10)[...,None]+(oben[None]*(1-s[...,None]/.10)),X)
    N=normale(X,False,di); P=X.reshape(-1,3); C,ru,me=m(P,np.zeros(len(P))); M=np.zeros((len(P),len(L.na))); u=s.ravel(); M[:,L.k('spine01')]=np.clip(1-u*2.2,0,1); M[:,L.k('spine03')]=np.clip(1-abs(u-.40)*2.4,0,1); b=st(.45,1,u); li=st(-.10,.10,P[:,0]); M[:,L.k('spine05')]=b*.7; M[:,L.k('upperleg02.L')]=b*.3*li; M[:,L.k('upperleg02.R')]=b*.3*(1-li); T.dazu(P,N.reshape(-1,3),gitter(n,k,False),C,ru,me,np.clip(.75+.25*np.sin(a*9+s*2),.4,1).ravel(),W=oben3(M))
    flicken(T,Q,H.zk+.05,H.oben+.045,-pi,pi,m,.026,.010,.012,0,18,96,lambda s,q,t,a:.008*np.sin(a*8)+.012*s); p=Q.ort(v(H.zk+.075),v(gr(20)),.044)[0]; dreh(T,p,(0.3,-1,.3),[(0,.008),(.014,.007),(.017,.002),(.017,-.006)],DUNKEL,'spine01',18)
@teil
def gestell(T,H):
    p=_hinten(H,H.zk-.05); c=v(0,p[1]+.045,p[2]-.02); k='spine02'
    for x in(-.13,.13): rohr(T,[c+v(x*.86,.0,-.30),c+v(x,0,-.10),c+v(x,0,.24),c+v(x*.9,-.02,.36)],.013,GELB,k,10,40)
    for z in(-.26,-.05,.14,.34): rohr(T,[c+v(-.13,0,z),c+v(0,.012,z),c+v(.13,0,z)],.010,STAHL,k,9,12)
    kasten(T,c+v(0,.10,-.10),(.27,.17,.26),lack('#4e5a3c','#6a6a62',.55,.8,.6,8),k,np.eye(3),.012,9); kasten(T,c+v(0,.187,-.10),(.16,.010,.05),lack('#c9c3b4','#555555',.5,.5,.4,1),k,np.eye(3),.004,5); kasten(T,c+v(-.02,.09,.10),(.22,.14,.13),stoff('#7a4b2c',0,.5,4,.9,'#53321d'),k,np.eye(3),.03,11); rohr(T,[c+v(x,.075,.215) for x in(-.18,-.06,.06,.18)],.045,stoff('#6d6446',0,.6,5,.9,'#4c4630'),k,14,24)
    for x in(-.08,.08): rohr(T,[c+v(x,.02,.27),c+v(x,.10,.27),c+v(x,.165,.17),c+v(x,.192,.03),c+v(x,.192,-.22),c+v(x,.10,-.245),c+v(x,.01,-.24)],.006,SCHWARZ,k,6,60)
    rohr(T,[c+v(-.13,.03,-.31),c+v(.13,.03,-.31)],.011,STAHL,k,9,6); _riemen(T,H,SCHWARZ,.042)
if __name__=="__main__":
    a=sys.argv[1:]; gs=a[0] if a else 'mw'; nur=a[1:] or list(B)
    for g in gs:
        L=Leib(g); H=Huellen(L); gleich(H)
        for n in nur:
            T=Teil(L); B[n](T,H); print(g,n,*T.speichere(n),flush=True)
