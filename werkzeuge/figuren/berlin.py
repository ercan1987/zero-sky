"""Die Leute vom Alex und von der Kuppel im Endzeit-Look. Jede Person: anfang() -> eigene Stuecke -> ende()"""
from gegner import *; import waffen
MAENNER,FRAUEN=1,0
class Ctx: pass
def anfang(ge,alter,mus,gew,gr,prop,extra,po,links,rechts=None,waffe=None):
    neu(); P=form(ge,alter,mus,gew,gr,prop,extra=extra); c=Ctx(); c.waffe=waffe; po=dict(po)
    if waffe: c.hw=waffen.halten(P,po,waffe)
    else: haengen(P,po,'R',rechts or (-links[0],links[1],links[2])); 
    if waffe not in('nadler','harpune'): haengen(P,po,'L',links)
    L=rahmen(P,po); c.L=L; c.r=REG; c.ko=np.arange(len(REG))<13380; c.G=zeug(); g=L.gel; c.g=g; c.br=g('spine02'); c.bo=float(L.B[:13380,2].min()); c.hu=(g('upperleg01.L')+g('upperleg01.R'))/2; c.kl,c.kr=g('lowerleg01.L'),g('lowerleg01.R'); c.k=L.J['head____head']; c.fz=L.J['foot.L____head'][2]; c.knie=L.J['lowerleg01.L____head'][2]; c.gross=float(np.ptp(L.A[:13380,2]))
    c.ru=altblech('Rost','#4a443a',.95); c.me=altblech('Blech','#4c5a58',.5); c.st=altblech('Stahl','#7a7f7c',.45,.35); c.ge=altblech('Gelb','#a37a24',.45); c.ms=altblech('Messing','#8a6a2c',.35,.35); c.rm=K.riemen('Riemen','#2b2018'); c.gu=K.verfall(K.gummi('Gummi','#23241f',.8),0,schlamm=.8,boden=c.bo+.2); c.gs=K.gummi('Gs','#1b1c1b',.7); c.R=L.dreh('head'); c.kf=lambda x,y,z:g('head')+c.R@Z(x,y,z); c.Rb=L.dreh('spine02'); return c
def anzug(c,pack_,ton,loch=.6,stellen=(),blut=(),falten=.0):
    o=c.L.kleid(f'proxies/outfit_{pack_}.pack',K.verfall(K.textil('Kleid',f'outfit_{pack_}_solid.jpg',normal=f'outfit_{pack_}_normal.jpg' if os.path.exists(A+f'textures/outfit_{pack_}_normal.jpg') else None,ton=ton,menge=1),loch,list(stellen),blut=list(blut),schlamm=.75,boden=c.bo+.36)); return o
def hose(c,farben,bis=.01,rechts=None,loch=.65,oben=.04,falte=.016):
    zz=np.array([noise.noise(Vector(p)*14) for p in c.L.A]); lo=c.fz+bis+.05*zz*(bis>.05); A_=c.L.A
    if rechts is not None: lo=np.where(A_[:,0]<0,c.fz+rechts+.05*zz,lo)
    m=(np.isin(c.r,[7,8,3])|((c.r==2)&(A_[:,2]<c.L.J['spine05____head'][2]+oben)))&c.ko&(A_[:,2]>lo); o=c.L.schale('Hose',m,.008,K.verfall(K.plane('HoseM',farben,gr=4.1,menge=.8,rau=.85),loch,[(c.kr+Z(0,-.07,.02),.075),(c.kl+Z(.02,-.07,-.05),.06),(c.hu+Z(.12,-.05,-.2),.05)],kante='#7a725e',schlamm=.8,boden=c.bo+.38),.003,rauh=.008); rauh(o,falte,.055); return o
def ende_(c,haut,ton,auge,braue=4,bton='#3a2d22',brand=(),schorf=.55,russ=True,blass=.25,flick=(),band=(),fr=None,frn=1000,sonst=None,weg=None):
    L=c.L; gesicht(L,haut,ton,list(brand),auge,schorf,russ,blass,braue=braue,bton=bton,weg=weg); bv,alle=huelle(L)
    for x,z,gx,gy,m,w in flick: flicken(bv,c.br+Z(x,-.45 if z<.5 else .45,z if z<.5 else z-1),(0,1 if z<.5 else -1,0),(gx,gy),c.G['F'][m],c.G['naht'],w)
    for p,q,n,m in band: achse(alle,p,q,n,.030,c.G[m],ab=.0018,weit=.10 if (p-c.g('wrist.L')).length<.3 or (p-c.g('wrist.R')).length<.3 else .13)
    for o in (fr or []): fransen(L,o,frn,.030,c.G['faden']); fransen(L,o,max(20,frn//14),.10,c.G['faden'])
    if c.waffe: waffen.bauen(L,c.waffe,c.hw)
    if sonst: sonst(bv,alle)
    return L
def arm(c,h,a,b): p,q=c.g(f'lowerarm01.{h}'),c.g(f'wrist.{h}'); return p.lerp(q,a),p.lerp(q,b)
def mantel(c,name,farben,**k):
    st=k.pop('stellen',[]); mt=k.pop('mat',None) or K.plane(name+'M',farben,gr=k.pop('muster',4.6),menge=.85,rau=k.pop('rau',.65)); K.verfall(mt,k.pop('loch',.85),st,kante=k.pop('kante','#8f8468'),blut=k.pop('blut',[]),grau=.18,schlamm=.5,boden=c.bo+.5); d=dict(zack=.05,wand=.004,rest=.10,dick=.018,biege=.8,offen=.03,bilder=60,risse=((30,.14),(75,.09),(120,.18),(160,.10),(205,.2),(250,.12),(300,.15),(335,.10))); d.update(k); return c.L.mantel(name,mt,**d)
def straehnen(c,farbe,wo,n,lang,richt,dick=.00021,kraus=.18,fallen=1.4,bueschel=60,grau=.1,norm=.35):
    w=K.strang('H'+farbe,farbe,.85,grau=grau,streu=.45); o=haare(c.L,'Haar',wo,n,lang,w,richt,dick,kraus,.6,fallen,norm=norm); return filz(o,bueschel,.85) if o and bueschel else o
def schopf(c,farbe,lang,n=9000,tief=.10,seite=0,grau=.08):
    k=c.k; kappe=lambda p:p[2]>k[2]+tief+.012*noise.noise(Vector(p)*45)-.45*max(0,p[1]-k[1]+.03) and p[2]>k[2]-.03
    return straehnen(c,farbe,kappe,n,lambda p:lang*(1+.7*noise.noise(Vector(p)*36)),lambda p,q:Z(p.x*7+seite,.55,-.55)+q*.3,grau=grau)
def hatice(waffe=None):
    c=anfang(0,63,.55,.62,.46,.42,{'head/head-age-incr':.6,'cheek/l-cheek-volume-incr':.2,'cheek/r-cheek-volume-incr':.2,'neck/neck-double-incr':.4,'chin/chin-prominent-incr':.3,'nose/nose-hump-incr':.5,'eyes/l-eye-bag-incr':.7,'eyes/r-eye-bag-incr':.7},{'spine02':(3,4,0),'head':(-3,-6,0),'upperleg01.L':(-4,8,5),'upperleg01.R':(3,-6,-4),'lowerleg01.L':(8,0,0)},(.34,-.12,.04),waffe=waffe); br,hu,g=c.br,c.hu,c.g
    anzug(c,'male_casualsuit04','#6d6552',.5,[(c.kr+Z(0,-.07,0),.07)]); hose(c,['#4a4335','#3c382f','#584a38','#2f2c27'])
    ja=c.L.schale('Strickjacke',(np.isin(c.r,[2,3,4,5]))&c.ko&(c.L.A[:,2]>c.L.J['upperleg01.L____head'][2]+.02)&(c.L.A[:,2]<c.L.J['neck01____head'][2]-.03)&(((c.L.A-c.L.J['wrist.L____head'])**2).sum(1)>.06**2)&(((c.L.A-c.L.J['wrist.R____head'])**2).sum(1)>.06**2),.013,K.verfall(K.textil('Strick',farbe='#7a231c',ton='#4c1613',menge=.9,rau=.98,web=170),.8,[(g('lowerarm01.L')+Z(.04,.03,0),.05),(br+Z(-.08,-.18,-.1),.05)],kante='#a0604c'),.005,rauh=.012); rauh(ja,.016,.05)
    ma=mantel(c,'Jacke',['#6e5b30','#5a4a2a','#4a4334','#7a5a2c'],saum=.40,fall=.09,dick=.030,abst=.018,aermel={'L':.70,'R':.62},offen=.10,stellen=[(br+Z(.17,-.08,-.1),.06),(br+Z(-.18,-.05,.05),.05)])
    grund(c.L,'shoes03',c.gu,True); nah=stoffe(c.L); bv=baum(nah,c.L); q,_=umlauf(bv,hu+Z(0,0,.085),(0,.05,1),.006,90,glaett=6); seil(q,.009,c.G['hanf'],True); p=min(q,key=lambda a:(a-hu-Z(-.13,-.2,.085)).length)
    rohr('Schluessel',ring(p+Z(-.01,-.03,-.07),.062,.062,Matrix.Rotation(math.pi/2,3,'X'),36),.006,c.ms,True)
    for i in range(13): w=-2.6+i*.17; a=p+Z(-.01+.062*math.sin(w),-.034,-.07-.062*abs(math.cos(w*.5)) if False else -.07+.062*math.cos(w)*(-1 if i%1 else 1)); rohr('Schl',[a,a+Z(rng.normal(0,.012),-.004,-.055-.02*(i%3))],.0045,(c.st,c.ru,c.ms)[i%3]); koerperform('Bart','wuerfel',(c.st,c.ru,c.ms)[i%3],(.018,.005,.014),a+Z(.006,-.004,-.058-.02*(i%3)),None,.001)
    b=br+Z(.03,-.235,.02); 
    for s in(-1,1): koerperform('Fern','zyl',c.me,(.046,.046,.115),b+Z(s*.030,0,0),(.12,0,0),.004,20); koerperform('Ring','zyl',c.ru,(.054,.054,.018),b+Z(s*.030,-.0,-.05),(.12,0,0),.002,20); koerperform('Gl','zyl',K.glas('Gl','#0f1a1c',.08),(.040,.040,.006),b+Z(s*.030,-.0,-.060),(.12,0,0),0,18)
    koerperform('Steg','wuerfel',c.me,(.03,.03,.05),b,None,.004); nk=g('neck01')
    for s in(-1,1): rohr('Band',[Z(*x) for x in lauf([b+Z(s*.05,0,.05),br+Z(s*.085,-.17,.17),nk+Z(s*.085,-.02,.02),nk+Z(0,.085,.03)],22)],.006,c.rm)
    schal(c.L,K.verfall(K.textil('Schal',farbe='#4b4a3a',ton='#33322a',menge=.9,rau=.97,web=320),0,grau=.2),2,.018)
    def s_(bv_,alle):
        k=c.k; straehnen(c,'#2b2824',lambda p:p[2]>k[2]+.102-.45*max(0,p[1]-k[1]+.03) and p[2]>k[2]-.01,30000,.070,lambda p,n:Z(-p.x*1.5,1.1,-.25),kraus=.05,fallen=.35,norm=.05,bueschel=0,grau=.22,dick=.0003); kn=c.kf(0,.108,.10); w=K.strang('Kn','#2b2824',.85,grau=.22,streu=.4); o=koerperform('Knoten','kugel',K.textil('Kb',farbe='#6b665b',ton='#3c3831',menge=.6),(.075,.065,.070),kn,seg=20); monster.fell(o,9000,.045,w,None,(.6,.2,-.2),.0004,.6)
    return ende_(c,'skin_old_caucasian_female.jpg','#d9bca2','eyes_brown.png',9,'#6b6356',[((.05,-.06,.02),.025)],.5,True,.1,((-.12,-.05,.10,.11,0,8),(.12,-.16,.09,.10,2,-12)),[(*arm(c,'L',.80,1.0),4,'vb')],[ma],1200,s_)
def zange(waffe=None):
    c=anfang(1,55,.85,.66,.56,.36,{'head/head-square':.5,'head/head-fat-incr':.3,'neck/neck-scale-horiz-incr':.5,'nose/nose-width2-incr':.6,'nose/nose-volume-incr':.4,'chin/chin-width-incr':.5,'eyes/l-eye-bag-incr':.7,'eyes/r-eye-bag-incr':.7,'stomach/stomach-pregnant-incr':.3},{'spine02':(4,-5,0),'neck01':(6,0,0),'head':(-8,6,0),'upperleg01.L':(-4,10,7),'upperleg01.R':(3,-10,-6),'lowerleg01.L':(8,0,0)},(.40,-.14,.03),(-.40,-.20,.06)); br,hu,g=c.br,c.hu,c.g; c.waffe=None
    anzug(c,'male_casualsuit04','#5b5549',.8,[(br+Z(-.12,-.15,.08),.06)]); hose(c,['#3a3a34','#2d2d29','#4a4034','#26241f'])
    r=c.r; le=K.verfall(K.oelzeug('Schuerze','#4a2f1c','#24160d',.95,.5),.5,[(hu+Z(.1,-.2,-.2),.06)],kante='#a07a50',grau=.05,schlamm=.4,boden=c.bo+.4)
    ma=mantel(c,'Kittel',None,mat=le,saum=.30,fall=.07,dick=.024,aermel=.0,ohne_arm=('L','R'),achsel=.155,offen=0,biege=2.0,schlitz=False,zack=.03,hals=.0,risse=((20,.10),(330,.14),(170,.4),(190,.4),(180,.5)))
    grund(c.L,'shoes03',c.gu,True,K.oelzeug('Hand','#33261b','#17110c',.8,.6),.02,'L'); nah=stoffe(c.L); bv=baum(nah,c.L); p=gurt('Guertel',bv,hu+Z(0,0,.10),(0,.05,1),.065,c.rm,.004,.007,8)
    for i,(k_,m,gr) in enumerate((('wuerfel',c.ru,(.020,.014,.20)),('zyl',c.st,(.018,.018,.19)),('wuerfel',c.me,(.030,.012,.16)),('zyl',c.ms,(.022,.022,.15)),('wuerfel',c.st,(.016,.016,.22)),('zyl',c.ru,(.030,.030,.13)))):
        a=p[8+4*i]; v=(a-hu-Z(0,0,.1)); v.z=0; v.normalize(); koerperform('Werk',k_,m,gr,a+v*.018-Z(0,0,.055),(rng.normal(0,.12),rng.normal(0,.12),0),.002); koerperform('Kopf','wuerfel',m,(.045,.018,.028),a+v*.018+Z(0,0,.045),(0,0,rng.uniform(0,3)),.003)
    gurt('Quer',bv,br,(.62,0,.76),.055,c.rm,.004,.006,12); L=c.L
    # rechte Hand: hydraulische Greifzange
    e,w,h=g('lowerarm01.R'),g('wrist.R'),g('finger3-1.R'); d=(w-e).normalized(); q=d.to_track_quat('Z','Y').to_matrix(); ab=monster.stand(); vo=Z(0,-1,0); vo=(vo-d*vo.dot(d)).normalized(); se=d.cross(vo).normalized()
    koerperform('Manschette','zyl',c.me,(.115,.115,.12),e.lerp(w,.72),q,.006,28); koerperform('Ring','zyl',c.ru,(.125,.125,.022),e.lerp(w,.52),q,.003,28); koerperform('Ring','zyl',c.ru,(.128,.128,.022),e.lerp(w,.92),q,.003,28); koerperform('Kopf','wuerfel',c.st,(.085,.075,.075),w+d*.035,Matrix((vo,se,d)).transposed(),.010); koerperform('Bolz','zyl',c.ms,(.040,.040,.105),w+d*.055,se.to_track_quat('Z','Y').to_matrix(),.004,8)
    for s in(-1,1): wurst('Backe',[w+d*.045+vo*s*.02,w+d*.11+vo*s*.068,w+d*.19+vo*s*.050,w+d*.245+vo*s*.012],[(.018,.026),(.020,.028),(.016,.022),(.008,.012)],c.ru,se,16,10,.03,40); rohr('Kolben',[e.lerp(w,.80)+vo*s*.066,w+d*.09+vo*s*.075],.009,c.st)
    for t in range(4): 
        for s in(-1,1): koerperform('Zahn','wuerfel',c.st,(.012,.030,.010),w+d*(.15+.024*t)+vo*s*(.040-.009*t),Matrix((vo,se,d)).transposed(),.001)
    monster.marke('wrist.R',ab); rohr('Hyd',[Z(*x) for x in lauf([e.lerp(w,.62)+se*.06,e+se*.11+Z(0,.05,.02),g('upperarm01.R')+Z(-.05,.09,.0),br+Z(-.08,.16,.10)],26)],.008,c.gs)
    def s_(bv_,alle): k=c.k; haare(L,'Stoppel',lambda p:p[1]<k[1] and k[2]-.09<p[2]<k[2]-.004+.5*max(0,p[1]-k[1]+.055),7000,.008,K.strang('St','#2a2420',.8,grau=.4),lambda p,n:n+Z(0,0,-.4),.00016); koerperform('Gold','wuerfel',altblech('Gold','#c79a2c',.0,.2),(.009,.004,.009),c.kf(.012,-.128,-.010),c.R,.001); brille(L,c.ru,K.glas('Glas','#17302a',.25))
    return ende_(c,'skin_old_caucasian_male.jpg','#cdb3a2','eyes_brownlight.png',9,'#3a2d22',[((.06,-.03,.09),.03),(tuple(g('lowerarm01.L').lerp(g('wrist.L'),.4))+(0,),.05)],.7,True,.05,((-.10,.05,.09,.10,1,8),),[(*arm(c,'L',.62,.78),4,'kb'),(c.kr+Z(0,0,.0),c.kr+Z(0,0,.08),4,'vb')],[ma],420,s_,weg=np.where(np.isin(c.r,[6])&(L.A[:,0]<0))[0])
def linh(waffe=None):
    c=anfang(0,45,.35,.10,.50,.50,{'cheek/l-cheek-volume-decr':.7,'cheek/r-cheek-volume-decr':.7,'eyes/l-eye-bag-incr':1,'eyes/r-eye-bag-incr':1,'neck/neck-scale-horiz-decr':.4,'mouth/mouth-angles-down':.3},{'spine03':(3,0,0),'spine02':(6,3,0),'neck01':(8,0,0),'head':(-6,-5,0),'upperleg01.L':(-3,4,3),'upperleg01.R':(2,-4,-2),'lowerleg01.L':(6,0,0)},(.28,-.16,.08)); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'female_casualsuit02','#5a5a50',.4); wa=c.L.schale('Hose',(np.isin(c.r,[7,8,3])|((c.r==2)&(L.A[:,2]<L.J['spine02____head'][2]+.02)))&c.ko&(L.A[:,2]>c.fz+.0),.013,K.verfall(K.gummi('Wat','#3a4236',.6),.25,[(c.kl+Z(0,-.08,.03),.05)],schlamm=.9,boden=c.bo+.45,kante='#5d6150'),.004,rauh=.012); rauh(wa,.022,.06)
    wh=K.verfall(K.textil('Kittel',farbe='#a39d8b',ton='#7d7665',menge=.9,rau=.95,web=420),.8,[(br+Z(.15,-.08,-.2),.06),(hu+Z(-.15,-.03,-.15),.07)],kante='#c4bca6',blut=[(br+Z(-.06,-.15,-.10),.09),(hu+Z(.12,-.1,-.12),.08),(g('wrist.R'),.07)],grau=.1,schlamm=.6,boden=c.bo+.55); ma=c.L.mantel('Mantel',wh,saum=.33,fall=.12,dick=.017,rest=.10,biege=.5,bilder=64,aermel={'L':.72,'R':.66},zack=.045,offen=.05,wand=.0035,risse=((40,.12),(90,.2),(150,.10),(200,.22),(270,.14),(320,.10)))
    grund(L,'shoes03',c.gu,None,K.gummi('Handsch','#7d6a3a',.5)); nah=stoffe(L); bv=baum(nah,L)
    for s in(-1,1): traeger('Traeger',bv,br+Z(s*.075,0,.05),(1,0,0),.032,c.rm,br.z-.03)
    p=gurt('Guertel',bv,hu+Z(0,0,.08),(0,.05,1),.045,c.rm,.004,.005,8); ro=min(p,key=lambda a:(a-hu-Z(.14,-.18,.08)).length); koerperform('Rolle','zyl',K.verfall(K.textil('Ro',farbe='#5b4a34',ton='#3a2e20',menge=.9),0),(.075,.075,.20),ro+Z(.02,-.03,-.045),(0,math.pi/2,.5),.012,20)
    for i in range(6): koerperform('Inst','zyl',c.st,(.007,.007,.13),ro+Z(-.05+.022*i,-.050+.010*i,.03),(rng.normal(0,.15),rng.normal(0,.15),0),.001,8)
    for i in range(3): koerperform('Amp','zyl',K.licht('Am%d'%i,('#58d6a0','#d6a058','#d65858')[i],1.3),(.016,.016,.05),br+Z(-.075+.024*i,-.158,-.02),None,.004,12)
    # Lupenarm am Kopf
    b=c.kf(-.082,.0,.095); koerperform('Reif','zyl',c.me,(.036,.036,.022),b,(0,math.pi/2,0),.003,18); rohr('Reifen',[c.kf(.088*math.cos(w),-.012+.108*math.sin(w),.108) for w in np.linspace(0,2*math.pi,40,endpoint=False)],.006,c.me,True); j1=c.kf(-.125,-.06,.115); j2=c.kf(-.052,-.165,.085); rohr('Arm',[b,j1],.006,c.st); rohr('Arm',[j1,j2],.005,c.st); koerperform('Gel','kugel',c.ms,(.018,.018,.018),j1,seg=12); q=c.R@Matrix.Rotation(math.pi/2,3,'X')
    for i,(r_,y) in enumerate(((.024,.0),(.019,-.022))): rohr('Fass',ring(c.kf(-.034,-.160+y,.060),r_,r_,q,26),.004,c.ms,True); koerperform('Linse','kugel',K.glas('Li','#2a4a4a',.05),(r_*1.8,r_*1.8,.006),c.kf(-.034,-.160+y,.060),q,seg=18)
    koerperform('Licht','kugel',K.licht('Kalt','#cfeeff',5),(.010,.010,.010),c.kf(-.012,-.155,.090),seg=8); schal(L,K.textil('Mund',farbe='#6d8078',ton='#4a5852',menge=.9,web=400),1,.016)
    return ende_(c,'skin_middleage_asian_female.jpg','#d8bfa6','eyes_darkbrown.png',4,'#1e1814',[],.35,True,.3,((.10,-.05,.08,.09,1,8),),[(*arm(c,'R',.62,.70),3,'kb')],[ma],1200,lambda a,b_: (straehnen(c,'#120e0c',lambda p:p[2]>c.k[2]+.098-.45*max(0,p[1]-c.k[1]+.03) and p[2]>c.k[2]-.01,30000,.075,lambda p,n:Z(-p.x*1.5,1,-.25),kraus=.04,fallen=.4,norm=.05,bueschel=0,grau=.06,dick=.0003),straehnen(c,'#120e0c',lambda p:p[1]>c.k[1]+.05 and c.k[2]+.02<p[2]<c.k[2]+.08,1500,.19,lambda p,n:Z(0,.35,-1),bueschel=20,grau=.12)))
def stulle(waffe=None):
    c=anfang(1,48,.35,.10,.60,.45,{'head/head-triangular':.3,'cheek/l-cheek-volume-decr':1,'cheek/r-cheek-volume-decr':1,'eyes/l-eye-bag-incr':.9,'eyes/r-eye-bag-incr':.9,'eyes/l-eye-scale-incr':.4,'eyes/r-eye-scale-incr':.3,'nose/nose-scale-vert-incr':.5,'neck/neck-scale-horiz-decr':.6,'ears/l-ear-scale-incr':.6,'ears/r-ear-scale-incr':.6},{'spine03':(6,0,0),'spine02':(10,-6,0),'neck01':(12,6,0),'head':(-16,-8,6),'upperleg01.L':(-8,2,1),'upperleg01.R':(4,-2,0),'lowerleg01.L':(14,0,0),'lowerleg01.R':(6,0,0)},(.30,-.20,.10),waffe=waffe); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'male_casualsuit04','#6a5f45',.8,[(br+Z(.1,-.14,.0),.05)]); hose(c,['#3f4236','#33352c','#50482f','#2a2b25'])
    ma=mantel(c,'Kittel',None,mat=K.verfall(K.gummi('Iso','#8a5a1c',.75),.45,[(hu+Z(-.08,-.18,-.12),.06)],kante='#c09050',schlamm=.6,boden=c.bo+.5),saum=.28,fall=.06,dick=.022,aermel=0.,ohne_arm=('L','R'),achsel=.155,schlitz=False,biege=2.,hals=.0,zack=.03,risse=((15,.12),(340,.10),(170,.45),(190,.45),(180,.5)))
    L.schale('Handschuh',c.ko&(np.isin(c.r,[6])|((c.r==5)&(((L.A-L.J['wrist.L____head'])**2).sum(1)<.21**2)|((c.r==5)&(((L.A-L.J['wrist.R____head'])**2).sum(1)<.21**2)))),.006,K.verfall(K.gummi('Hs','#26282a',.55),.2,kante='#5c5c55'),.003); grund(L,'shoes03',c.gu,True); nah=stoffe(L); bv=baum(nah,L); p=gurt('Guertel',bv,hu+Z(0,0,.09),(0,.05,1),.05,c.rm,.004,.006,8)
    for i in(6,16,26,40,58):
        a=p[i]; v=a-hu-Z(0,0,.09); v.z=0; v.normalize(); m=a+v*.040-Z(0,0,.03); q=v.to_track_quat('Z','Y').to_matrix()
        for s in(-1,1): koerperform('Sp','zyl',c.ru,(.075,.075,.005),m+v*s*.020,q,.001,24)
        for k_ in range(4): rohr('Wickel',ring(m+v*(-.013+.0085*k_),.028,.028,q,22),.0050,K.blech('Ku','#8a4a22',.25) if i%4 else c.gs,True)
    brille(L,c.ru,K.glas('Schweiss','#0a120c',.15)); 
    for i in range(3): rohr('Kab',[Z(*x) for x in lauf([p[12+3*i],hu+Z(-.12-.03*i,-.18,-.08-.05*i),p[20+4*i]],16)],.0055,(c.gs,K.gummi('Kr','#7a3a1a',.7))[i%2])
    koerperform('Pruef','wuerfel',c.ge,(.07,.035,.11),br+Z(.07,-.185,-.02),(0,.1,0),.006); koerperform('Anz','wuerfel',K.licht('Gr','#7dff8a',1.6),(.045,.004,.030),br+Z(.07,-.204,.0),(0,.1,0),.001); rohr('Mess',[Z(*x) for x in lauf([br+Z(.09,-.20,-.07),br+Z(.14,-.21,-.16),hu+Z(.15,-.16,.10)],14)],.004,K.gummi('Rt','#8a1f18',.6))
    return ende_(c,'skin_middleage_caucasian_male.jpg','#dcc4b0','eyes_blue.png',9,'#3a2d22',[((-.05,-.08,.0),.022),(tuple(g('upperarm01.L').lerp(g('lowerarm01.L'),.6))+(0,),.05)],.6,True,.35,((-.10,.02,.09,.09,0,10),(.10,-.24,.08,.09,1,-9)),[(c.kl+Z(0,0,.0),c.kl+Z(0,0,.07),4,'kb')],[ma],420,lambda a,b_: (schopf(c,'#1f1812',.050,14000,.112,grau=.1),haare(L,'Stoppel',lambda p:p[1]<c.k[1] and c.k[2]-.09<p[2]<c.k[2]-.004+.5*max(0,p[1]-c.k[1]+.055) and noise.noise(Vector(p)*34)>-.15,5200,.010,K.strang('St','#2a2017',.8,grau=.25),lambda p,n:n+Z(0,0,-.6),.00016)))
def juno(waffe=None):
    c=anfang(0,24,.35,.16,.48,.55,{'nose/nose-hump-incr':.9,'nose/nose-width2-incr':.2,'cheek/l-cheek-bones-incr':.5,'cheek/r-cheek-bones-incr':.5,'head/head-diamond':.35,'eyes/l-eye-bag-incr':.8,'eyes/r-eye-bag-incr':.8,'neck/neck-scale-horiz-decr':.3},{'spine03':(4,0,0),'spine02':(9,5,0),'neck01':(10,0,0),'head':(-10,-8,-4),'upperleg01.L':(-2,-2,1),'upperleg01.R':(2,2,0),'lowerleg01.L':(8,0,0)},(.27,-.17,.08)); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'female_casualsuit02','#5a5a50',.4); hose(c,['#2c3038','#23262c','#3a3634','#1c1e22'],loch=.9)
    pu=K.verfall(K.textil('Pulli',farbe='#5d6a4a',ton='#3f4833',menge=.95,rau=.98,web=170),.9,[(br+Z(.10,-.15,-.12),.05),(g('lowerarm01.R')+Z(-.04,.03,0),.05)],kante='#93a077',grau=.15,schlamm=.2,boden=c.bo+.6); ma=c.L.mantel('Umhang',pu,saum=.40,fall=.05,dick=.034,rest=.22,biege=.3,bilder=60,aermel=1.02,schlitz=False,zack=.028,wand=.006,risse=((50,.05),(200,.07)))
    grund(L,'shoes01',K.oelzeug('Schuh','#3a3228','#1b1712',.9,.6)); nah=stoffe(L); bv=baum(nah,L); gurt('Quer',bv,br,(.55,0,.80),.040,c.rm,.004,.005,12); t=hu+Z(.02,-.235,.13); q=basis((0,-1,.55),(0,0,1)); koerperform('Brett','wuerfel',K.gummi('Tb','#3b3a34',.7),(.30,.018,.12),t,q,.004)
    for i in range(12):
        for j in range(4):
            if rng.random()<.86: koerperform('Taste','wuerfel',K.gummi('T%d'%(i%2),('#6d6854','#4a4a44')[i%2],.6),(.019,.010,.019),t+q@Z(-.129+.0235*i,-.012,-.036+.0235*j),q,.002)
    koerperform('Glimm','kugel',K.licht('Cy','#5fe8e0',4),(.008,.008,.008),t+q@Z(.140,-.012,.050),seg=8); nk=g('neck01')
    for i in range(4): rohr('Kabel',ring(nk+Z(0,-.01,-.012+.013*i),.088+.006*(i%2),.088,L.dreh('neck01'),36,.010,i*2.),.0065,(c.gs,K.gummi('Kr','#8a4a1c',.7),K.gummi('Kg','#8d8468',.7),c.gs)[i],True)
    rohr('Kabel',[Z(*x) for x in lauf([nk+Z(.07,-.07,.0),br+Z(.11,-.21,.02),t+Z(.14,-.0,.0)],20)],.006,c.gs)
    for s in(-1,1): e=c.kf(s*.088,.006,.055); koerperform('Muschel','zyl',c.me,(.075,.075,.032),e,(0,math.pi/2,0),.006,26); koerperform('Polster','zyl',c.gs,(.066,.066,.022),e-Z(s*.018,0,0),(0,math.pi/2,0),.008,24); koerperform('Kn','zyl',c.ms,(.030,.030,.012),e+Z(s*.020,0,0),(0,math.pi/2,0),.002,16)
    rohr('Buegel',[c.kf(.098*math.cos(w),.006,.055+.155*math.sin(w)) for w in np.linspace(.0,math.pi,24)],.008,c.ru); e=c.kf(.105,.01,.03); rohr('Ant',[e,e+Z(.02,.02,.17)],.0025,c.st)
    return ende_(c,'skin_young_caucasian_female.jpg','#dccabc','eyes_grey.png',4,'#4a3a2a',[],.3,True,.45,((-.09,-.05,.08,.09,2,8),(.10,.03,.07,.07,0,-12)),[(*arm(c,'L',.96,1.05),2,'vb')],[ma],900,lambda a,b_: schopf(c,'#3a2817',.13,9500,.098,seite=.2))
def milo(waffe=None):
    c=anfang(1,10,.4,.30,.42,.5,{'eyes/l-eye-scale-incr':.15,'eyes/r-eye-scale-incr':.15,'ears/l-ear-scale-incr':.3,'ears/r-ear-scale-incr':.3},{'spine02':(2,4,0),'head':(-4,-6,4),'upperleg01.L':(-3,4,3),'upperleg01.R':(2,-3,-2),'lowerleg01.L':(6,0,0)},(.20,-.08,-.05)); br,hu,g=c.br,c.hu,c.g; L=c.L; s=c.gross/1.70
    anzug(c,'male_casualsuit04','#6d6147',.5); hose(c,['#4a4a3c','#3a3a32','#5a4a34','#2f302a'],bis=.06,loch=.5,falte=.012)
    ma=mantel(c,'Jacke',['#5c5236','#4c4530','#6b4a2c','#3f3d31'],saum=.36,fall=.10,dick=.020,aermel=.70,offen=.05,rest=.18,zack=.03,voxel=.0105,risse=((60,.08),(150,.10),(240,.09),(320,.06)),loch=.6)
    grund(L,'shoes03',c.gu); nah=stoffe(L); bv=baum(nah,L); r=c.r; og=K.verfall(K.oelzeug('Weste','#a8481a','#6b2a10',.85,.6),.25,kante='#d09060',grau=.1)
    for x in(-1,1):
        for i in range(3): h=bv.ray_cast(br+Z(x*.062*s*1.1,-.5,(.07-.075*i)*s),Z(0,1,0))[0] or br+Z(x*.06,-.12,.05-.07*i); o=koerperform('Polster','wuerfel',og,(.105*s,.05*s,.068*s),h+Z(0,-.014,0),None,.014)
        h=bv.ray_cast(br+Z(x*.07*s,.5,.02*s),Z(0,-1,0))[0]; koerperform('PolsterH','wuerfel',og,(.115*s,.05*s,.20*s),(h or br)+Z(0,.014,0),None,.016)
    gurt('Gurt',bv,br+Z(0,0,-.03*s),(0,.02,1),.022,c.rm,.045*s,.004,14); gurt('Gurt',bv,br+Z(0,0,.055*s),(0,.02,1),.020,c.rm,.045*s,.004,14)
    he=altblech('Helm','#8f8a72',.35); k=c.kf(0,.010,.146*s/ .93); o=koerperform('Helm','kugel',he,(.255,.300,.235),k,c.R@Matrix.Rotation(.16,3,'X'),seg=44)
    def halb(b): bmesh.ops.bisect_plane(b,geom=b.verts[:]+b.edges[:]+b.faces[:],plane_co=(0,0,-.022),plane_no=(0,0,1),clear_inner=True)
    bearb(o,halb); mod(o,'SOLIDIFY',thickness=.006); rauh(o,.006,.06); q=c.R@Matrix.Rotation(.16,3,'X'); rohr('Rand',[k+q@Z(.130*math.cos(w),.152*math.sin(w),-.022) for w in np.linspace(0,2*math.pi,48,endpoint=False)],.008,he,True); koerperform('Lampe','zyl',c.ru,(.045,.045,.04),k+q@Z(0,-.150,.03),q@Matrix.Rotation(math.pi/2,3,'X'),.004,20); koerperform('Birne','kugel',K.licht('Warm','#ffd890',4),(.032,.032,.012),k+q@Z(0,-.172,.03),q@Matrix.Rotation(math.pi/2,3,'X'),seg=16)
    for x in(-1,1): rohr('Kinnriemen',[k+q@Z(x*.118,-.02,-.02),c.kf(x*.078,-.045,-.03),c.kf(x*.02,-.085,-.085)],.0045,c.rm)
    p=gurt('Guertel',bv,hu+Z(0,0,.05),(0,.05,1),.03,c.rm,.004,.004,8); tasche('Tasche',p[10],hu+Z(0,0,.05),(.075,.04,.085),c.G['F'][1],c.me)
    return ende_(c,'skin_young_caucasian_male.jpg','#e8cdb8','eyes_brown.png',4,'#4a3422',[],.0,False,.0,((-.07,-.16,.06,.07,0,8),),[],[ma],500,lambda a,b_: schopf(c,'#3c2a18',.06,4200,.085))
def edda(waffe=None):
    c=anfang(0,55,.50,.30,.72,.48,{'head/head-age-incr':.4,'cheek/l-cheek-bones-incr':.5,'cheek/r-cheek-bones-incr':.5,'nose/nose-scale-vert-incr':.4,'eyes/l-eye-bag-incr':.6,'eyes/r-eye-bag-incr':.6},{'spine02':(3,4,0),'neck01':(4,0,0),'head':(-4,-6,-3),'upperleg01.L':(-4,5,3),'upperleg01.R':(2,-4,-2),'lowerleg01.L':(8,0,0)},(.33,-.14,.08),waffe=waffe); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'female_casualsuit02','#6a6a52',.4); hose(c,['#4b4a36','#3b3b2c','#5a5034','#2f3026'])
    ma=mantel(c,'Kittel',None,mat=K.textil('Segel',farbe='#7c7a5a',ton='#56583e',menge=1,rau=.95,web=260),saum=.30,fall=.12,dick=.018,aermel={'L':.80,'R':.74},offen=.015,biege=.6,stellen=[(br+Z(.14,-.08,-.15),.06),(hu+Z(-.16,-.05,-.1),.06)],kante='#a8a47c')
    grund(L,'shoes03',c.gu,True); nah=stoffe(L); bv=baum(nah,L); p=gurt('Guertel',bv,hu+Z(0,0,.10),(0,.05,1),.055,c.rm,.004,.006,8); gr=K.verfall(K.textil('Tb',farbe='#5b5236',ton='#3b3624',menge=1),0)
    for i in(9,27,45): tasche('Tasche',p[i],hu+Z(0,0,.10),(.10,.055,.10),gr); a=p[i]; v=a-hu-Z(0,0,.1); v.z=0; v.normalize(); setzling(a+v*.03+Z(0,0,.02),.8)
    a=p[18]; koerperform('Schere','wuerfel',c.st,(.020,.010,.16),a+Z(0,-.02,-.06),(0,.15,0),.002)
    # Glasroehren mit Setzlingen auf dem Ruecken
    Rb=c.Rb; D=br+Rb@Z(0,.20,.08); koerperform('Trag','wuerfel',c.ru,(.36,.03,.42),D-Rb@Z(0,.04,0),Rb,.006); gl=K.glas('Rohrglas','#5f8a6a',.08)
    for i in range(4):
        m=D+Rb@Z(-.135+.09*i,.02,.02*(i%2)); gm=K.Mat('Gl%d'%i); b=gm.b; b.inputs['Transmission Weight'].default_value=.0; b.inputs['Alpha'].default_value=1; koerperform('Erde','zyl',K.oelzeug('Erde','#2a1d12','#150e08',.9,.9),(.070,.070,.12),m-Rb@Z(0,0,.16),Rb,.004,20); koerperform('Deckel','zyl',c.ms,(.080,.080,.025),m+Rb@Z(0,0,.235),Rb,.003,22); koerperform('Boden','zyl',c.ms,(.080,.080,.025),m-Rb@Z(0,0,.225),Rb,.003,22)
        for j in range(4): w=j*math.pi/2+.4; rohr('Kaefig',[m+Rb@Z(.037*math.cos(w),.037*math.sin(w),-.22),m+Rb@Z(.037*math.cos(w),.037*math.sin(w),.23)],.0030,c.st)
        setzling(m-Rb@Z(0,0,.10),1.5)
    koerperform('Glimm','wuerfel',K.licht('Wuchs','#d65fff',2.2),(.33,.010,.012),D+Rb@Z(0,-.012,.25),Rb,.002)
    for s in(-1,1): traeger('Traeger',bv,br+Z(s*.10,0,.05),(1,0,0),.036,c.rm,br.z-.04)
    # Imkerhut mit zurueckgeschlagenem Schleier
    stroh=K.verfall(K.textil('Stroh',farbe='#8f8052',ton='#665936',menge=.9,rau=.95,web=120),.5,kante='#b8a878'); k=c.kf(0,.0,.145); q=c.R@Matrix.Rotation(-.10,3,'X'); V=[];F=[]
    for i,(ra,z) in enumerate(((.02,.092),(.055,.090),(.082,.070),(.092,.020),(.098,.004),(.150,-.004),(.205,-.020))):
        for j in range(40): w=j*math.pi/20; n_=1+.05*noise.noise(Vector((math.cos(w)*2,math.sin(w)*2,i))); V.append(tuple(k+q@Z(ra*n_*math.cos(w),ra*1.15*n_*math.sin(w),z+(.02*noise.noise(Vector((math.cos(w)*1.5,math.sin(w)*1.5,9))) if i>4 else 0))))
    for i in range(6):
        for j in range(40): F.append((i*40+j,(i+1)*40+j,(i+1)*40+(j+1)%40,i*40+(j+1)%40))
    F.append(tuple(range(40))); m=bpy.data.meshes.new('Hut'); m.from_pydata(V,[],F); o=obj('Hut',m); o.data.materials.append(stroh); mod(o,'SOLIDIFY',thickness=.006); mod(o,'SUBSURF',levels=1,render_levels=1); glatt(o); rohr('Hutband',[k+q@Z(.096*math.cos(w),.110*math.sin(w),.012) for w in np.linspace(0,2*math.pi,40,endpoint=False)],.008,c.rm,True)
    netz_=K.textil('Schleier',farbe='#3a3d30',ton='#262920',menge=.5,web=200); s=K._mat(netz_); w_=s.add('ShaderNodeTexWave',bands_direction='Z'); w_.inputs['Scale'].default_value=55; s.link(s.koord(),w_.inputs['Vector']); w2=s.add('ShaderNodeTexWave',bands_direction='X'); w2.inputs['Scale'].default_value=55; s.link(s.koord(),w2.inputs['Vector']); mx=s.rechne('MAXIMUM',w_.outputs['Fac'],w2.outputs['Fac']); s.link(s.rechne('GREATER_THAN',mx,.72),s.b.inputs['Alpha']); V=[];F=[]
    for i in range(9):
        for j in range(33): w=math.pi*(-.12+1.24*j/32); t=i/8; ra=.200-.045*t+.012*math.sin(w*9)*t; V.append(tuple(k+q@Z(ra*math.cos(w),ra*1.12*math.sin(w),-.018)-Z(0,-.02*t,.26*t)))
    for i in range(8):
        for j in range(32): F.append((i*33+j,i*33+j+1,(i+1)*33+j+1,(i+1)*33+j))
    m=bpy.data.meshes.new('Schleier'); m.from_pydata(V,[],F); o=obj('Schleier',m); o.data.materials.append(netz_); glatt(o)
    return ende_(c,'skin_old_caucasian_female.jpg','#d3b698','eyes_green.png',9,'#6b6356',[],.45,True,.05,((-.11,-.05,.09,.10,1,8),(.11,-.22,.09,.09,0,-10)),[(*arm(c,'R',.84,1.0),3,'vb')],[ma],900,lambda a,b_: straehnen(c,'#6b5a42',lambda p:p[2]>c.k[2]+.02 and p[1]>c.k[1]-.02 and p[2]<c.k[2]+.13,7000,lambda p:.16+.06*noise.noise(Vector(p)*30),lambda p,n:Z(p.x*4,.3,-1)+n*.2,grau=.4,bueschel=60))
def setzling(p,gr=1.):
    gn=chitin('Blatt','#3f5a26','#26380f','#7a8a4a',.6,.2) if 'Blatt' not in bpy.data.materials else bpy.data.materials['Blatt']; rohr('Stiel',[p,p+Z(.004,0,.05*gr),p+Z(-.004,.004,.10*gr)],.0028*gr,gn)
    for i in range(5): w=i*2.4; h=p+Z(0,0,(.035+.016*i)*gr); d=Z(math.cos(w),math.sin(w),.35).normalized(); s=d.cross(Z(0,0,1)).normalized(); l=.040*gr; platte_=[h,h+d*l*.5+s*l*.24,h+d*l,h+d*l*.5-s*l*.24]; me=bpy.data.meshes.new('Bl'); me.from_pydata([tuple(x) for x in platte_],[],[(0,1,2,3)]); o=obj('Bl',me); o.data.materials.append(gn); mod(o,'SOLIDIFY',thickness=.0012)
def gaertner(waffe=None):
    c=anfang(1,36,.55,.24,.52,.48,{'cheek/l-cheek-volume-decr':.6,'cheek/r-cheek-volume-decr':.6,'nose/nose-width2-incr':.4,'eyes/l-eye-bag-incr':.6,'eyes/r-eye-bag-incr':.6},{'spine02':(4,-4,0),'neck01':(5,0,0),'head':(-5,6,0),'upperleg01.L':(-5,5,4),'upperleg01.R':(3,-5,-3),'lowerleg01.L':(9,0,0)},(.34,-.15,.06),waffe=waffe); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'male_casualsuit02','#6b6a4c',.9,[(br+Z(-.1,-.15,.03),.06)]); hose(c,['#46472f','#383a28','#55492c','#2a2c20'],bis=.10)
    ma=mantel(c,'Weste',['#5c6636','#4a5430','#6a6238','#3b4228'],saum=.44,fall=.05,ohne_arm=('L','R'),achsel=.155,dick=.018,offen=.04,muster=5.2,kante='#a3a878'); grund(L,'shoes03',c.gu,True); nah=stoffe(L); bv=baum(nah,L); p=gurt('Guertel',bv,hu+Z(0,0,.09),(0,.05,1),.05,c.rm,.004,.006,8)
    for i in(10,30): tasche('Tasche',p[i],hu+Z(0,0,.09),(.10,.055,.11),c.G['F'][1],c.me); setzling(Vector(p[i])+Z(0,-.04,.02),.9)
    ko=p[46]; v=ko-hu-Z(0,0,.09); v.z=0; v.normalize(); m=ko+v*.075-Z(0,0,.09); koerperform('Kanne','zyl',c.ge,(.13,.13,.15),m,None,.008,28); rohr('Tuelle',[m+v*.05-Z(0,0,.04),m+v*.13+Z(0,0,.03),m+v*.17+Z(0,0,.09)],.011,c.ge); rohr('Henkel',[Z(*x) for x in lauf([m+Z(-.05,0,.07),m+Z(0,0,.14),m+Z(.05,0,.07)],12)],.006,c.ru)
    netzt=K.verfall(K.textil('Netztuch',farbe='#59603a',ton='#3d4228',menge=1,web=90),1.1,kante='#8a9060'); schal(L,netzt,3,.020); b=koerperform('Beanie','kugel',K.verfall(K.textil('Muetze',farbe='#4f5a34',ton='#363e24',menge=.95,rau=.98,web=140),.5,kante='#8a9060'),(.186,.226,.170),c.kf(0,.010,.118),c.R,seg=36); rauh(b,.014,.05); koerperform('Blattz','wuerfel',c.ms,(.05,.004,.06),br+Z(.09,-.19,.10),(0,.2,0),.002)
    return ende_(c,'skin_middleage_african_male.jpg','#c9b09a','eyes_darkbrown.png',12,'#17110d',[((.05,-.06,.0),.02)],.4,True,.05,((-.10,-.10,.09,.10,0,8),(.11,.02,.07,.08,2,-10)),[(*arm(c,'L',.84,1.0),4,'vb'),(c.kl+Z(0,0,.0),c.kl+Z(0,0,.07),4,'vb')],[ma],900,lambda a,b_: haare(L,'Bart',lambda p:p[1]<c.k[1]+.004 and p[2]<c.k[2]-.014+.75*max(0,p[1]-c.k[1]+.055) and p[2]>c.k[2]-.09,9000,.018,K.strang('B','#120d0a',.85,grau=.15),lambda p,n:n+Z(0,-.1,-.5),.00018,.5,.7))
def frau(waffe=None):
    c=anfang(0,31,.45,.18,.55,.55,{'cheek/l-cheek-bones-incr':.6,'cheek/r-cheek-bones-incr':.6,'cheek/l-cheek-volume-decr':.6,'cheek/r-cheek-volume-decr':.6,'eyes/l-eye-bag-incr':.6,'eyes/r-eye-bag-incr':.6,'mouth/mouth-scale-horiz-incr':.3},{'spine02':(4,-6,0),'neck01':(5,0,0),'head':(-5,8,0),'upperleg01.L':(-6,6,4),'upperleg01.R':(4,-4,-3),'lowerleg01.L':(12,0,0)},(.30,-.14,.08)); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'female_casualsuit02','#5c5647',.6); hose(c,['#3a3630','#2d2b28','#4b3f31','#25231f'],rechts=.16)
    ma=mantel(c,'Umhang',['#7a4a26','#5f3c22','#4c4638','#6b5a34'],saum=.34,fall=.16,dick=.022,aermel={'L':.60,'R':.52},offen=.03,rest=.14,biege=.45,stellen=[(br+Z(.13,-.1,-.1),.06)]); grund(L,'shoes03',c.gu); nah=stoffe(L); bv=baum(nah,L); gurt('Quer',bv,br,(.62,0,.76),.045,c.rm,.005,.005,12); q,_=umlauf(bv,hu+Z(0,0,.08),(0,.05,1),.006,90,glaett=6); seil(q,.008,c.G['hanf'],True); tasche('Tasche',Vector(min(q,key=lambda a:(a-hu-Z(.2,-.1,.08)).length)),hu+Z(0,0,.08),(.16,.08,.17),K.verfall(K.textil('Beutel',farbe='#5a4c38',ton='#3c3325',menge=.9),0),c.me)
    for i in range(5): q,_=umlauf(bv,br+Z(0,0,.02+.008*i),(-.55,0,.80),.012+.010*(i%2),70,glaett=12); q=[a+Z(noise.noise(a*9+Z(i,0,0))*.018,0,noise.noise(a*7+Z(0,i,0))*.022) for a in q]; rohr('Kabel',q,.0070,(c.gs,K.gummi('Kb','#7a5a2c',.7))[i%2],True)
    schal(L,K.verfall(K.textil('Schal',farbe='#4a4c44',ton='#30322c',menge=.95,rau=.97,web=320),0,grau=.2),3,.020); koerperform('Kugel','kugel',c.st,(.032,.032,.032),br+Z(.08,-.17,.14),seg=14); e=c.kf(-.092,-.01,.052); koerperform('Ohr','wuerfel',c.me,(.018,.045,.055),e,c.R,.004); koerperform('Glimm','kugel',K.licht('Cy','#5fe8e0',4),(.008,.008,.008),e+Z(-.008,-.02,.01),seg=8); rohr('Dr',[e+Z(0,.01,-.02),c.kf(-.08,.03,-.02),g('neck01')+Z(-.06,.04,.02)],.0035,c.gs)
    return ende_(c,'skin_middleage_african_female.jpg','#cdb49c','eyes_brown.png',4,'#17110d',[],.45,True,.05,((-.10,-.08,.09,.10,2,8),(.09,-.2,.08,.09,0,-12)),[(*arm(c,'R',.70,.95),5,'vb')],[ma],1200,lambda a,b_: straehnen(c,'#17110d',lambda p:p[2]>c.k[2]+.095-.45*max(0,p[1]-c.k[1]+.03) and p[2]>c.k[2]-.01,9000,lambda p:.12+.05*noise.noise(Vector(p)*30),lambda p,n:Z(p.x*5,.7,-.2)+n*.4,.0003,.6,.9,46,.06))
def mann(waffe=None):
    c=anfang(1,43,.68,.34,.55,.42,{'head/head-square':.3,'nose/nose-hump-incr':.5,'cheek/l-cheek-volume-decr':.5,'cheek/r-cheek-volume-decr':.5,'eyes/l-eye-bag-incr':.7,'eyes/r-eye-bag-incr':.7},{'spine03':(4,0,0),'spine02':(8,5,3),'neck01':(8,0,-3),'head':(-10,-6,0),'upperleg01.L':(-5,6,4),'upperleg01.R':(3,-6,-4),'lowerleg01.L':(10,0,0)},(.36,-.15,.05)); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'male_worksuit01','#5c5646',.7,[(c.kl+Z(0,-.08,.03),.08),(c.kr+Z(0,-.08,-.02),.05)]); ma=mantel(c,'Jacke',['#5b4a30','#4b4334','#6b4a2a','#3b3a32'],saum=.45,fall=.05,dick=.020,aermel={'L':.62,'R':.80},offen=.05,stellen=[(br+Z(-.14,-.09,-.05),.06)]); grund(L,'shoes03',c.gu,True,K.oelzeug('Hand','#4a3423','#2d2119')); nah=stoffe(L); bv=baum(nah,L)
    sh=g('upperarm01.L').lerp(g('neck01'),.35)+Z(.01,.0,.03)
    for i in range(9): q=ring(sh+Z(-.10+.0,.0,-.15)+Z(.007*(i%3),.0,.0),.165+.010*(i%4),.225+.012*(i%3),Matrix.Rotation(.62,3,'Y')@Matrix.Rotation(math.pi/2,3,'Y')@Matrix.Rotation(math.pi/2,3,'Z'),52,.010,i*1.7); q=[a+Z(.012*(i%3)-.012,0,0) for a in q]; rohr('Kabel',q,.0105,(c.gs,K.gummi('Kr','#7a4320',.7),K.gummi('Kg','#6d6854',.7))[i%3],True)
    p=gurt('Guertel',bv,hu+Z(0,0,.09),(0,.05,1),.05,c.rm,.004,.006,8); tasche('Tasche',p[10],hu+Z(0,0,.09),(.10,.055,.12),c.G['F'][0],c.me); koerperform('Zange','wuerfel',c.ru,(.03,.015,.17),Vector(p[24])+Z(-.02,-.02,-.05),(0,.1,0),.003); koerperform('Kugel','kugel',c.st,(.032,.032,.032),br+Z(-.08,-.19,.12),seg=14); schal(L,K.verfall(K.textil('Schal',farbe='#5b3a2a',ton='#3b261c',menge=.95,rau=.97,web=320),0,grau=.2),2,.019); b=koerperform('Beanie','kugel',K.verfall(K.textil('Muetze',farbe='#3f4038',ton='#2a2b26',menge=.95,rau=.98,web=140),.5,kante='#7a7a68'),(.188,.228,.165),c.kf(0,.010,.120),c.R,seg=36); rauh(b,.014,.05)
    return ende_(c,'skin_middleage_caucasian_male.jpg','#d6b8a0','eyes_brown.png',12,'#3a2d22',[((-.055,-.06,.02),.022)],.6,True,.15,((-.11,-.10,.09,.10,1,8),(.0,-.24,.09,.09,2,-8)),[(c.kr+Z(0,0,.0),c.kr+Z(0,0,.07),4,'kb')],[ma],900,lambda a,b_: haare(L,'Bart',lambda p:p[1]<c.k[1]+.004 and p[2]<c.k[2]-.014+.75*max(0,p[1]-c.k[1]+.055) and p[2]>c.k[2]-.09 and noise.noise(Vector(p)*34)>-.25,9500,.028,K.strang('B','#2c2016',.85,grau=.22),lambda p,n:n*.7+Z(0,-.1,-.8),.0002,.3,.8))
ALLE=('hatice','zange','linh','stulle','juno','milo','edda','gaertner','frau','mann')
if __name__=='__main__':
    for n in sys.argv[1:]:
        t=time.time(); L=globals()[n](); print(n,'gebaut',time.time()-t,flush=True); strippe2.bilder(L,n+'2',kurz=True); print('FERTIG',n,time.time()-t,flush=True)
