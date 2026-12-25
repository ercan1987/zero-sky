"""Gemeinsame Bausteine fuer die grossen Staedte: Herkunft frei mischbar, Haut, Kleinzeug am Leib. Muster: an() -> eigene Stuecke -> ende_()"""
from tokioleute import *; import tokioleute as TL
VOLK=dict(w=dict(caucasian=1.),s=dict(african=.92,caucasian=.08),o=dict(asian=.9,caucasian=.1),b=dict(caucasian=.62,african=.20,asian=.18),i=dict(caucasian=.55,asian=.27,african=.18),m=dict(caucasian=.45,african=.45,asian=.10))
def an(volk,ge,alter,mus,gew,gr,prop,extra=None,po=None,links=(.32,-.16,.06),rechts=None,waffe=None):
    """volk: w weiss, s schwarz, o ostasiatisch, b Nahost, i Suedasien, m gemischt"""
    f=B_.form.__closure__ and None; f=TL._form; B_.form=lambda *a,**k:f(*a,volk=VOLK[volk],**k)
    try: return anfang(ge,alter,mus,gew,gr,prop,extra or {},{**STAND,**(po or {})},links,rechts,waffe)
    finally: B_.form=f
def hb(volk,alter,ge):
    """Hautbild"""
    v={'w':'caucasian','s':'african','o':'asian','b':'caucasian','i':'caucasian','m':'african'}[volk]; return f"skin_{'young' if alter<34 else 'middleage' if alter<58 else 'old'}_{v}_{'male' if ge else 'female'}.jpg"
def nah_(c): c.bv=baum(stoffe(c.L),c.L); return c.bv
def kraus_(c,farbe,lang=.05,n=26000,grau=.1,tief=.03,dick=.00026,rand=-.030): # krauses Haar, dicht am Kopf
    k=c.k; straehnen(c,farbe,lambda p:p[2]>k[2]+tief+.055*(p[1]<k[1]-.03) and (p[1]>k[1]+rand or p[2]>k[2]+.112+.5*max(0,rand+.030)),n,lang,lambda p,nn:nn*1.+Z(0,.05,.1),kraus=.95,fallen=.05,norm=.95,bueschel=0,grau=grau,dick=dick)
def wickel(c,farbe,ton,lagen=6,r=.017,hoch=.088,weit=1.,menge=.95): # Tuch um den Kopf, Stirn frei
    tu=K.verfall(K.textil('Tuch'+farbe,farbe=farbe,ton=ton,menge=menge,rau=.95,web=150),.3); o=koerperform('Turban','kugel',tu,(.190*weit,.226*weit,.150),c.kf(0,.016,.132),c.R@Matrix.Rotation(-.15,3,'X'),seg=36); rauh(o,.012,.05)
    for i in range(lagen): rohr('Turbanw',ring(c.kf(0,.006,hoch+.020*i),(.091+.004*(i%2))*weit*(1-.03*max(0,i-2)),(.111-.003*max(0,i-2))*weit,c.R@Matrix.Rotation(-.14-.08*i,3,'X'),40,.006,i*2.),r,tu,True)
    return tu
def kopftuch(c,farbe,ton,schulter=True): # Tuch ueber Haar und Hals, Gesicht frei
    tu=K.verfall(K.textil('Schleiert'+farbe,farbe=farbe,ton=ton,menge=.9,rau=.95,web=170),.25); ka=c.ko&np.isin(c.r,[0,1])&((c.L.A[:,1]>c.k[1]-.040)|(c.L.A[:,2]>c.k[2]+.100)|(c.L.A[:,2]<c.k[2]-.075))&(c.L.A[:,2]>c.k[2]-.16); o=c.L.schale('Haube_',ka,.022,tu,.004,rauh=.006); rauh(o,.008,.06)
    if schulter: schal(c.L,tu,3,.024)
    return tu
def helm(c,farbe,rost=.35,lampe_=None,krempe=True):
    m=altblech('Helm'+farbe,farbe,rost,.4); R=c.R@Matrix.Rotation(-.10,3,'X'); q=c.kf(0,.004,.118); o=koerperform('Helm','kugel',m,(.196,.236,.190),q,R,seg=40); bearb(o,lambda b: bmesh.ops.bisect_plane(b,geom=b.verts[:]+b.edges[:]+b.faces[:],plane_co=(0,0,-.012),plane_no=(0,0,1),clear_inner=True)); mod(o,'SOLIDIFY',thickness=.005)
    if krempe: rohr('Rand',ring(q+R@Z(0,-.006,-.012),.103,.128,R,44,.0),.008,m,True)
    for i in(-1,0,1): rohr('Helmr',[q+R@Z(i*.035,.100*math.cos(w)*1.02,.096*math.sin(w)*math.sqrt(max(0,1-(i*.35)**2))) for w in np.linspace(.25,2.9,18)],.0045,m)
    for s in(-1,1): rohr('Kinnriemen',[c.kf(s*.093,.0,.095),c.kf(s*.083,-.02,.0),c.kf(s*.03,-.075,-.055),c.kf(0,-.085,-.062)],.004,c.rm)
    if lampe_: koerperform('Kopfl','zyl',c.ms,(.05,.05,.045),c.kf(0,-.120,.135),R@Matrix.Rotation(math.pi/2,3,'X'),.004,20); koerperform('Kopfll','kugel',K.licht('KL'+lampe_,lampe_,6),(.040,.012,.040),c.kf(0,-.146,.135),seg=16)
    return m
def hut_(c,farbe,ton,schraeg=False,loch=.5): return c.L.kleid(f"proxies/hat_fedora{'_cocked' if schraeg else '01'}.pack",K.verfall(K.textil('Hut',farbe=farbe,ton=ton,menge=1,rau=.95,web=260),loch,kante='#b0a080'))
def rolle(c,p,n=5,farbe='#b8ae8c',l=.62,name='Rolle_'): # Plaene, Zeitungen oder Stoff auf dem Ruecken
    pa=K.verfall(K.textil('Plan'+farbe,farbe=farbe,ton='#7a7054',menge=.8,web=40),.25); D=c.br+c.Rb@Z(*p)
    for i in range(n): q=D+c.Rb@Z(-.09+.045*i,.018*(i%2),.03*((i*7)%3)); a=c.Rb@Z(.06*(i-n/2)/n,0,1); stab(name,q-a*l*.5,q+a*l*.5,.022,pa); rohr(name,ring(q+a*l*.5,.014,.014,c.Rb,16),.004,c.gs,True)
def tasche(c,farbe,ton,gr=(.13,.32,.25),seite=1,ab=(-.02,-.02)):
    le=K.oelzeug('Leder'+farbe,farbe,ton,.8,.5); gurt('Quer',nah_(c),c.br,(.55*seite,0,.80),.044,c.rm,.004,.006,12); t=c.hu+Z(seite*.25,ab[0],ab[1]); koerperform('Tasche_','wuerfel',le,gr,t,None,.018); koerperform('Taschk','wuerfel',le,(gr[0]*1.1,gr[1]*1.03,gr[2]*.48),t+Z(seite*.004,0,gr[2]*.28),None,.014); return t,le
def amguertel(c,p,i,art,mat,gr,tief=0,dreh=None): a=p[i%len(p)]; v=raus(c,a); koerperform(art[0],art[1],mat,gr,a+v*(.022+gr[1]*.5)-Z(0,0,tief),v.to_track_quat('Y','Z').to_matrix() if dreh is None else dreh,.004,18); return a,v
def hosentraeger(c,farbe='#6a2a20'):
    m=K.textil('Htr'+farbe,farbe=farbe,ton='#2a120c',menge=.8)
    for s in(-1,1): traeger('Traeger',c.bv,c.br+Z(s*.09,0,.05),(1,0,0),.034,m,c.br.z-.12)
def stoppel(c,farbe='#2a2420',l=.006,grau=.2,n=5000): return haare(c.L,'Stoppel',lambda p:p[1]<c.k[1]+.0 and c.k[2]-.09<p[2]<c.k[2]-.01,n,l,K.strang('St'+farbe,farbe,.8,grau=grau),lambda p,n:n+Z(0,0,-.2),.00017)
def schnauz(c,farbe,l=.03,grau=.2,weit=.036): return haare(c.L,'Schnauz',lambda p:p[1]<c.k[1]-.075 and c.k[2]-.036<p[2]<c.k[2]-.018 and abs(p[0]-c.k[0])<weit,6000,l,K.strang('Sn'+farbe,farbe,.7,grau=grau),lambda p,n:Z((p.x-c.k[0])*55,-.25,-.42),.00022,.2,.6)
def tauchzeug(c,farbe,dunkel):
    og=K.verfall(K.oelzeug('Neo'+farbe,farbe,dunkel,.7,.35),.35,[(c.br+Z(.1,-.17,-.15),.04)],kante='#d8b080',grau=.1,schlamm=.6,boden=c.bo+.5); c.L.schale('Anzug_',np.isin(c.r,[2,3,4,5,7,8])&c.ko&(c.L.A[:,2]>c.fz+.02),.012,og,.004,rauh=.010); grund(c.L,'shoes03',c.gu,True,handmat=K.gummi('Hs','#2a2c2e',.5)); return nah_(c)
