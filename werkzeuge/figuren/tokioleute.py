"""Die Tokioter im Endzeit-Look: die fuenfzehn von frueher neu gebaut, sechzehn neue Leute und zwei Roboter. Jede Person: anfang_() -> eigene Stuecke -> ende_()"""
from leute import *; import leute as LE
_form=B_.form
def anfang_(ge,alter,mus,gew,gr,prop,extra=None,po=None,links=(.32,-.16,.06),rechts=None,waffe=None,volk=.86):
    """wie anfang(), Gesichtsform ueberwiegend ostasiatisch"""
    B_.form=lambda *a,**k:_form(*a,volk={'asian':volk,'caucasian':1-volk},**k)
    try: return anfang(ge,alter,mus,gew,gr,prop,extra or {},{**STAND,**(po or {})},links,rechts,waffe)
    finally: B_.form=_form
def drehkoerper(name,profil,mat,ort,R,seg=48,dick=.004):
    """Rotationskoerper aus (Radius,Hoehe)-Punkten"""
    b=bmesh.new(); ri=[[b.verts.new((r*math.cos(2*math.pi*i/seg),r*1.12*math.sin(2*math.pi*i/seg),z)) for i in range(seg)] for r,z in profil]
    for a,c in zip(ri,ri[1:]):
        for i in range(seg): b.faces.new((a[i],a[(i+1)%seg],c[(i+1)%seg],c[i]))
    bmesh.ops.recalc_face_normals(b,faces=b.faces); me=bpy.data.meshes.new(name); b.to_mesh(me); b.free(); o=obj(name,me); o.data.materials.append(mat); o.location=ort; o.rotation_euler=R.to_euler(); mod(o,'SOLIDIFY',thickness=dick,offset=0); glatt(o,60); return o
def kegelhut(c,farbe='#8a7348',ton='#54421f',r=.27,h=.15,kipp=-.10,hoch=.150):
    m=K.verfall(K.textil('Stroh',farbe=farbe,ton=ton,menge=1,rau=.98,web=60),.35,kante='#c8b07a'); R=c.R@Matrix.Rotation(kipp,3,'X'); o=drehkoerper('Hut',[(r,0),(r*.97,.006),(r*.62,h*.42),(r*.28,h*.80),(.012,h)],m,c.kf(0,.006,hoch-.03),R); rauh(o,.006,.05)
    for k in(.97,.70,.42): rohr('Hut',[c.kf(0,.006,hoch-.03)+R@Z(r*k*math.cos(w),r*1.12*k*math.sin(w),h*(1-k)*1.03+.006) for w in np.linspace(0,2*math.pi,48,endpoint=False)],.0035,c.G['hanf'],True)
    for s in(-1,1): rohr('Kinnband',[c.kf(s*.10,.0,hoch-.02),c.kf(s*.083,-.02,.0),c.kf(s*.03,-.075,-.055),c.kf(0,-.085,-.062)],.004,c.G['hanf'])
def maske(c,farbe='#3a4244',licht_=None):
    m=K.gummi('Mg',farbe,.6); koerperform('Maske','kugel',m,(.115,.095,.10),c.kf(0,-.082,-.012),c.R,seg=30)
    for s in(-1,1): q=c.R@Matrix.Rotation(math.radians(80),3,'X')@Matrix.Rotation(math.radians(-s*38),3,'Y'); koerperform('Filter','zyl',c.me,(.058,.058,.038),c.kf(s*.058,-.115,-.030),q,.004,26); koerperform('Filterk','zyl',c.gs,(.044,.044,.008),c.kf(s*.070,-.132,-.030),q,.001,22); rohr('Maskband',[c.kf(s*.05,-.07,.0),c.kf(s*.088,.0,.012),c.kf(s*.05,.10,.02),c.kf(0,.115,.02)],.006,c.gs)
    if licht_:
        for s in(-1,1): koerperform('Maskl','kugel',K.licht('Mk'+licht_,licht_,4),(.012,.012,.012),c.kf(s*.058,-.137,-.030),seg=10)
def visier(c,farbe,hoch=.066,b=.090):
    m=K.gummi('Vis','#15181a',.35); rohr('Visier',[c.kf(b*math.sin(w),.012-.128*math.cos(w),hoch) for w in np.linspace(-1.5,1.5,22)],.021,m); rohr('Visierl',[c.kf(b*1.10*math.sin(w),.010-.146*math.cos(w),hoch) for w in np.linspace(-.95,.95,18)],.0045,K.licht('Vi'+farbe,farbe,6))
def dutt(c,farbe,ton,ort=(0,.095,.145),gr=(.11,.10,.09),nadel='#8a2a1a'):
    kn=c.kf(*ort); kb=K.gummi('Kb'+farbe,farbe,.75); o=koerperform('Knoten','kugel',kb,gr,kn,seg=20); [rohr('Knoten',[kn+c.R@Z(gr[0]*.50*math.sin(a)*math.cos(b_),gr[1]*.50*math.sin(a)*math.sin(b_),gr[2]*.50*math.cos(a)) for a in [math.pi*.12+math.pi*.72*i/40 for i in range(41)] for b_ in [w0+a*1.6]],min(gr)*.105,kb) for w0 in np.linspace(0,2*math.pi,9,endpoint=False)]
    if nadel:
        hz=K.textil('Nadel',farbe=nadel,ton='#2a120c',menge=.4)
        for i in range(2): rohr('Nadel',[kn+c.R@Z(-.10,.0,.05-.03*i),kn+c.R@Z(.10,-.01,-.02+.05*i)],.0035,hz)
def glatthaar(c,farbe,lang,n=22000,grau=.05,vorn=False,tief=.02,buschel=0,weit=1.0):
    """glattes langes Haar, vorn gescheitelt, das Gesicht bleibt frei; vorn=True: dazu ein kurzer Pony"""
    k=c.k
    def lenk(p,nn):
        x=p.x-k[0]; s=1 if x>0 else -1
        if p.y<k[1]-.015 and p.z>k[2]+.08: f=min(1,.16/lang) if not callable(lang) else 1; return Z(s*(.25+.55*f)+x*3*f,.25+.2*f,-.60-.25*(1-f))+nn*.08
        f=min(1,.16/lang) if not callable(lang) else 1; return Z(x*2.6*weit*f,.25*f if p.z>k[2]+.10 else .04,-1.)+nn*.10*f
    straehnen(c,farbe,lambda p:p[2]>k[2]+tief+.055*(p[1]<k[1]-.03) and (p[1]>k[1]-.030 or p[2]>k[2]+.118),n,lang,lenk,kraus=.02,fallen=.95,norm=.30,bueschel=buschel,grau=grau,dick=.0003)
    if vorn: straehnen(c,farbe,lambda p:p[2]>k[2]+.120 and p[1]<k[1]-.035 and abs(p[0]-k[0])<.062,5000,.044,lambda p,nn:Z((p.x-k[0])*1.2,-.55,-.85)+nn*.08,kraus=.01,fallen=1.,norm=.15,bueschel=0,grau=grau,dick=.0003)
def zurueck(c,farbe,grau=.1,n=24000,lang=.042):
    k=c.k; straehnen(c,farbe,lambda p:p[2]>k[2]+.098-.45*max(0,p[1]-k[1]+.03) and p[2]>k[2]-.01,n,lang,lambda p,nn:Z(-p.x*1.3,1.1,-.08),kraus=.02,fallen=.35,norm=.05,bueschel=0,grau=grau,dick=.0003)
def bart_(c,farbe,lang=.05,grau=.4,schnauz=True):
    k=c.k; haare(c.L,'Bart',lambda p:p[1]<k[1]+.004 and p[2]<k[2]-.012+.75*max(0,p[1]-k[1]+.055) and p[2]>k[2]-.09,11000,lang,K.strang('Ba'+farbe,farbe,.85,grau=grau),lambda p,n:n*.4+Z(0,-.1,-1.),.0002,.4,.9)
    if schnauz: haare(c.L,'Schnauz',lambda p:p[1]<k[1]-.075 and k[2]-.036<p[2]<k[2]-.018 and abs(p[0]-k[0])<.036,5000,.035,K.strang('Sz'+farbe,farbe,.7,grau=grau),lambda p,n:Z((p.x-k[0])*50,-.25,-.5),.00022,.2,.6)
def kanzug(c,*a,**k): c.bo-=.48; anzug(c,*a,**k); c.bo+=.48
def schlank(c,r=.21):
    """Suchbaum nur aus dem Rumpf, ohne weite Aermel"""
    d=bpy.context.evaluated_depsgraph_get(); vs=[]; fs=[]; a,b=c.hu,c.br
    for o in stoffe(c.L):
        e=o.evaluated_get(d); me=e.to_mesh(); n=len(vs); q=[o.matrix_world@v.co for v in me.vertices]; vs+=q; ok=[]
        for p in q: t=max(0,min(1.6,(p.z-a.z)/(b.z-a.z))); m=a.lerp(b,t); ok.append(math.hypot(p.x-m.x,(p.y-m.y)*.8)<r+max(0,a.z-p.z)*.5)
        fs+=[[n+i for i in f.vertices] for f in me.polygons if all(ok[i] for i in f.vertices)]; e.to_mesh_clear()
    from mathutils.bvhtree import BVHTree
    return BVHTree.FromPolygons(vs,fs)
def anlegen(bv,a,b,n=16,ab=.010):
    """Schnur von a nach b, vorn auf den Stoff gelegt"""
    p=[]
    for t in np.linspace(0,1,n): q=a.lerp(b,t); h=bv.ray_cast(Z(q.x,q.y-.6,q.z),Z(0,1,0))[0]; p.append((h if h is not None and abs(h.y-q.y)<.16 else q)-Z(0,ab,0))
    return p
def kimono(c,farbe,ton,obi,obit,saum=.10,stellen=(),aermel=.86,boden=-.12,fall=.05):
    st=K.verfall(K.textil('Kimono',farbe=farbe,ton=ton,menge=.95,rau=.93,web=220),.55,list(stellen),kante='#b8a888',schlamm=.5,boden=c.bo+boden); ma=c.L.mantel('Kimono',st,saum=saum,fall=fall,dick=.024,rest=.10,biege=.7,bilder=62,aermel={'L':aermel,'R':aermel} if not isinstance(aermel,dict) else aermel,zack=.02,offen=.0,schlitz=False,wand=.004,risse=((60,.10),(200,.12),(300,.08)))
    ob=K.verfall(K.textil('Obi',farbe=obi,ton=obit,menge=.9,rau=.9,web=120),.25); c.bv=schlank(c)
    for i in range(3): gurt('Obi',c.bv,c.hu+Z(0,0,.15+.045*i),(0,.03,1),.052,ob,.012,.006,14)
    kn=c.hu+Z(0,0,.20); h=c.bv.ray_cast(kn+Z(0,.8,0),Z(0,-1,0))[0]; kn=(h if h is not None else kn+Z(0,.16,0))+Z(0,.020,0); o=koerperform('Obiknoten','wuerfel',ob,(.20,.075,.16),kn,c.Rb,.02); rauh(o,.008,.05); se=K.textil('Kordel',farbe='#b8a060',ton='#7a6430',menge=.6); gurt('Kordel',c.bv,c.hu+Z(0,0,.19),(0,.03,1),.012,se,.022,.006,14)
    # Kragen ueber Kreuz
    kr=K.verfall(K.textil('Kragen',farbe=obit,ton=ton,menge=.8,rau=.95,web=200),.2); n0=c.g('neck01')
    for s in(-1,1): rohr('Kragen',[n0+Z(s*.055,.05,.02)]+anlegen(c.bv,n0+Z(s*.070,-.05,-.02),c.br+Z(-s*.055,-.15,-.06),12,.004),.008,kr)
    return ma
def lampion_(p,farbe='#ff7a3a',r=.045,kraft=3): koerperform('Lampion','kugel',K.licht('La'+farbe,farbe,kraft),(r*2,r*2,r*2.5),p,seg=18); koerperform('Lampionk','zyl',K.gummi('Gs2','#1b1c1b',.7),(r*1.1,r*1.1,.012),p+Z(0,0,r*1.2),None,.001,16); koerperform('Lampionk','zyl',K.gummi('Gs2','#1b1c1b',.7),(r*1.1,r*1.1,.012),p-Z(0,0,r*1.2),None,.001,16)
H_=dict(y='skin_young_asian_%s.jpg',m='skin_middleage_asian_%s.jpg',o='skin_old_asian_%s.jpg')
haut_=lambda a,g:H_[a]%('male' if g else 'female')
SCHWARZ='#15110f'
# ================= Von frueher
def haruto(waffe=None):
    c=anfang_(1,66,.35,.14,.40,.42,{**AS,'head/head-age-incr':.5},{'spine03':(6,0,0),'spine02':(9,3,0),'neck01':(8,0,0),'head':(-16,-5,0)},(.30,-.18,.10)); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'male_worksuit01','#3f5a78',.6,[(br+Z(.1,-.15,-.1),.05)]); grund(L,'shoes01',K.oelzeug('Schuh','#3a2c22','#1c140e',.9,.6)); schuerze(c,'#4a3524','#241810',.40,bl=[(hu+Z(-.08,-.2,-.05),.05)]); p=guertel(c)
    for i,(l,r_) in enumerate(((.18,.008),(.15,.012),(.20,.007),(.13,.015),(.17,.009))): a=p[9+5*i]; v=raus(c,a); rohr('Werkzeug',[a+v*.03-Z(0,0,l*.6),a+v*.03+Z(0,0,l*.4)],r_,(c.st,c.ru,c.ms)[i%3]); koerperform('Heft','zyl',K.textil('Hz%d'%(i%2),farbe=('#8a2a1a','#6a4a22')[i%2],ton='#2a1a10',menge=.5),(.026,.026,.08),a+v*.03+Z(0,0,l*.4),None,.006,14)
    Rb=c.Rb; D=br+Rb@Z(.02,.17,-.02); we=altblech('Lack','#a8aaa2',.35); rohr('Arm',[D+Rb@Z(-.10,0,-.22),D+Rb@Z(-.02,.03,.02),D+Rb@Z(.10,.02,.22)],.036,we); koerperform('Gelenk','kugel',c.gs,(.085,.085,.085),D+Rb@Z(-.02,.03,.02),seg=20); koerperform('Armhand','wuerfel',we,(.07,.05,.09),D+Rb@Z(.12,.02,.27),Rb,.012)
    for i in range(3): rohr('Finger',[D+Rb@Z(.10+.02*i,.02,.31),D+Rb@Z(.10+.022*i,.0,.37)],.008,c.gs)
    traeger('Traeger',c.bv,br+Z(.09,0,.05),(1,0,0),.036,c.rm,br.z-.06); traeger('Traeger',c.bv,br+Z(-.09,0,.05),(1,0,0),.036,c.rm,br.z-.06)
    brille(L,c.ms,K.glas('Lupe','#5a8a9a',.05),False,r=.023); kegelhut(c,r=.205,h=.115,kipp=-.34,hoch=.165)
    return ende_(c,haut_('o',1),'#d9c4ae','eyes_darkbrown.png',6,'#b8b0a0',[],.3,True,.34,(),[(*arm(c,'R',.84,1.0),4,'vb')],[],500,lambda a,b_: bart_(c,'#c8c2b4',.075,.7))
def goro(waffe=None):
    c=anfang_(1,54,.55,.86,.42,.38,{**AS,'cheek/l-cheek-volume-incr':.6,'cheek/r-cheek-volume-incr':.6,'neck/neck-double-incr':.6,'stomach/stomach-pregnant-incr':.6,'head/head-round':.6},{'spine02':(-3,0,0),'upperleg01.L':(-3,9,7),'upperleg01.R':(3,-9,-7)},(.44,-.15,.05)); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'male_casualsuit02','#a8a290',.5,[(br+Z(.1,-.15,.0),.05)]); hose(c,['#2c3a4a','#22303e','#3a4048','#1a2430']); schuerze(c,'#26405e','#152438',.36,True,[(br+Z(.05,-.2,-.16),.07)]); grund(L,'shoes03',c.gu,True); p=guertel(c); a=p[12]; v=raus(c,a); koerperform('Sieb','zyl',c.st,(.13,.13,.07),a+v*.07-Z(0,0,.22),None,.02,24); rohr('Siebstiel',[a+v*.06-Z(0,0,.19),a+v*.04+Z(0,0,.08)],.007,c.st)
    tu=K.verfall(K.textil('Hachi',farbe='#c8c2b0',ton='#968c74',menge=.9,web=200),.3)
    for i in range(3): rohr('Stirnband',ring(c.kf(0,.004,.088+.014*i),.088,.108,c.R@Matrix.Rotation(-.12,3,'X'),40,.005,i*2.),.011,tu,True)
    koerperform('Knotenb','kugel',tu,(.05,.03,.04),c.kf(.02,-.118,.105),seg=14); pass
    for i in range(2): lampion_(hu+Z(.24,-.02,-.02-.13*i),'#ff6a30',.04)
    return ende_(c,haut_('m',1),'#ddc3ab','eyes_darkbrown.png',12,'#17110d',[((.06,-.05,.0),.02)],.4,True,.34,(),[(*arm(c,'L',.70,.90),4,'vb')],[],600,lambda a,b_: (schopf(c,SCHWARZ,.035,9000,.100,grau=.25),bart_(c,'#1a1412',.026,.3)))
def emi(waffe=None):
    c=anfang_(0,32,.35,.12,.42,.50,{'eyes/l-eye-bag-incr':.4,'eyes/r-eye-bag-incr':.4},{'neck01':(6,0,0),'head':(-4,-8,-4)},(.26,-.20,.16),(-.28,-.22,.10)); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'female_casualsuit02','#4a6a72',.4); hose(c,['#3a3f4a','#2c3038','#4a4450','#22252c']); st=K.verfall(K.textil('Strick',farbe='#a8587a',ton='#74344e',menge=.95,rau=.98,web=150),.7,[(g('lowerarm01.L')+Z(.04,.03,0),.05)],kante='#d890a8',schlamm=.3,boden=c.bo+.5); ma=L.mantel('Strickjacke',st,saum=.36,fall=.08,dick=.030,rest=.14,biege=.4,bilder=60,aermel={'L':1.0,'R':1.0},zack=.03,offen=.06,wand=.006,risse=((60,.08),(200,.12)))
    grund(L,'shoes01',K.oelzeug('Schuh','#6a5a4a','#3a3024',.9,.6)); p=guertel(c,.09,.03)
    for i in range(7): a=p[6+5*i]; v=raus(c,a); koerperform('Filterd','zyl',(c.me,c.st)[i%2],(.055,.055,.03),a+v*.03-Z(0,0,.03),v.to_track_quat('Z','Y').to_matrix(),.004,22)
    t=br+Z(.0,-.215,-.10); q=basis((0,-1,.35),(0,0,1)); koerperform('Rahmen','wuerfel',K.textil('Hz',farbe='#6a4422',ton='#3a2412',menge=.6),(.21,.014,.11),t,q,.004)
    for i in range(9):
        for j in range(4): koerperform('Perle','kugel',K.textil('Pe%d'%(j==0),farbe=('#2a1a12','#a8442a')[j==0],ton='#1a100a',menge=.4),(.017,.017,.014),t+q@Z(-.084+.021*i,-.012,-.036+.019*j+(.008 if (i*7+j)%3 else 0)),q,0,12)
    rohr('Schnur',[Z(*x) for x in lauf([t+q@Z(-.10,0,.05),br+Z(-.08,-.13,.14),g('neck01')+Z(0,.07,.02),br+Z(.08,-.13,.14),t+q@Z(.10,0,.05)],30)],.004,c.G['hanf']); brille(L,c.ms,K.glas('Lupe','#6aa0a0',.05),True,r=.021)
    return ende_(c,haut_('y',0),'#e9d3c2','eyes_darkbrown.png',4,'#1f3a3c',[],.25,True,.2,((-.10,-.06,.07,.08,1,8),),[(*arm(c,'R',.9,1.02),3,'vb')],[ma],600,lambda a,b_: glatthaar(c,'#1f5a60',.17,24000,vorn=True,tief=.0))
def okabe(waffe=None):
    c=anfang_(1,58,.30,.62,.40,.38,{**AS,'cheek/l-cheek-volume-incr':.4,'cheek/r-cheek-volume-incr':.4,'mouth/mouth-angles-down':.3},{'spine02':(-2,3,0),'head':(-2,6,4)},(.34,-.24,.20),(-.38,-.14,.05)); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'toigo_male_double-breasted_suit','#a8883a',.35,[(br+Z(-.12,-.12,-.05),.04)]); grund(L,'shoes01',K.oelzeug('Schuh','#4a2418','#1c0c08',.6,.35)); p=guertel(c,.07,.04)
    gr=K.oelzeug('Ordner','#2f6a3a','#17381e',.5,.5); koerperform('Ordner','wuerfel',gr,(.07,.25,.31),g('wrist.L')+Z(-.05,-.02,.03),(.25,.35,.1),.006); koerperform('Blaetter','wuerfel',K.textil('Pap',farbe='#c0b698',ton='#8a805f',menge=.7,web=30),(.052,.24,.30),g('wrist.L')+Z(-.05,-.03,.03),(.25,.35,.1),.002)
    r_=hu+Z(-.19,-.13,-.02); rohr('Ring',ring(r_,.045,.045,Matrix.Rotation(math.pi/2,3,'X'),30),.004,c.ms,True)
    for i in range(11): w=-math.pi*(.05+.09*i); a=r_+Z(.045*math.cos(w),-.004*(i%3),.045*math.sin(w)); rohr('Schluessel',[a,a+Z(.02*math.cos(w),0,-.075)],.0045,(c.ms,c.st,c.ru)[i%3]); koerperform('Bart_','wuerfel',(c.ms,c.st,c.ru)[i%3],(.016,.004,.014),a+Z(.02*math.cos(w)+.006,0,-.07))
    koerperform('Schlips','wuerfel',K.verfall(K.textil('Schlips',farbe='#5a2a5a',ton='#341834',menge=.9),.3),(.055,.012,.28),br+Z(.0,-.168,-.03),(-.05,0,0),.006); koerperform('Traene','kugel',K.glas('Tr','#8ac0d8',.02),(.010,.008,.014),c.kf(.034,-.106,.028),seg=12)
    return ende_(c,haut_('m',1),'#e3cab4','eyes_brown.png',3,'#2a2018',[],.15,False,.34,(),[],[],500,lambda a,b_: zurueck(c,'#201a16',.25,20000,.045))
def hisa(waffe=None):
    c=anfang_(0,71,.35,.50,.26,.40,{**AS,'head/head-age-incr':.6,'head/head-round':.4},{'spine03':(4,0,0),'spine02':(7,0,0),'neck01':(6,0,0),'head':(-12,4,0)},(.32,-.22,.12)); br,hu,g=c.br,c.hu,c.g; L=c.L
    kanzug(c,'mindfront_kimono','#4a3a6a',.3); ma=kimono(c,'#5a4a8a','#3a2f5e','#2f7a78','#cfc6b0',.12,aermel=.70); grund(L,'shoes01',K.textil('Schuh',farbe='#8a6a42',ton='#4a3620',menge=.7)); tu=K.verfall(K.textil('Handt',farbe='#d0c8b4',ton='#9a9078',menge=.8,rau=.99,web=160),.25)
    o=koerperform('Tuch','wuerfel',tu,(.15,.13,.034),c.kf(0,-.012,.205),c.R@Matrix.Rotation(-.1,3,'X'),.018); rauh(o,.006,.04); hb=K.textil('Zeder',farbe='#9a7040',ton='#5a3c1c',menge=.7,web=30); h=g('wrist.L')+Z(.03,-.05,-.16)
    drehkoerper('Eimer',[(.0,-.07),(.080,-.07),(.095,.06),(.088,.06),(.075,-.055)],hb,h,Matrix.Identity(3),dick=.006); rohr('Reif',ring(h+Z(0,0,.02),.094,.105,Matrix.Identity(3),40),.004,c.ms,True); rohr('Eimerg',[h+Z(-.09,0,.05),h+Z(-.06,0,.14),h+Z(.06,0,.14),h+Z(.09,0,.05)],.006,c.G['hanf']); koerperform('Ente','kugel',K.textil('En',farbe='#d8a820',ton='#a87a10',menge=.3),(.07,.055,.05),h+Z(0,-.02,.075),seg=16); koerperform('Ente','kugel',K.textil('En',farbe='#d8a820',ton='#a87a10',menge=.3),(.038,.038,.038),h+Z(-.02,-.03,.11),seg=14)
    for s in(-1,1): rohr('Tasuki',anlegen(c.bv,br+Z(s*.13,-.10,.10),br+Z(-s*.12,-.16,-.12)),.007,K.textil('Ta',farbe='#c0442a',ton='#7a2414',menge=.6))
    return ende_(c,haut_('o',0),'#dfcab5','eyes_darkbrown.png',6,'#a09888',[],.2,False,.34,(),[],[ma],300,lambda a,b_: (zurueck(c,'#b8b2a6',.7),dutt(c,'#b8b2a6','#7a766c',nadel='#2f7a78')))
def jun(waffe=None):
    c=anfang_(1,12,.4,.30,.36,.5,{'eyes/l-eye-scale-incr':.15,'eyes/r-eye-scale-incr':.15},{'spine02':(4,-4,0),'neck01':(8,0,0),'head':(-4,6,-4)},(.22,-.10,-.02)); br,hu,g=c.br,c.hu,c.g; L=c.L; s=c.gross/1.70
    anzug(c,'male_casualsuit04','#3a8a8a',.4); hose(c,['#3a3a4a','#2c2c3a','#4a3a5a','#22222c'],bis=.05,loch=.5,falte=.012); ma=mantel(c,'Hoodie',['#2a9a96','#238480','#c8488a','#1f706e'],saum=.44,fall=.05,dick=.030,aermel=1.05,offen=.02,rest=.16,zack=.02,voxel=.0105,risse=((60,.06),(240,.07)),loch=.5,rau=.95); grund(L,'shoes03',K.textil('Sch',farbe='#c8c0b0',ton='#7a7468',menge=.9))
    o=koerperform('Kapuze','kugel',K.textil('Ka',farbe='#2a9a96',ton='#1a6664',menge=.9,rau=.97,web=160),(.21*s,.17*s,.14*s),g('neck01')+Z(0,.06*s,.02),c.Rb,seg=28); rauh(o,.012,.05); ro=K.licht('Pi','#ff4ad0',5)
    for x in(-1,1): e=c.kf(x*.086,.006,.052); koerperform('Muschel','zyl',c.gs,(.068,.068,.030),e,(0,math.pi/2,0),.006,24); rohr('Muschell',[e+Z(x*.017,.026*math.cos(w),.026*math.sin(w)) for w in np.linspace(0,2*math.pi,20,endpoint=False)],.0028,ro,True)
    rohr('Buegel',[c.kf(.094*math.cos(w),.006,.055+.150*math.sin(w)) for w in np.linspace(.0,math.pi,24)],.009,K.textil('Bu',farbe='#c8488a',ton='#7a2450',menge=.5)); nah=stoffe(L); bv=baum(nah,L); a=hu+Z(-.02,-.17*s,.03); koerperform('Spiel','wuerfel',K.gummi('Sp','#c8a030',.5),(.13,.035,.075),a,(0,0,0),.014); koerperform('Spiels','wuerfel',K.licht('Cy','#5fe8e0',4),(.05,.006,.045),a+Z(0,-.019,.004),None,.002)
    for i,x in enumerate((-.045,.045)): koerperform('Kn','zyl',K.gummi('Kn%d'%i,('#a8281c','#1c1c22')[i],.5),(.022,.022,.010),a+Z(x,-.020,0),(math.pi/2,0,0),.001,14)
    return ende_(c,haut_('y',1),'#ebd6c4','eyes_darkbrown.png',4,'#17110d',[],.0,False,.34,(),[],[ma],300,lambda a,b_: (schopf(c,'#1a1412',.075,9000,.085),haare(L,'Strubbel',lambda p:p[2]>c.k[2]+.12 and abs(p[0]-c.k[0])<.03,2500,.09,K.strang('Pin','#c83a8a',.8),lambda p,n:Z(p.x*4,.1,1.)+n*.6,.0003,.1,.1)))
def sato(waffe=None):
    c=anfang_(1,72,.28,.05,.46,.42,{**AS,'head/head-age-incr':.7,'cheek/l-cheek-volume-decr':.8,'cheek/r-cheek-volume-decr':.8},{'spine03':(7,0,0),'spine02':(10,0,0),'neck01':(10,0,0),'head':(-16,6,0)},(.28,-.18,.10)); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'male_casualsuit02','#6a7a6a',.5); hose(c,['#4a4a44','#3a3a36','#55523f','#2e2d29']); ma=L.mantel('Kittel',K.verfall(K.textil('Kittel',farbe='#b8b8a8',ton='#8a8874',menge=.95,rau=.92,web=300),.75,[(br+Z(.10,-.15,-.15),.05),(hu+Z(-.12,-.15,-.2),.06)],kante='#d8d8c8',blut=[(br+Z(-.06,-.18,-.2),.06)],schlamm=.7,boden=c.bo+.6),saum=.26,fall=.10,dick=.022,rest=.12,biege=.6,bilder=62,aermel={'L':.95,'R':.80},zack=.04,offen=.05,wand=.004,risse=((40,.14),(150,.18),(215,.16),(300,.12)))
    grund(L,'shoes01',K.textil('Socke',farbe='#8a8a7a',ton='#5a5a4a',menge=.9)); maske(c,'#4a5450','#6dff9a'); brille(L,c.st,K.glas('Lese','#a0b8b0',.05),False,r=.020); nah=stoffe(L); bv=baum(nah,L); gurt('Quer',bv,br,(.55,0,.80),.040,c.rm,.004,.005,12); t=hu+Z(.24,.0,.0); koerperform('Koffer','wuerfel',K.oelzeug('Ko','#5a2a1c','#2a120a',.8,.5),(.10,.26,.18),t,None,.014)
    for a,b in((.016,.07),(.07,.016)): koerperform('Kreuz','wuerfel',K.licht('Gr','#6dff9a',3),(.004,a,b),t+Z(.052,0,.0),None,.001)
    rohr('Steto',[Z(*x) for x in lauf([g('neck01')+Z(.07,-.05,.0),br+Z(.07,-.19,-.02),br+Z(.02,-.21,-.14)],16)],.005,c.gs); rohr('Steto',[Z(*x) for x in lauf([g('neck01')+Z(-.07,-.05,.0),br+Z(-.05,-.19,-.02),br+Z(.02,-.21,-.14)],16)],.005,c.gs); koerperform('Stetok','zyl',c.st,(.042,.042,.012),br+Z(.02,-.215,-.16),(math.pi/2,0,0),.002,22)
    return ende_(c,haut_('o',1),'#d9c5b1','eyes_brown.png',11,'#a8a294',[],.3,True,.45,((-.10,.03,.08,.09,1,8),),[(*arm(c,'R',.80,.98),4,'vb')],[ma],700,lambda a,b_: straehnen(c,'#c0bab0',lambda p:p[2]>c.k[2]+.02 and p[2]<c.k[2]+.125 and p[1]>c.k[1]-.03,9000,.06,lambda p,n:Z(p.x*3,.7,-.4)+n*.3,grau=.8,bueschel=60))
def michiko(waffe='stange'):
    c=anfang_(0,47,.45,.30,.52,.50,{**AS,'cheek/l-cheek-bones-incr':.4,'cheek/r-cheek-bones-incr':.4},{'spine02':(-2,0,0),'neck01':(0,0,0),'head':(-3,0,0)},waffe='stange'); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'toigo_female_double-breasted_suit','#2a3a5e',.45,[(g('lowerarm01.L')+Z(.03,.03,0),.04)]); grund(L,'shoes01',K.oelzeug('Schuh','#1c1a18','#0c0b0a',.6,.35)); L.schale('Handschuh',np.isin(c.r,[6])&c.ko,.0025,K.verfall(K.textil('Hds',farbe='#d8d2c0',ton='#a89c80',menge=.9),.3),.002); p=guertel(c,.10,.045); bl=K.textil('Uni',farbe='#2a3a5e',ton='#18233c',menge=.9,rau=.9,web=300)
    muetze(L,bl,K.textil('Band',farbe='#8a2418',ton='#4a100a',menge=.7),K.oelzeug('Sch','#15120f','#080706',.4,.3),abz=c.ms)
    for s in(-1,1):
        sh=g(f'upperarm01.{"L" if s>0 else "R"}'); koerperform('Klappe_','wuerfel',c.ms,(.10,.065,.012),sh+Z(-s*.02,-.005,.075),(0,s*.25,0),.004)
        for i in range(4): koerperform('Knopf','kugel',c.ms,(.020,.012,.020),br+Z(s*.05,-.175-.004*i,.02-.075*i),seg=12)
    rohr('Pfeifk',[Z(*x) for x in lauf([br+Z(.09,-.15,.06),br+Z(.05,-.20,-.05),br+Z(-.05,-.19,.01)],14)],.003,c.ms); koerperform('Pfeife','zyl',c.ms,(.022,.022,.05),br+Z(-.05,-.195,.0),(0,math.pi/2,0),.003,14); a=p[16]; v=raus(c,a); koerperform('Zange_','wuerfel',c.st,(.03,.025,.14),a+v*.03-Z(0,0,.05),None,.006); koerperform('Laterne','zyl',c.ms,(.08,.08,.12),p[52]+raus(c,p[52])*.05-Z(0,0,.10),None,.008,20); koerperform('Laternl','zyl',K.licht('Lg','#6dff7a',4),(.066,.066,.07),p[52]+raus(c,p[52])*.05-Z(0,0,.10),None,.002,18)
    return ende_(c,haut_('m',0),'#e5ceba','eyes_darkbrown.png',8,'#17110d',[],.15,False,.34,(),[],[],300,lambda a,b_: (zurueck(c,SCHWARZ,.15,20000,.045),dutt(c,SCHWARZ,'#100c0a',(0,.10,.055),(.10,.08,.09),None)))
def rika(waffe='axt'):
    c=anfang_(0,44,.95,.40,.70,.55,{'cheek/l-cheek-bones-incr':.6,'cheek/r-cheek-bones-incr':.6,'chin/chin-width-incr':.3,'nose/nose-hump-incr':.2},{'spine02':(-3,4,0),'head':(-6,-8,0),'upperleg01.L':(-5,9,7),'upperleg01.R':(4,-9,-7)},waffe='axt'); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'female_casualsuit02','#3a3a40',.6); hose(c,['#2a2a30','#1f1f24','#3a2a2a','#18181c'],loch=.8); grund(L,'shoes03',c.gu,True,handmat=K.verfall(K.oelzeug('Hs','#2a2220','#120e0c',.7,.5),.3)); ro=altblech('RotL','#a82a1c',.30,.4); r=c.r
    L.schale('Brustplatte',(r==2)&c.ko&(L.A[:,2]>L.J['spine03____head'][2]+.04)&(L.A[:,2]<L.J['neck01____head'][2]-.03),.026,ro,.008,rauh=.004)
    for h in 'LR':
        s=1 if h=='L' else -1; sh=g(f'upperarm01.{h}')
        for i in range(3): o=koerperform('Schulter','kugel',ro if i!=1 else c.ru,(.19-.02*i,.20-.02*i,.11),sh+Z(s*(.02+.045*i),.0,.045-.055*i),(0,s*(.5+.25*i),0),seg=30); mod(o,'SOLIDIFY',thickness=.004)
        q=L.dreh(f'lowerleg01.{h}'); koerperform('Knie','kugel',ro,(.12,.08,.14),g(f'lowerleg01.{h}')+Z(0,-.05,.0),None,seg=24)
        m=(r==5)&c.ko&((L.A[:,0]>0)==(h=='L')); L.schale('Armschiene',m,.014,(c.me,ro)[h=='R'],.005,rauh=.004)
    p=guertel(c,.10,.07); fl=K.verfall(K.textil('Lenden',farbe='#6a1f18',ton='#38100c',menge=1,rau=.95,web=200),.8,kante='#a85040'); koerperform('Lappen','wuerfel',fl,(.20,.012,.44),hu+Z(0,-.19,-.18),(-.06,0,0),.004); koerperform('LappenH','wuerfel',fl,(.24,.012,.46),hu+Z(0,.20,-.18),(.06,0,0),.004)
    for i in range(6): a=p[8+9*i]; v=raus(c,a); koerperform('Schild','wuerfel',(c.ge,c.me,ro)[i%3],(.07,.008,.10),a+v*.03-Z(0,0,.09),v.to_track_quat('Y','Z').to_matrix(),.003)
    koerperform('Glut','kugel',K.licht('Glut','#ff4a2a',5),(.034,.014,.034),br+Z(.07,-.205,-.03),seg=14); brille(L,c.ru,K.glas('Sw','#1a1012',.05),True,r=.030)
    return ende_(c,haut_('m',0),'#d9c1ab','eyes_brown.png',10,'#8a8a88',[((.05,-.08,.05),.03)],.45,True,.34,(),[(*arm(c,'L',.45,.60),3,'vb')],[],300,lambda a,b_: glatthaar(c,'#c0beb8',.30,24000,grau=.5,tief=.0,buschel=140))
def kenta(waffe='messer'):
    c=anfang_(1,23,.40,.12,.62,.48,{**AS},{'spine02':(5,5,0),'neck01':(8,0,0),'head':(-8,-6,4),'upperleg01.L':(-4,3,1)},waffe='messer'); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'male_casualsuit04','#4a5a5e',.6); hose(c,['#3a4048','#2c3036','#4a4438','#23262b']); grund(L,'shoes03',c.gu,True); ro=altblech('RotL','#a8402c',.55); schal(L,K.verfall(K.textil('Rot',farbe='#b0302a',ton='#6a1814',menge=.95,rau=.96,web=160),.5,kante='#e07060'),4,.030); p=guertel(c)
    for h in 'LR':
        s=1 if h=='L' else -1; sh=g(f'upperarm01.{h}'); o=koerperform('Schulter','kugel',(c.ge,ro)[h=='L'],(.26,.25,.16),sh+Z(s*.05,.0,.055),(0,s*.45,0),seg=30); rohr('Schulterg',[sh+Z(-s*.02,-.10,.07),sh+Z(-s*.08,-.13,.0),br+Z(s*.02,-.17,-.04)],.008,c.rm)
    sc=koerperform('Verbot','zyl',altblech('Vs','#a82a1c',.3),(.26,.26,.010),br+Z(0,-.185,-.06),(math.pi/2,0,0),.002,34); koerperform('Verbotb','wuerfel',altblech('Vw','#c8c4b4',.3),(.19,.006,.045),br+Z(0,-.192,-.06),None,.001); q=p[14]; v=raus(c,q); rohr('Schraubz',[q+v*.03-Z(0,0,.13),q+v*.03+Z(0,0,.05)],.010,c.st)
    kegelhut(c,'#7a6a4a','#40341c',r=.235,h=.14,kipp=-.36,hoch=.175)
    return ende_(c,haut_('y',1),'#e3cbb5','eyes_brown.png',4,'#17110d',[((.03,-.09,.0),.018)],.3,True,.2,((-.09,-.10,.07,.08,0,8),),[(*arm(c,'L',.80,.98),4,'vb')],[],300,lambda a,b_: schopf(c,'#1c1512',.09,7000,.075))
def nozomi(waffe=None):
    c=anfang_(0,39,.45,.30,.60,.62,{'cheek/l-cheek-bones-incr':.4,'cheek/r-cheek-bones-incr':.4},{'spine02':(-3,-8,0),'neck01':(2,0,0),'head':(-6,10,5),'upperleg01.L':(-4,6,5),'upperleg01.R':(3,-8,-5)},(.38,-.14,.05),(-.32,-.26,.20)); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'toigo_bodice_dress_with_lace_ruffle_skirt','#8a2a6a',.35); hose(c,['#1c1620','#241c2a','#17121a','#2c2030'],bis=.05,loch=.9,oben=-.02); grund(L,'shoes03',c.gu); G_=altblech('Flitter','#c85aa0',.10,.20); nah=stoffe(L); c.bv=baum(nah,L)
    for i in range(150):
        w=rng.uniform(-1.4,1.4); z=rng.uniform(-.26,.10); a=c.bv.ray_cast(br+Z(math.sin(w)*.6,-math.cos(w)*.6,z),Z(-math.sin(w),math.cos(w),0))
        if a[0] is not None: koerperform('Flitter','zyl',G_,(.014,.014,.003),a[0]+a[1]*.002,a[1].to_track_quat('Z','Y').to_matrix(),0,8)
    pe=K.verfall(K.textil('Boa',farbe='#5a4a7a',ton='#352a4c',menge=.9,rau=1,web=60),.2); sh=[g('upperarm01.L')+Z(.05,.02,-.05),br+Z(.14,.13,.02),br+Z(0,.17,.03),br+Z(-.14,.13,.02),g('upperarm01.R')+Z(-.05,.02,-.05)]; o=rohr('Stola',[Z(*x) for x in lauf(sh,30)],.055,pe)
    h=greife(L,'R'); d=Z(.12,-.55,.80).normalized(); stab('Mikro',h-d*.06,h+d*.09,.013,c.gs); koerperform('Mikrokopf','kugel',c.st,(.052,.052,.058),h+d*.115,seg=20); rohr('Mikrokabel',[Z(*x) for x in lauf([h-d*.06,h-d*.14+Z(0,.05,-.05),hu+Z(-.18,-.12,.10)],16)],.005,c.gs)
    for s in(-1,1): koerperform('Ohrring','kugel',K.licht('Pi','#ff5ab0',3),(.016,.016,.022),c.kf(s*.083,.0,-.002),seg=10); rohr('Ohrdraht',[c.kf(s*.080,.0,.03),c.kf(s*.083,.0,.008)],.0015,c.ms)
    return ende_(c,haut_('m',0),'#edd8c9','eyes_brown.png',6,'#4a2a5a',[],.15,True,.34,(),[(*arm(c,'L',.55,.70),3,'vb')],[],300,lambda a,b_: (zurueck(c,'#7a4a9a',.0),dutt(c,'#7a4a9a','#3f2456',(0,.055,.185),(.16,.15,.12),'#c89a30')))
def ringbew(waffe=None):
    c=anfang_(1,49,.45,.30,.45,.42,{**AS},{'spine02':(4,-3,0),'neck01':(5,0,0),'head':(-8,5,0)},(.32,-.18,.08)); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'male_casualsuit02','#7a7460',.6); hose(c,['#5a4a5a','#46394a','#6a5a50','#382e3c']); ma=L.mantel('Poncho',K.verfall(K.textil('Vorhang',farbe='#4a7a5a',ton='#2c4c36',menge=1,rau=.96,web=90),.7,[(br+Z(.12,-.15,-.15),.05)],kante='#90b890',schlamm=.4,boden=c.bo+.6),saum=.38,fall=.16,dick=.034,rest=.20,biege=.5,bilder=60,aermel={'L':.55,'R':.55},schlitz=False,zack=.05,wand=.005,risse=((50,.12),(130,.14),(230,.16),(310,.12))); grund(L,'shoes01',K.textil('Pant',farbe='#a8587a',ton='#6a3048',menge=.9,rau=.98))
    ka=K.verfall(K.textil('Karte',farbe='#c8b890',ton='#8a7c54',menge=.7,web=30),.2); n=[Z(*x) for x in lauf([g('neck01')+Z(.09,-.05,-.02),br+Z(.08,-.21,-.06),br+Z(0,-.23,-.12),br+Z(-.08,-.21,-.06),g('neck01')+Z(-.09,-.05,-.02)],40)]; rohr('Kartenschnur',n,.003,c.G['hanf'])
    for i in range(5,36,3): koerperform('Karte','wuerfel',ka,(.030,.003,.055),n[i]+Z(0,-.008,-.03),(0,rng.normal(0,.25),0),.001)
    for s in(-1,1): rohr('Haltegriff',ring(hu+Z(s*.20,-.08,.02),.045,.045,Matrix.Rotation(math.pi/2,3,'X'),26),.007,K.gummi('Hg','#c8c0a8',.5),True)
    schal(L,K.verfall(K.textil('Tuch',farbe='#8a7a3a',ton='#554a20',menge=.95),.3),3,.022)
    return ende_(c,haut_('m',1),'#dac3ac','eyes_darkbrown.png',9,'#17110d',[],.35,True,.34,(),[(*arm(c,'R',.88,1.02),3,'vb')],[ma],800,lambda a,b_: (schopf(c,SCHWARZ,.07,8000,.09,grau=.25),haare(L,'Stoppel',lambda p:p[1]<c.k[1]+.0 and c.k[2]-.09<p[2]<c.k[2]-.01,5000,.006,K.strang('St','#2a2420',.8,grau=.3),lambda p,n:n,.00016)))
def nachtlaeufer(waffe=None):
    c=anfang_(0,26,.45,.14,.62,.58,{},{'spine02':(-2,9,0),'neck01':(3,0,0),'head':(-4,-10,-5),'upperleg01.L':(-4,8,6)},(.34,-.14,.06)); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'female_sportsuit01','#2c2c38',.6); hose(c,['#1c1c26','#26263a','#17171f','#3a2a4a'],loch=.9); mt=K.oelzeug('Folie','#5a4a8a','#2a2048',.3,.16); ma=L.mantel('Regenmantel',K.verfall(mt,.5,kante='#b8a0ff',grau=.1,schlamm=.4,boden=c.bo+.6),saum=.34,fall=.12,dick=.032,rest=.13,biege=1.4,bilder=60,aermel=.98,offen=.07,zack=.02,wand=.003,risse=((70,.12),(210,.16),(320,.10))); grund(L,'shoes03',c.gu,True); p=guertel(c,.07,.04); cy=K.licht('Cy','#4ae8ff',5)
    for s in(-1,1): rohr('Saumlicht',[Z(*x) for x in lauf([br+Z(s*.10,-.17,.06),br+Z(s*.085,-.20,-.08),hu+Z(s*.10,-.20,.06)],18)],.005,(cy,K.licht('Pi','#ff4ad0',5))[s>0])
    for h in 'LR': w_=g(f'wrist.{h}'); rohr('Armlicht',ring(w_.lerp(g(f'lowerarm01.{h}'),.25),.036,.036,L.dreh(f'lowerarm01.{h}'),24),.006,cy,True)
    visier(c,'#4ae8ff')
    return ende_(c,haut_('y',0),'#ecd7c9','eyes_ice.png',8,'#3a2050',[],.2,True,.2,((-.09,-.12,.07,.08,0,10),),[(*arm(c,'R',.50,.75),4,'kb')],[ma],200,lambda a,b_: glatthaar(c,'#6a3ab0',.22,24000,grau=.0,vorn=True,tief=.0))
def ronin(waffe='axt'):
    c=anfang_(1,35,.80,.25,.66,.50,{},{'spine02':(3,5,0),'neck01':(6,0,0),'head':(-8,-6,0),'upperleg01.L':(-6,9,7),'upperleg01.R':(5,-9,-7)},waffe='messer'); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'male_casualsuit04','#34363c',.7); hose(c,['#24262c','#1c1e23','#3a2c28','#141519'],loch=.8); grund(L,'shoes03',c.gu,True,handmat=K.verfall(K.oelzeug('Hs','#2a2220','#120e0c',.7,.5),.3)); ma=mantel(c,'Umhang_',['#4a3a30','#3a2c24','#5a2a22','#2c2420'],saum=.34,fall=.12,dick=.030,aermel={'L':.0,'R':.0},offen=.10,ohne_arm=('L','R'),achsel=.16,loch=.95); r=c.r
    for i,h in enumerate('LR'):
        s=1 if h=='L' else -1; sh=g(f'upperarm01.{h}')
        for k in range(3): koerperform('Lamelle','wuerfel',(c.ru,c.me,c.ge)[(k+i)%3],(.17,.15,.012),sh+Z(s*(.035+.035*k),0,.055-.055*k),(0,s*(.45+.28*k),0),.006)
        L.schale('Armschiene',(r==5)&c.ko&((L.A[:,0]>0)==(h=='L')),.013,(c.ru,c.me)[i],.005,rauh=.005); koerperform('Knie','kugel',c.ru,(.11,.07,.13),g(f'lowerleg01.{h}')+Z(0,-.05,0),None,seg=22)
    for i in range(4): koerperform('Brustl','wuerfel',(c.me,c.ru)[i%2],(.27-.02*i,.012,.055),br+Z(0,-.19,-.0-.06*i),(-.08,0,0),.004)
    p=guertel(c,.10,.06); kegelhut(c,'#5a4a38','#2a2014',r=.235,h=.125,kipp=-.26,hoch=.165); maske(c,'#22282a','#ff3a2a')
    for s in(-1,1): koerperform('Linse','kugel',K.licht('Ro','#ff3a2a',5),(.026,.014,.026),c.kf(s*.034,-.112,.058),seg=14)
    return ende_(c,haut_('m',1),'#d5bda5','eyes_darkbrown.png',10,'#17110d',[],.3,True,.34,(),[(*arm(c,'L',.86,1.02),4,'vb')],[ma],700,lambda a,b_: schopf(c,SCHWARZ,.10,6000,.06))
# ================= Neue Leute
def fumiko(waffe=None):
    c=anfang_(0,82,.25,.28,.18,.40,{**AS,'head/head-age-incr':.9,'cheek/l-cheek-volume-decr':.4,'cheek/r-cheek-volume-decr':.4},{'spine03':(9,0,0),'spine02':(11,0,0),'neck01':(8,0,0),'head':(-20,-5,0),'upperleg01.L':(-8,3,2),'lowerleg01.L':(14,0,0),'lowerleg01.R':(7,0,0)},(.13,-.24,.02),(-.13,-.24,.02)); br,hu,g=c.br,c.hu,c.g; L=c.L
    kanzug(c,'mindfront_kimono','#3a5a3a',.3); ma=kimono(c,'#4a6a44','#2c4428','#8a3a22','#c8b890',.09,aermel=.82); we=mantel(c,'Hanten',['#6a3a2a','#55301f','#7a5a2e','#4a2a22'],saum=.50,fall=.06,dick=.046,aermel=.62,offen=.09,muster=7.,biege=1.6); grund(L,'shoes01',K.textil('Tabi',farbe='#c8c0ac',ton='#8a8068',menge=.8)); m=(greife(L,'L')+greife(L,'R'))/2+Z(0,-.03,.035)
    drehkoerper('Schale',[(.0,-.03),(.024,-.03),(.030,-.022),(.046,.03),(.042,.03),(.026,-.018)],K.glas('Kera','#2f6a5a',.25),m,Matrix.Identity(3),28,.003); koerperform('Tee','zyl',K.licht('Tee','#6aa03a',.4),(.080,.088,.002),m+Z(0,0,.020),None,0,22)
    for s in(-1,1): rohr('Kette_',[c.kf(s*.050,-.10,.052),c.kf(s*.088,.0,.04),c.kf(s*.07,.06,.0)],.002,c.ms)
    brille(L,c.ms,K.glas('Lese','#a0b8b0',.05),False,r=.019)
    return ende_(c,haut_('o',0),'#d9c4af','eyes_darkbrown.png',6,'#c0bab0',[],.2,False,.34,(),[],[ma,we],500,lambda a,b_: (zurueck(c,'#d0ccc2',.9),dutt(c,'#d0ccc2','#8a867c',(0,.085,.145),(.10,.09,.085),'#6a2a1a')))
def shun(waffe=None):
    c=anfang_(1,34,.35,.16,.56,.48,{**AS},{'spine02':(5,-4,0),'neck01':(7,0,0),'head':(-6,8,3)},(.30,-.18,.10)); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'male_casualsuit02','#8a9aa0',.4); hose(c,['#3a3a3a','#2c2c2e','#444038','#222222']); schuerze(c,'#2f3a34','#18201c',.44,True); grund(L,'shoes01',K.oelzeug('Schuh','#5a3a24','#2a1a10',.8,.5)); p=guertel(c)
    for i in range(5): rohr('Kabelr',ring(br+Z(.0,.16,-.06)+c.Rb@Z(0,.018*i,0),.13-.006*i,.13,c.Rb@Matrix.Rotation(math.pi/2,3,'X'),40,.008,i),.009,(c.gs,K.gummi('Kr','#8a3a2c',.7),K.gummi('Kb','#2a5a8a',.7))[i%3],True)
    for s in(-1,1): traeger('Traeger',c.bv,br+Z(s*.09,0,.05),(1,0,0),.032,c.rm,br.z-.05)
    a=p[14]; v=raus(c,a); koerperform('Fern','wuerfel',c.gs,(.055,.03,.16),a+v*.03-Z(0,0,.05),None,.008)
    for i in range(6): koerperform('Fernk','zyl',K.licht('Fe%d'%(i%3),('#ff5ab0','#5fe8e0','#ffc04a')[i%3],3),(.010,.010,.006),a+v*.047+Z(-.012+.024*(i%2),0,-.02-.03*(i//2)),v.to_track_quat('Z','Y').to_matrix(),0,10)
    sm=K.textil('Kn',farbe='#e8c030',ton='#a88410',menge=.2); q=br+Z(-.09,-.20,.02); koerperform('Knopf_','zyl',sm,(.055,.055,.008),q,(math.pi/2,0,0),.002,26)
    for x in(-1,1): koerperform('Knopfa','kugel',c.gs,(.007,.004,.012),q+Z(x*.010,-.005,.008),seg=8)
    rohr('Knopfm',[q+Z(.016*math.sin(w),-.006,-.004-.012*math.cos(w)) for w in np.linspace(-1.2,1.2,10)],.0018,c.gs); brille(L,c.gs,K.glas('Lese','#a0b0b8',.05),False,r=.022)
    return ende_(c,haut_('y',1),'#e7d1bc','eyes_brown.png',4,'#17110d',[],.2,False,.34,(),[],[],300,lambda a,b_: schopf(c,'#1f1713',.11,9500,.085,seite=.4))
def yuki(waffe=None):
    c=anfang_(0,29,.40,.20,.52,.56,{},{'spine02':(-1,6,0),'neck01':(2,0,0),'head':(-3,-8,-4)},(.30,-.16,.08)); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'toigo_female_suit','#a82a28',.40,[(g('lowerarm01.R')+Z(-.03,.03,0),.04)]); grund(L,'shoes01',K.oelzeug('Schuh','#1c1614','#0c0a08',.6,.35)); p=guertel(c,.09,.04)
    for i,k in enumerate((12,30,46)):
        a=p[k]; v=raus(c,a); q=v.to_track_quat('Z','Y').to_matrix(); koerperform('Spule','zyl',c.st,(.17,.17,.006),a+v*.02-Z(0,0,.10),q,.001,34); koerperform('Spule','zyl',c.st,(.17,.17,.006),a+v*.05-Z(0,0,.10),q,.001,34); koerperform('Film','zyl',K.gummi('Fi','#1a1412',.25),(.14,.14,.028),a+v*.035-Z(0,0,.10),q,.001,30)
        for j in range(5): w=j*1.257; koerperform('Loch','zyl',c.gs,(.034,.034,.007),a+v*.053-Z(0,0,.10)+q@Z(.048*math.cos(w),.048*math.sin(w),0),q,0,14)
    fi=K.gummi('Fi','#1a1412',.25); gs_=K.textil('Pf',farbe='#a89a70',ton='#6a5e3a',menge=.4); n=[Z(*x) for x in lauf([g('neck01')+Z(.08,-.06,.0),br+Z(.10,-.19,-.05),br+Z(.12,-.20,-.22),hu+Z(.15,-.19,-.05)],30)]
    for s in(-1,1): m=[Z(*x) for x in lauf([g('neck01')+Z(s*.08,-.06,.0),br+Z(s*.09,-.185,-.04),br+Z(s*.10,-.195,-.24)],24)]; [koerperform('Streifen','wuerfel',fi if i%2 else gs_,(.036,.003,.016),m[i],None,0) for i in range(24)]
    schal(L,fi,2,.014); hu_=K.textil('Pill',farbe='#a82a28',ton='#5e1412',menge=.7,web=200); k=c.kf(.02,.0,.166); koerperform('Hut','zyl',hu_,(.13,.14,.055),k,c.R@Matrix.Rotation(-.12,3,'X')@Matrix.Rotation(.18,3,'Y'),.012,34); rohr('Hut',ring(k-Z(0,0,.02),.066,.071,c.R@Matrix.Rotation(-.12,3,'X')@Matrix.Rotation(.18,3,'Y'),36),.005,c.ms,True); koerperform('Taschenl','zyl',c.st,(.03,.03,.15),g('wrist.L')+Z(.0,-.05,-.10),(.3,0,0),.004,18)
    return ende_(c,haut_('y',0),'#edd8c8','eyes_darkbrown.png',4,'#17110d',[],.1,False,.34,(),[],[],300,lambda a,b_: glatthaar(c,SCHWARZ,.13,24000,vorn=True,tief=.0))
def sumi(waffe=None):
    c=anfang_(0,52,.35,.28,.46,.52,{**AS},{'spine02':(3,0,0),'neck01':(5,0,0),'head':(-4,5,3)},(.14,-.25,.08),(-.14,-.25,.08)); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'female_elegantsuit01','#2f4a5e',.3); grund(L,'shoes01',K.textil('Filz',farbe='#8a7a9a',ton='#584c66',menge=.8,rau=1,web=80)); p=guertel(c,.09,.035); st=K.textil('Satin',farbe='#5a4a8a',ton='#352a58',menge=.4,rau=.4)
    rohr('Schlafm',[c.kf(.088*math.sin(w),.010-.122*math.cos(w),.125) for w in np.linspace(-1.1,1.1,20)],.021,st); rohr('Schlafb',[c.kf(.095*math.sin(w),.010-.120*math.cos(w),.122) for w in np.linspace(1.1,5.2,26)],.005,c.gs)
    a=p[14]; v=raus(c,a); rohr('Ring',ring(a+v*.03-Z(0,0,.06),.040,.040,v.to_track_quat('Z','Y').to_matrix(),26),.0035,c.ms,True)
    for i in range(8): w=-math.pi*(.1+.11*i); q=a+v*.035-Z(0,0,.06)+Z(.04*math.cos(w)*.8,0,.04*math.sin(w)); koerperform('Karte','wuerfel',K.gummi('K%d'%(i%3),('#c8c0a8','#5fa8a0','#a85a7a')[i%3],.5),(.030,.004,.052),q-Z(0,0,.03),(0,rng.normal(0,.3),0),.002)
    lampion_(p[52]+raus(c,p[52])*.06-Z(0,0,.09),'#5fd8e8',.045,3); schal(L,K.verfall(K.textil('Hals',farbe='#c8c0b0',ton='#8a8070',menge=.7),.1),2,.013); koerperform('Schildn','wuerfel',c.ms,(.07,.006,.024),br+Z(.08,-.185,.0),None,.002)
    return ende_(c,haut_('m',0),'#e9d3c1','eyes_darkbrown.png',6,'#17110d',[],.1,False,.34,(),[],[],300,lambda a,b_: (zurueck(c,'#1a1412',.25),dutt(c,'#1a1412','#100c0a',(0,.115,.075),(.10,.07,.10),None)))
def daigo(waffe=None):
    c=anfang_(1,51,.85,1.0,.80,.30,{'cheek/l-cheek-volume-incr':.7,'cheek/r-cheek-volume-incr':.7,'neck/neck-double-incr':.7,'neck/neck-scale-horiz-incr':.6,'stomach/stomach-pregnant-incr':.7,'head/head-round':.5},{'spine02':(-5,0,0),'head':(-4,0,0),'upperleg01.L':(-4,14,11),'upperleg01.R':(3,-14,-11)},(.56,-.12,.06),(-.50,-.24,.22)); br,hu,g=c.br,c.hu,c.g; L=c.L
    hose(c,['#2a3a5a','#22304a','#34466a','#1a2538'],bis=.16,loch=.4,oben=.02); ma=L.mantel('Haori',K.verfall(K.textil('Haori',farbe='#8a2a22',ton='#541410',menge=1,rau=.94,web=160),.55,[(br+Z(.15,-.2,-.2),.05)],kante='#d08a70',schlamm=.3,boden=c.bo+.5),saum=.34,fall=.08,dick=.026,rest=.12,biege=.6,bilder=62,aermel={'L':.62,'R':.62},zack=.02,offen=.16,wand=.005,risse=((60,.08),(200,.12),(300,.08)))
    nah=stoffe(L); c.bv=baum(nah,L); wt=K.verfall(K.textil('Mawashi',farbe='#c8c0a8',ton='#8a8060',menge=.8,rau=.95,web=90),.2)
    for i in range(3): gurt('Mawashi',c.bv,hu+Z(0,-.02,.06+.055*i),(0,.12,1),.065,wt,.010,.012,16)
    for i in range(9): rohr('Sagari',[hu+Z(-.12+.03*i,-.30,.0),hu+Z(-.12+.03*i,-.31,-.22)],.007,K.textil('Sa%d'%(i%2),farbe=('#8a2a22','#c8a030')[i%2],ton='#3a1a10',menge=.5))
    koerperform('Handtuch','wuerfel',wt,(.11,.06,.30),g('neck01')+Z(.13,-.10,-.10),(-.15,.1,0),.016); rohr('Pfeifk',[Z(*x) for x in lauf([g('neck01')+Z(.08,-.08,.0),br+Z(.05,-.30,-.02),br+Z(0,-.33,-.08)],14)],.004,c.gs); koerperform('Pfeife','zyl',c.ms,(.026,.026,.06),br+Z(0,-.335,-.09),(0,math.pi/2,0),.003,14)
    return ende_(c,'skin_middleage_asian_male_bare.jpg','#ddc3ab','eyes_darkbrown.png',12,'#17110d',[((.05,-.07,.02),.02)],.25,False,.34,(),[(*arm(c,'R',.80,.98),5,'vb'),(*arm(c,'L',.80,.98),5,'vb'),(c.kl+Z(0,0,-.02),c.kl+Z(0,0,.06),4,'vb')],[ma],300,lambda a,b_: (zurueck(c,SCHWARZ,.1),dutt(c,SCHWARZ,'#0c0908',(0,.03,.185),(.07,.13,.045),None)))
def fukuhara(waffe='pistole'):
    c=anfang_(1,57,.35,.46,.52,.42,{**AS,'cheek/l-cheek-bones-incr':.3,'cheek/r-cheek-bones-incr':.3,'mouth/mouth-scale-horiz-incr':.6},{'spine02':(-2,4,0),'neck01':(2,0,0),'head':(-2,-8,-4)},waffe='pistole'); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'toigo_suit_with_dinner_jacket','#c8a040',.20); grund(L,'shoes01',K.oelzeug('Lack','#e8e0d0','#a89c80',.4,.2)); p=guertel(c,.08,.045); ku=altblech('Kugel','#c0c4c4',.02,.08)
    n=[Z(*x) for x in lauf([g('neck01')+Z(.08,-.07,.0),br+Z(.09,-.20,-.05),br+Z(0,-.23,-.15),br+Z(-.09,-.20,-.05),g('neck01')+Z(-.08,-.07,.0)],34)]
    for q in n: koerperform('Kugel_','kugel',ku,(.022,.022,.022),q,seg=14)
    for i in range(12): a=p[4+5*i]; v=raus(c,a,.08); koerperform('Kugel_','kugel',ku,(.026,.026,.026),a+v*.02,seg=14)
    koerperform('Fliege_','wuerfel',K.textil('Fl',farbe='#a81c4a',ton='#5a0c24',menge=.4,rau=.5),(.10,.02,.04),g('neck01')+Z(0,-.085,-.035),None,.012); a=p[46]; v=raus(c,a,.08); koerperform('Wasserf','zyl',K.glas('Wf','#6aa8c0',.03),(.065,.065,.17),a+v*.05-Z(0,0,.08),None,.014,22); koerperform('Wasserk','zyl',c.ms,(.034,.034,.03),a+v*.05+Z(0,0,.02),None,.003,16); brille(L,c.ms,K.glas('So','#2a1420',.05),False,r=.026)
    return ende_(c,haut_('m',1),'#e5ccb4','eyes_brown.png',3,'#17110d',[],.05,False,.34,(),[],[],200,lambda a,b_: (zurueck(c,'#120e0c',.05,26000,.055),haare(L,'Schnauz',lambda p:p[1]<c.k[1]-.075 and c.k[2]-.030<p[2]<c.k[2]-.021 and abs(p[0]-c.k[0])<.028,3000,.010,K.strang('Sn','#120e0c',.5),lambda p,n:n,.0002)))
def kaede(waffe=None):
    c=anfang_(0,46,.45,.42,.48,.54,{'cheek/l-cheek-bones-incr':.4,'cheek/r-cheek-bones-incr':.4},{'spine02':(-1,-7,0),'neck01':(3,0,0),'head':(-4,9,5),'upperleg01.L':(-4,6,5)},(.30,-.20,.14)); br,hu,g=c.br,c.hu,c.g; L=c.L
    kanzug(c,'mindfront_kimono','#2a2a3a',.2); ma=kimono(c,'#26283a','#161724','#a8402a','#d0b070',.11,aermel=.50); grund(L,'shoes01',K.textil('Geta',farbe='#4a2e1c',ton='#24140a',menge=.6)); mu=K.licht('Mus','#ff7a4a',1.2)
    for i in range(26): w=rng.uniform(-1.6,1.6); z=rng.uniform(-.62,-.10); a=c.bv.ray_cast(hu+Z(math.sin(w)*.9,-math.cos(w)*.9,z),Z(-math.sin(w),math.cos(w),0)); a[0] is not None and koerperform('Muster','zyl',K.textil('Mu%d'%(i%3),farbe=('#a8402a','#c89a40','#5a6a9a')[i%3],ton='#3a1a14',menge=.5),(.05,.05,.002),a[0]+a[1]*.002,a[1].to_track_quat('Z','Y').to_matrix(),0,7)
    for s in(-1,1): rohr('Tasuki',anlegen(c.bv,br+Z(s*.13,-.10,.10),br+Z(-s*.12,-.16,-.12)),.007,K.textil('Ta',farbe='#d0b070',ton='#8a6c30',menge=.6))
    h=greife(L,'L'); koerperform('Flasche','zyl',K.glas('Fg','#2a5a3a',.05),(.075,.075,.17),h+Z(0,-.01,-.06),None,.02,22); koerperform('Flaschh','zyl',K.glas('Fg','#2a5a3a',.05),(.030,.030,.09),h+Z(0,-.01,.06),None,.004,16); koerperform('Etikett','zyl',K.textil('Et',farbe='#c8b890',ton='#8a7a50',menge=.5,web=30),(.077,.077,.07),h+Z(0,-.01,-.07),None,.001,22)
    for s in(-1,1): koerperform('Ohrring','kugel',K.licht('Ora','#ff9a4a',3),(.014,.014,.014),c.kf(s*.083,.0,.002),seg=10)
    return ende_(c,haut_('m',0),'#e9d2bf','eyes_darkbrown.png',6,'#17110d',[],.1,False,.34,(),[],[ma],200,lambda a,b_: (zurueck(c,SCHWARZ,.1),dutt(c,SCHWARZ,'#0c0908',(0,.085,.155),(.13,.12,.10),'#a8402a')))
def ren(waffe=None):
    c=anfang_(1,31,.45,.18,.62,.52,{},{'spine02':(4,6,0),'neck01':(8,0,0),'head':(-6,-8,-5)},(.32,-.16,.08)); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'male_casualsuit04','#b0a890',.4); hose(c,['#26303c','#1e2630','#303c4a','#181e26'],loch=.95); ma=mantel(c,'Jeansjacke',['#3a5a7a','#2f4a66','#46688a','#5a5a5a'],saum=.52,fall=.04,dick=.024,aermel=.98,offen=.09,biege=1.4); grund(L,'shoes03',K.textil('Sch',farbe='#a82a24',ton='#5a1410',menge=.8)); nah=stoffe(L); bv=baum(nah,L); Rb=c.Rb; D=br+Rb@Z(0,.185,-.02); va=K.gummi('Vinyl','#121214',.18); koerperform('Platte_','zyl',va,(.31,.31,.008),D,Rb@Matrix.Rotation(math.pi/2,3,'X'),.001,48); koerperform('Etik','zyl',K.textil('Etk',farbe='#c84a2a',ton='#7a2412',menge=.3),(.10,.10,.010),D,Rb@Matrix.Rotation(math.pi/2,3,'X'),.001,30)
    for r_ in(.07,.09,.11,.13,.145): rohr('Rille',ring(D+Rb@Z(0,.005,0),r_,r_,Rb@Matrix.Rotation(math.pi/2,3,'X'),50),.0010,c.gs,True)
    nk=g('neck01')
    for s in(-1,1): e=nk+Z(s*.10,-.055,-.03); koerperform('Muschel','zyl',c.st,(.085,.085,.034),e,(math.pi/2-.4,0,s*.5),.006,28); koerperform('Polster','zyl',c.gs,(.074,.074,.022),e+Z(-s*.008,.022,.01),(math.pi/2-.4,0,s*.5),.008,26)
    rohr('Buegel_',[nk+Z(.115*math.cos(w),.03+.095*math.sin(w),.005) for w in np.linspace(-.5,math.pi+.5,26)],.010,c.gs)
    for s in(-1,1): koerperform('Hoer','wuerfel',c.me,(.012,.022,.034),c.kf(s*.086,.018,.052),c.R,.004); koerperform('Hoerl','kugel',K.licht('Bl','#5a9aff',5),(.007,.007,.007),c.kf(s*.093,.018,.062),seg=8)
    return ende_(c,haut_('y',1),'#e7d0bb','eyes_darkbrown.png',8,'#17110d',[],.15,True,.1,((-.10,-.05,.07,.08,0,8),),[(*arm(c,'R',.90,1.0),2,'vb')],[ma],500,lambda a,b_: straehnen(c,'#1a1311',lambda p:p[2]>c.k[2]+.09-.35*max(0,p[1]-c.k[1]) and p[1]>c.k[1]-.06 and p[2]>c.k[2]+.0,9000,.13,lambda p,n:Z(p.x*6+.3,.5,-.35)+n*.3,bueschel=80))
def tanuma(waffe='stange'):
    c=anfang_(0,60,.80,.80,.38,.38,{**AS,'cheek/l-cheek-volume-incr':.5,'cheek/r-cheek-volume-incr':.5,'neck/neck-double-incr':.4,'head/head-round':.4},{'spine02':(-3,0,0),'head':(-6,0,0),'upperleg01.L':(-3,9,7),'upperleg01.R':(3,-9,-7)},waffe='stange'); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'female_casualsuit02','#8a5a3a',.6); hose(c,['#3a4a4a','#2c3a3a','#4a4a3a','#223030']); schuerze(c,'#2a5a6a','#143038',.26,bl=[(br+Z(.05,-.2,-.16),.09),(hu+Z(-.08,-.2,-.10),.08)]); grund(L,'shoes03',K.gummi('Stf','#c89a20',.4),True,handmat=K.gummi('Hg','#c84a2a',.4)); p=guertel(c)
    ka=K.textil('Zettel',farbe='#d0c49a',ton='#9a8c5a',menge=.5,web=30)
    for i in range(6): a=p[8+8*i]; v=raus(c,a); koerperform('Zettel','wuerfel',ka,(.055,.004,.08),a+v*.03-Z(0,0,.09),v.to_track_quat('Y','Z').to_matrix(),.001)
    fi=altblech('Fisch','#8a9aa4',.05,.18)
    for i in range(3): q=hu+Z(.24,.02-.05*i,-.05); o=koerperform('Fisch','kugel',fi,(.045,.075,.26),q-Z(0,0,.10),(0,.05*i,0),seg=20); koerperform('Flosse_','wuerfel',fi,(.004,.07,.05),q-Z(0,0,.25),(0,.05*i,0),.001); rohr('Schnur',[q+Z(0,0,.03),hu+Z(.17,-.02,.10)],.003,c.G['hanf'])
    tu=K.verfall(K.textil('Tuch',farbe='#c8c0a4',ton='#948a68',menge=.9,rau=.95,web=150),.3); o=koerperform('Kopftuch','kugel',tu,(.190,.226,.150),c.kf(0,.014,.128),c.R@Matrix.Rotation(-.12,3,'X'),seg=36); rauh(o,.010,.05); [rohr('Stirnband',ring(c.kf(0,.004,.090+.014*i),.093,.112,c.R@Matrix.Rotation(-.12,3,'X'),40,.004,i*2.),.010,K.textil('Blau',farbe='#2a4a8a',ton='#142a54',menge=.7),True) for i in range(2)]
    return ende_(c,haut_('o',0),'#d9bfa8','eyes_darkbrown.png',12,'#3a3028',[((.05,-.07,.02),.02)],.3,True,.34,(),[(*arm(c,'L',.70,.88),4,'vb')],[],400,lambda a,b_: straehnen(c,'#6a6258',lambda p:p[2]>c.k[2]+.03 and p[2]<c.k[2]+.12 and (p[1]>c.k[1]+.03 or abs(p[0]-c.k[0])>.055),6000,.06,lambda p,n:Z(p.x*4,.1,-.8)+n*.3,grau=.5,bueschel=50))
def ogata(waffe=None):
    c=anfang_(1,76,.28,.16,.36,.42,{**AS,'head/head-age-incr':.7},{'spine03':(4,0,0),'spine02':(5,0,0),'neck01':(7,0,0),'head':(-10,0,0)},(.28,-.16,.08)); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'male_worksuit01','#3a5a48',.5,[(c.kr+Z(0,-.07,0),.05)]); grund(L,'shoes01',K.oelzeug('Schuh','#2a2018','#120c08',.8,.45)); nah=stoffe(L); c.bv=baum(nah,L); gn=K.textil('Post',farbe='#2f4e3e',ton='#1a2e24',menge=.8,rau=.9,web=260); muetze(L,gn,K.textil('Rot',farbe='#a82a20',ton='#5e1410',menge=.6),K.oelzeug('Sch','#17140f','#090806',.4,.3),abz=c.ms); le=K.oelzeug('Leder','#7a4a26','#3c2210',.8,.45)
    gurt('Quer',c.bv,br,(.55,0,.80),.050,c.rm,.004,.006,12); t=hu+Z(.25,-.02,-.02); koerperform('Posttasche','wuerfel',le,(.14,.34,.27),t,None,.018); koerperform('Postklappe','wuerfel',le,(.155,.35,.13),t+Z(.004,0,.075),None,.014); koerperform('Horn','zyl',c.ms,(.06,.06,.008),t+Z(.082,0,.04),(0,math.pi/2,0),.002,24)
    for i in range(5): koerperform('Brief','wuerfel',K.textil('Br%d'%(i%3),farbe=('#d0c8b0','#c0b088','#b8c0b8')[i%3],ton='#8a8060',menge=.5,web=30),(.008,.19,.13),t+Z(-.045+.020*i,.02*(i%2),.12),(rng.normal(0,.1),0,0),.001)
    p=guertel(c,.10,.045); koerperform('Uhr_','zyl',c.ms,(.05,.05,.014),br+Z(.07,-.17,-.10),(math.pi/2,0,0),.003,24); rohr('Uhrk',[Z(*x) for x in lauf([br+Z(.07,-.17,-.075),br+Z(.03,-.19,-.06),br+Z(-.02,-.18,-.05)],12)],.0025,c.ms); schal(L,K.verfall(K.textil('Hals',farbe='#8a7a5a',ton='#54482e',menge=.95),.3),2,.018); brille(L,c.st,K.glas('Lese','#a0b8b0',.05),False,r=.018)
    return ende_(c,haut_('o',1),'#dbc6b1','eyes_brown.png',11,'#b0aa9c',[],.2,False,.35,((-.11,.02,.08,.09,1,8),),[],[],300,lambda a,b_: (straehnen(c,'#c4beb2',lambda p:p[2]>c.k[2]+.02 and p[2]<c.k[2]+.10 and p[1]>c.k[1]-.02,6000,.03,lambda p,n:Z(p.x*3,.5,-.6)+n*.2,grau=.8,bueschel=0),haare(L,'Schnauz',lambda p:p[1]<c.k[1]-.075 and c.k[2]-.036<p[2]<c.k[2]-.018 and abs(p[0]-c.k[0])<.036,5000,.026,K.strang('Sn','#c4beb2',.8,grau=.7),lambda p,n:Z((p.x-c.k[0])*50,-.25,-.5),.00022,.2,.6)))
def chiyo(waffe='stange'):
    c=anfang_(0,28,.45,.16,.56,.58,{},{'spine02':(-1,0,0),'neck01':(1,0,0),'head':(-3,-4,0)},waffe='stange'); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'female_casualsuit02','#c0b8a8',.2); ma=kimono(c,'#c8c2b2','#9a9280','#a8241c','#c8c2b2',.50,aermel=.90,fall=.04); ha=L.mantel('Hakama',K.verfall(K.textil('Hakama',farbe='#a8241c',ton='#64120c',menge=.95,rau=.93,web=200),.6,[(hu+Z(.14,-.15,-.35),.05)],kante='#e08070',schlamm=.7,boden=c.bo),saum=.08,fall=.17,dick=.030,rest=.12,biege=.6,bilder=62,aermel=.0,ohne_arm=('L','R'),achsel=.12,schlitz=False,hals=-.34,zack=.02,offen=0,wand=.004,risse=((40,.12),(140,.14),(260,.12)))
    grund(L,'shoes01',K.textil('Tabi',farbe='#d0c8b4',ton='#948a74',menge=.7)); go=K.textil('Shime',farbe='#d0c8b0',ton='#948a68',menge=.6)
    for i in range(3): e=g('neck01')+Z(-.05+.05*i,-.13-.02*(i==1),-.10); koerperform('Papier','wuerfel',go,(.026,.002,.06),e,(0,.3*(-1)**i,0),0)
    rohr('Schellen',ring(hu+Z(0,-.02,.14),.17,.15,Matrix.Rotation(.05,3,'X'),40),.006,c.G['hanf'],True); [koerperform('Schelle','kugel',c.ms,(.030,.030,.034),hu+Z(.17*math.sin(w),-.02-.15*math.cos(w),.115),seg=14) for w in(-.7,-.35,0,.35,.7)]
    m=c.kf(0,.0,.165); rohr('Haarreif',[c.kf(.090*math.cos(w),-.035,.075+.115*math.sin(w)) for w in np.linspace(.15,math.pi-.15,22)],.004,c.ms); [koerperform('Bluete','kugel',K.licht('Bl%d'%(i%2),('#ff8ac0','#ffc0dc')[i%2],2.2),(.024,.018,.024),c.kf(.090*math.cos(w),-.047,.075+.118*math.sin(w)),seg=10) for i,w in enumerate(np.linspace(.5,math.pi-.5,7))]
    return ende_(c,haut_('y',0),'#edd9ca','eyes_darkbrown.png',6,'#17110d',[],.05,False,.34,(),[],[ma,ha],200,lambda a,b_: glatthaar(c,'#120e0d',.33,26000,vorn=True,tief=.0,weit=.6))
def masa(waffe=None):
    c=anfang_(1,37,.35,.14,.58,.54,{'cheek/l-cheek-bones-incr':.5,'cheek/r-cheek-bones-incr':.5},{'spine02':(-2,-9,0),'neck01':(2,0,0),'head':(-4,12,6),'upperleg01.L':(-4,8,6)},(.40,-.18,.14)); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'toigo_suit_with_jacket_and_bowtie','#3a2a4a',.3); hose(c,['#c8a030','#a87c20','#8a3a5a','#2a6a6a'],loch=.3); ma=mantel(c,'Airbag',['#d0ccbc','#b8b4a4','#c8c0a0','#d8a040'],saum=.30,fall=.10,dick=.050,aermel=.92,offen=.12,muster=5.,biege=1.2,rau=.75,loch=.5); grund(L,'shoes01',K.oelzeug('Lack','#a82a5a','#5a1230',.4,.25)); nah=stoffe(L); bv=baum(nah,L); mb=K.textil('Massb',farbe='#d8c040',ton='#a88c18',menge=.4,web=30)
    n=[Z(*x) for x in lauf([br+Z(.12,-.26,-.22),br+Z(.10,-.24,.0),g('neck01')+Z(.09,-.03,.02),g('neck01')+Z(0,.10,.03),g('neck01')+Z(-.09,-.03,.02),br+Z(-.10,-.24,.02),br+Z(-.11,-.26,-.30)],44)]
    for a,b in zip(n,n[1:]): d=b-a; koerperform('Massband','wuerfel',mb,(.024,.004,d.length*1.1),(a+b)/2,d.to_track_quat('Z','Y').to_matrix(),0)
    w_=g('wrist.L').lerp(g('lowerarm01.L'),.18); koerperform('Kissen','kugel',K.textil('Ki',farbe='#a8242a',ton='#5a1014',menge=.5),(.085,.085,.05),w_+Z(.02,-.045,.02),(.9,0,0),seg=18)
    for i in range(9): a=w_+Z(.02+rng.normal(0,.018),-.065,.02+rng.normal(0,.018)); rohr('Stecknadel',[a,a+Z(rng.normal(0,.01),-.035,.012)],.0012,c.st); koerperform('Nadelk','kugel',K.textil('Nk%d'%(i%3),farbe=('#d8c040','#4a9ac8','#c8508a')[i%3],ton='#333333',menge=.1),(.007,.007,.007),a+Z(0,-.035,.012),seg=8)
    p=gurt('Guertel',bv,hu+Z(0,0,.09),(0,.05,1),.05,K.gummi('Gurtb','#24262a',.5),.004,.006,8); a=p[14]; v=raus(c,a); [rohr('Schere',[a+v*.05+Z(s*.012,0,-.16),a+v*.05-Z(s*.012,0,-.02)],.006,c.st) for s in(-1,1)]; [rohr('Schereg',ring(a+v*.05+Z(s*.022,0,.045),.018,.022,v.to_track_quat('Z','Y').to_matrix(),18),.005,c.ge,True) for s in(-1,1)]
    return ende_(c,haut_('y',1),'#e9d2be','eyes_brown.png',3,'#17110d',[],.05,False,.34,(),[],[ma],200,lambda a,b_: straehnen(c,'#d0c8c0',lambda p:p[2]>c.k[2]+.105 and p[1]>c.k[1]-.075,11000,.12,lambda p,n:Z(.9,.15,.35)+n*.5,kraus=.03,fallen=.5,bueschel=0,grau=.1,dick=.0003))
def pendler(waffe=None):
    c=anfang_(1,46,.32,.34,.46,.40,{**AS,'eyes/l-eye-bag-incr':.9,'eyes/r-eye-bag-incr':.9},{'spine03':(4,0,0),'spine02':(6,0,0),'neck01':(7,0,0),'head':(-6,0,0)},(.30,-.10,.02)); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'male_elegantsuit01','#5a5f68',.65,[(c.kl+Z(0,-.07,0),.05),(g('lowerarm01.R')+Z(-.03,.03,0),.05)]); grund(L,'shoes03',K.gummi('Stf','#c8a020',.4),True); koerperform('Schlips','wuerfel',K.verfall(K.textil('Schlips',farbe='#a82a2a',ton='#5a1414',menge=.9),.5),(.05,.012,.30),br+Z(.01,-.168,-.05),(-.05,.05,0),.006); h=greife(L,'L'); ko=K.oelzeug('Akten','#2c2018','#120c08',.8,.4); koerperform('Aktenk','wuerfel',ko,(.09,.40,.28),h-Z(-.01,0,.18),None,.012); rohr('Aktengr',[h+Z(.01,-.06,-.035),h+Z(.0,-.05,.0),h+Z(.0,.05,.0),h+Z(.01,.06,-.035)],.008,c.gs)
    for s in(-1,1): koerperform('Schloss','wuerfel',c.ms,(.006,.04,.03),h+Z(.057,s*.12,-.075),None,.002)
    gl=K.glas('Tau','#5aa0b0',.04); k=c.kf(0,-.112,.118); koerperform('Taucherb','wuerfel',c.gs,(.16,.05,.075),k,c.R@Matrix.Rotation(-.35,3,'X'),.018); koerperform('Taucherg','wuerfel',gl,(.135,.012,.055),k+c.R@Z(0,-.026,-.008),c.R@Matrix.Rotation(-.35,3,'X'),.012); rohr('Schnorchel',[c.kf(.10,-.06,.02),c.kf(.108,-.02,.10),c.kf(.11,.0,.24)],.013,K.gummi('Sno','#c84a20',.4)); rohr('Maskb',[c.kf(.095*math.sin(w),.010-.120*math.cos(w),.122) for w in np.linspace(.7,5.6,26)],.007,c.gs); koerperform('Ausweis','wuerfel',K.textil('Aus',farbe='#d0c8b0',ton='#8a8468',menge=.4,web=30),(.06,.004,.085),br+Z(-.09,-.175,-.08),None,.002)
    return ende_(c,haut_('m',1),'#e1c9b2','eyes_darkbrown.png',4,'#17110d',[],.25,True,.34,(),[],[],300,lambda a,b_: (schopf(c,'#1c1512',.05,9000,.095,seite=.6,grau=.2),haare(L,'Stoppel',lambda p:p[1]<c.k[1]+.0 and c.k[2]-.09<p[2]<c.k[2]-.01,4000,.005,K.strang('St','#2a2420',.8,grau=.3),lambda p,n:n,.00016)))
def taucher(waffe='stange'):
    c=anfang_(1,39,.75,.32,.62,.50,{**AS},{'spine02':(3,4,0),'neck01':(4,0,0),'head':(-6,-6,0),'upperleg01.L':(-4,8,6),'upperleg01.R':(3,-8,-6)},waffe='stange'); br,hu,g=c.br,c.hu,c.g; L=c.L; r=c.r
    og=K.verfall(K.oelzeug('Neo','#c8601c','#6a2a08',.7,.35),.35,[(br+Z(.1,-.17,-.15),.04)],kante='#f0a868',grau=.1,schlamm=.6,boden=c.bo+.5); L.schale('Anzug_',np.isin(r,[2,3,4,5,7,8])&c.ko&(L.A[:,2]>c.fz+.02),.012,og,.004,rauh=.010); grund(L,'shoes03',c.gu,True,handmat=K.gummi('Hs','#2a2c2e',.5)); nah=stoffe(L); c.bv=baum(nah,L); p=guertel(c,.10,.06)
    for i in range(6): a=p[6+9*i]; v=raus(c,a); koerperform('Blei','wuerfel',c.ru,(.075,.035,.055),a+v*.022,v.to_track_quat('Y','Z').to_matrix(),.006)
    Rb=c.Rb; D=br+Rb@Z(0,.21,-.02); fl=altblech('Fla','#c0b030',.45)
    for s in(-1,1): koerperform('Tank','zyl',fl,(.115,.115,.40),D+Rb@Z(s*.065,0,-.03),Rb,.03,26); koerperform('Ventil_','zyl',c.ms,(.035,.035,.05),D+Rb@Z(s*.065,0,.20),Rb,.004,16); traeger('Traeger',c.bv,br+Z(s*.09,0,.05),(1,0,0),.045,c.gs,br.z-.10)
    rohr('Schlauch',[Z(*x) for x in lauf([D+Rb@Z(.065,0,.22),g('neck01')+Z(.13,.02,.05),br+Z(.12,-.18,.02),br+Z(.03,-.22,-.02)],24)],.010,c.gs); koerperform('Regler','zyl',c.ms,(.07,.07,.035),br+Z(.02,-.225,-.02),(math.pi/2,0,0),.006,24)
    R=c.R; k=c.kf(0,.004,.075); he=altblech('Haube','#8a6a30',.35,.3); rohr('Kragenr',ring(g('neck01')+Z(0,-.01,-.005),.115,.118,L.dreh('neck01'),40),.018,he,True); gl=K.glas('Tau','#5aa0b0',.04); q=c.kf(0,-.110,.135); koerperform('Taucherb','wuerfel',c.gs,(.17,.055,.085),q,R@Matrix.Rotation(-.45,3,'X'),.020); koerperform('Taucherg','wuerfel',gl,(.145,.012,.062),q+R@Z(0,-.026,-.012),R@Matrix.Rotation(-.45,3,'X'),.014); koerperform('Kopfl','zyl',c.ms,(.045,.045,.05),c.kf(.085,-.075,.15),R@Matrix.Rotation(math.pi/2,3,'X'),.004,20); koerperform('Kopfll','kugel',K.licht('Warm','#ffe0a0',6),(.036,.012,.036),c.kf(.085,-.102,.15),seg=16)
    ka=c.ko&np.isin(r,[0,1])&((L.A[:,1]>c.k[1]-.045)|(L.A[:,2]>c.k[2]+.108))&(L.A[:,2]>c.k[2]-.11); L.schale('Haube_',ka,.010,K.gummi('Ne2','#23282c',.6),.004)
    return ende_(c,haut_('m',1),'#d5bca4','eyes_darkbrown.png',9,'#17110d',[],.3,True,.34,(),[],[],300,lambda a,b_: haare(L,'Stoppel',lambda p:p[1]<c.k[1]+.0 and c.k[2]-.09<p[2]<c.k[2]-.01,6000,.010,K.strang('St','#1a1512',.8,grau=.1),lambda p,n:n+Z(0,0,-.3),.00018))
def bastler(waffe=None):
    c=anfang_(0,24,.40,.16,.42,.52,{**AS},{'spine02':(3,6,0),'neck01':(7,0,0),'head':(-4,-8,-4)},(.30,-.18,.12)); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'male_worksuit01','#c8a030',.55,[(c.kl+Z(0,-.07,0),.05)]); grund(L,'shoes03',c.gu,True); p=guertel(c); fa=('#c83a2a','#2a7ac8','#2aa05a','#d8c030')
    for i in range(9): a=p[3+6*i]; v=raus(c,a); rohr('Spul',ring(a+v*.04-Z(0,0,.05),.038,.038,v.to_track_quat('Z','Y').to_matrix(),20),.010,K.gummi('Sk%d'%(i%4),fa[i%4],.5),True)
    pl=platine('Pl'); koerperform('Platine','wuerfel',pl,(.13,.008,.10),br+Z(.06,-.175,-.03),(0,.1,0),.001); [koerperform('Led','kugel',K.licht('Le%d'%(i%3),('#6dff7a','#ff5ab0','#5fe8e0')[i%3],5),(.009,.007,.009),br+Z(.012+.018*i,-.182,-.065),seg=8) for i in range(6)]
    brille(L,c.ru,K.glas('Loet','#2a5a3a',.05),True,r=.027); rohr('Loetk',[g('wrist.R')+Z(0,-.05,-.06),g('wrist.R')+Z(.02,-.20,-.02)],.008,c.st); koerperform('Loetg','kugel',K.licht('Glut','#ff6a2a',6),(.012,.012,.012),g('wrist.R')+Z(.02,-.205,-.02),seg=8)
    k=c.kf
    for s in(-1,1):
        for i in range(5): z=[Z(*x) for x in lauf([k(s*.070,.02+.012*i,.11),k(s*(.12+.01*i),.03+.01*i,.09),k(s*(.13+.012*i),.02+.02*i,-.02),k(s*(.115+.010*i),.0+.02*i,-.12)],16)]; rohr('Kabelz',z,.006,K.gummi('Sk%d'%(i%4),fa[i%4],.5)); koerperform('Stecker','wuerfel',c.st,(.012,.010,.022),z[-1],None,.002)
    return ende_(c,haut_('y',0),'#e9d2c0','eyes_darkbrown.png',4,'#17110d',[],.3,True,.2,((-.09,-.08,.07,.08,2,8),),[(*arm(c,'L',.86,1.0),4,'kb')],[],300,lambda a,b_: schopf(c,'#1a1310',.06,9500,.09))
# ================= Roboter
def _robo(farbe,rost,gr,mus,gew,auge,kopf,prop=.35,po=None,links=(.44,-.12,.06),zahl=None,rechts=None,dick=1.):
    """Blechmaschine aus eigenen Teilen: Kastenrumpf, Rohrglieder, Kugelgelenke; der Koerper darunter gibt nur die Haltung vor"""
    c=anfang_(1,30,mus,gew,gr,prop,{},{'spine02':(0,0,0),'neck01':(0,0,0),'head':(4,0,0),'upperleg01.L':(-2,8,6),'upperleg01.R':(2,-8,-6),**(po or {})},links,rechts,volk=.5); br,hu,g=c.br,c.hu,c.g; L=c.L; d=dick
    la=K.verfall(altblech('Lack_',farbe,rost,.42),0,schlamm=.7,boden=c.bo+.5); ge=K.gummi('Kern','#16191c',.5); du=K.gummi('Dis','#0c1012',.15); ec=K.licht('Auge'+auge,auge,6)
    def glied(n,a,b,r1,t0,t1,mat,fase=.02,quer=1.):
        v=b-a; o=koerperform(n,'zyl',mat,(r1*2,r1*2*quer,v.length*(t1-t0)),a+v*(t0+t1)/2,v.to_track_quat('Z','X').to_matrix(),fase,34); o['k']={'Oberarm':'upperarm01.','Unterarm':'lowerarm01.','Manschette':'lowerarm01.','Schenkel':'upperleg01.','Wade':'lowerleg01.','Ring_':'lowerleg01.'}[n]+h
    for h in 'LR':
        x=1 if h=='L' else -1; sh,el,wr=g(f'upperarm01.{h}'),g(f'lowerarm01.{h}'),g(f'wrist.{h}'); sh=sh+Z(x*.03*d,0,.0); hf,kn,fu=g(f'upperleg01.{h}'),g(f'lowerleg01.{h}'),g(f'foot.{h}')
        rohr('Anzugk',[sh,el,wr],.030*d,ge); rohr('Anzugk',[hf,kn,fu],.042*d,ge); koerperform('Schulterk','kugel',la,(.19*d,.19*d,.19*d),sh,None,seg=32)['k']='upperarm01.'+h; koerperform('Ellbogen','kugel',c.ru,(.095*d,.095*d,.095*d),el,None,seg=24); koerperform('Kniek','kugel',c.ru,(.13*d,.13*d,.13*d),kn,None,seg=26); koerperform('Huefte','kugel',c.gs,(.16*d,.16*d,.16*d),hf,None,seg=26)
        glied('Oberarm',sh,el,.058*d,.30,.82,la); glied('Unterarm',el,wr,.068*d,.16,.92,la,.03); glied('Manschette',el,wr,.072*d,.74,.84,c.gs,.004); glied('Schenkel',hf,kn,.088*d,.18,.82,la,.03); glied('Wade',kn,fu,.092*d,.14,.90,la,.035); glied('Ring_',kn,fu,.097*d,.66,.72,c.gs,.004)
        hd=(wr-el).normalized(); koerperform('Handk','kugel',c.gs,(.085*d,.085*d,.075*d),wr+hd*.035,None,seg=22); q=hd.to_track_quat('Z','X').to_matrix()
        for i,(a,b) in enumerate(((-.028,-.012),(.0,-.022),(.028,-.012),(.0,.034))): p=wr+hd*.055+q@Z(a*d,b*d,0); rohr('Fingerk',[p,p+hd*.045*d+q@Z(a*.2,b*.6,0),p+hd*.080*d-q@Z(a*.3,b*.5,0)],.0115*d,c.me)
        koerperform('Fuss_','wuerfel',la,(.135*d,.29*d,.085),Z(fu.x,fu.y-.065*d,c.bo+.045),None,.032)['k']='foot.'+h; koerperform('Kappe_','wuerfel',c.gs,(.137*d,.10*d,.05),Z(fu.x,fu.y-.165*d,c.bo+.03),None,.022)['k']='foot.'+h; koerperform('Knoechel','kugel',c.gs,(.11*d,.11*d,.11*d),fu,None,seg=20)
    R0=c.Rb; nk=g('neck01'); bw=max(.34*d,(g('upperarm01.L')-g('upperarm01.R')).length-.10*d); bh=.37; ob=Z(br.x*.5+nk.x*.5,br.y*.5+nk.y*.5,nk.z+.015)-R0@Z(0,0,bh/2); koerperform('Rumpf','wuerfel',la,(bw,.26*d,bh),ob,R0,.080); koerperform('Kragenr_','zyl',c.gs,(.19*d,.19*d,.05),ob+R0@Z(0,0,bh/2+.010),R0,.01,34); rohr('Hals_',[ob+R0@Z(0,0,bh/2),g('head')+Z(0,0,.02)],.050*d,ge); un=hu+Z(0,0,.02); koerperform('Becken','wuerfel',la,(.30*d,.23*d,.15),un,None,.055)['k']='root'
    for i in range(4): z=un+Z(0,.0,.085); e=ob-R0@Z(0,0,bh/2-.02); p=z.lerp(e,(i+.5)/4); koerperform('Bauchr','zyl',(ge,c.gs)[i%2],(.235*d,.19*d,max(.03,(e-z).length/4)),p,None,.010,34)
    vo=ob+R0@Z(0,-.131*d,-.01)
    for s in(-1,1): koerperform('Fuge','wuerfel',ge,(.005,.004,.22),vo+R0@Z(s*.105*d,-.001,.02),R0,0); [koerperform('Niet','kugel',c.st,(.014,.008,.014),vo+R0@Z(s*.140*d,.004,.09-.055*i),seg=10) for i in range(4)]
    k=g('head'); R=c.R
    if kopf=='kasten':
        m=k+R@Z(0,-.005,.085); koerperform('Kopfk','wuerfel',la,(.28,.25,.23),m,R,.050); koerperform('Anzeige_','wuerfel',du,(.225,.02,.160),m+R@Z(0,-.120,.0),R,.030)
        for s in(-1,1): koerperform('Aug_','kugel',ec,(.042,.014,.054),m+R@Z(s*.050,-.131,.018),R,seg=20); koerperform('Ohrk','zyl',c.ru,(.09,.09,.04),m+R@Z(s*.150,.0,.0),R@Matrix.Rotation(math.pi/2,3,'Y'),.006,26)
        koerperform('Mund_','wuerfel',ec,(.060,.012,.010),m+R@Z(0,-.131,-.050),R,.004); a=m+R@Z(.075,.03,.112); rohr('Ant',[a,a+R@Z(.01,.0,.15)],.004,c.st); koerperform('Antk','kugel',K.licht('Ro','#ff3a2a',4),(.018,.018,.018),a+R@Z(.01,0,.155),seg=10)
    else:
        m=k+R@Z(0,-.004,.085); koerperform('Kopfk','kugel',la,(.27,.29,.26),m,R,seg=40); koerperform('Kinn_','wuerfel',c.gs,(.15,.10,.08),m+R@Z(0,-.085,-.085),R,.025); rohr('Schlitz_',[m+R@Z(.132*math.sin(w),-.142*math.cos(w),.012) for w in np.linspace(-1.0,1.0,24)],.024,du); [koerperform('Aug_','kugel',ec,(.034,.018,.026),m+R@Z(s*.044,-.158,.012),R,seg=16) for s in(-1,1)]
        kn=m+R@Z(0,.02,.140); koerperform('Dutt_','zyl',c.gs,(.075,.10,.045),kn,R,.012,24); koerperform('Dutt_','wuerfel',c.gs,(.05,.13,.035),kn+R@Z(0,-.05,.035),R,.012)
    if zahl: text(zahl,.15,vo+R0@Z(0,-.004,-.03),basis((0,-1,0),(0,0,1)).to_euler(),K.textil('Zahl',farbe='#1c1f22',ton='#0c0e10',menge=.4))
    return c,la,vo,ec
def zehn(waffe=None):
    c,la,vo,ec=_robo('#a4a79e',.26,.42,.45,.30,'#ffd040','kasten',zahl='10',links=(.34,-.16,.08)); L=c.L; br,hu,g=c.br,c.hu,c.g; sc=K.verfall(K.textil('Schal_',farbe='#a8402a',ton='#641f12',menge=.95,rau=.97,web=90),.4,kante='#e09070'); n=br+Z(0,.0,.235); n=g('neck01')+Z(0,-.01,.045)
    for i in range(3): rohr('Schal',ring(n+Z(0,0,.018*i),.125-.008*i,.118-.008*i,Matrix.Rotation(.10*(i-1),3,'X'),40,.008,i*2.),.026,sc,True)
    for x,l in((.055,.30),(.095,.22)): o=koerperform('Schalende','wuerfel',sc,(.062,.014,l),vo+Z(x,-.022,.13-l/2),(.04,.1*x,0),.005); rauh(o,.006,.05)
    koerperform('Dose_','zyl',K.textil('Dose',farbe='#2f7a5a',ton='#174030',menge=.4,rau=.4),(.07,.07,.12),hu+Z(.19,-.07,.04),None,.006,22); rohr('Bodeng',ring(hu+Z(0,0,.07),.165,.135,Matrix.Identity(3),40),.014,c.rm,True)
    for s in(-1,1): koerperform('Brustl_','kugel',ec,(.022,.012,.022),vo+Z(s*.125,-.004,-.09),seg=12)
    huelle(L); return L
def riese(waffe=None):
    c,la,vo,ec=_robo('#8e1d12',.34,.72,.8,.8,'#ffb040','rund',po={'upperleg01.L':(-4,15,12),'upperleg01.R':(3,-15,-12)},links=(.50,-.14,.08),dick=1.32,prop=.2); L=c.L; br,hu,g=c.br,c.hu,c.g; wt=K.verfall(K.textil('Mawashi',farbe='#26367a',ton='#121c44',menge=.8,rau=.95,web=90),.2)
    for i in range(3): rohr('Mawashi',ring(hu+Z(0,0,.0+.052*i),.215,.170,Matrix.Rotation(.04*(i-1),3,'X'),44,.004,i),.030,wt,True)
    o=koerperform('Mawashik','wuerfel',wt,(.13,.05,.30),hu+Z(0,-.185,-.08),(-.05,0,0),.016)
    for i in range(9): rohr('Sagari',[hu+Z(-.16+.04*i,-.205,-.02),hu+Z(-.16+.04*i,-.215,-.22)],.009,K.textil('Sa%d'%(i%2),farbe=('#c8a030','#d0c8b0')[i%2],ton='#6a5010',menge=.5))
    koerperform('Kreis','zyl',c.ms,(.16,.16,.010),vo+c.Rb@Z(0,-.006,.0),c.Rb@Matrix.Rotation(math.pi/2,3,'X'),.002,36); koerperform('Kreisl','zyl',ec,(.05,.05,.014),vo+c.Rb@Z(0,-.010,.0),c.Rb@Matrix.Rotation(math.pi/2,3,'X'),.002,22); huelle(L); return L
ALLE=('haruto','goro','emi','okabe','hisa','jun','sato','michiko','rika','kenta','nozomi','ringbew','nachtlaeufer','ronin','fumiko','shun','yuki','sumi','daigo','fukuhara','kaede','ren','tanuma','ogata','chiyo','masa','pendler','taucher','bastler','zehn','riese')
