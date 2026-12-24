from hand import *; from verfall import *; from szene import *; import time, strippe2
Z=lambda *a:Vector(a)
def rahmen(P,po): return Leib(P,po)
def stoffe(L): return [o for o in L.teile if o.type=='MESH']

def zeug(): return dict(naht=K.riemen('Naht','#9c8a66',.9),vb=K.verband(),kb=K.klebeband(),faden=K.strang('Faden','#75664c',.8,streu=.5),hanf=K.riemen('Hanf','#8a7550',.95),F=[K.verfall(K.textil('F%d'%i,farbe=a,ton=b,menge=.85),0,grau=.1) for i,(a,b) in enumerate((('#59402c','#46331f'),('#4b5550','#3a423f'),('#7d7360','#5f5747')))])
def huelle(L): 
    nah=[o for o in L.teile if o.type=='MESH' and not o.name.startswith(('Koerper','Auge','Braue'))]; return baum(nah,L),baum(nah+[o for o in L.teile if o.name.startswith('Koerper')])
def krause():
    neu(); P=form(1,86,.22,.46,.36,.35,extra={'nose/nose-volume-incr':.9,'nose/nose-point-down':.5,'ears/l-ear-scale-incr':.9,'ears/r-ear-scale-incr':.9,'head/head-age-incr':.8,'eyes/l-eye-bag-incr':.9,'eyes/r-eye-bag-incr':.8,'cheek/l-cheek-volume-decr':.4,'mouth/mouth-laugh-lines-in':.5,'neck/neck-double-incr':.5,'stomach/stomach-pregnant-incr':.25,'cheek/r-cheek-volume-decr':.7,'neck/neck-scale-horiz-decr':.4})
    po={'spine04':(5,0,0),'spine02':(11,3,0),'spine01':(8,0,0),'neck01':(4,-4,0),'neck02':(-6,0,0),'head':(-14,-6,3),'upperarm01.L':(6,0,-34),'upperarm01.R':(-14,0,30),'lowerarm01.R':(-44,0,2),'lowerarm01.L':(-34,-14,-2),'upperleg01.L':(-5,0,-3),'upperleg01.R':(-3,0,3),'lowerleg01.L':(12,0,0),'lowerleg01.R':(9,0,0)}
    for q in list(po):
        if q[:5] in('upper','lower') and 'arm' in q: del po[q]
    bz=B2(P)[:13380,2].min(); TO=Vector((-.265,-.30,bz+.80)); TA=Vector((.10,-1,.06)).normalized(); greif(P,po,'R',TO,TA,.0135,pol=(-.6,.8,-.2),hin=(0,0,-1)); haengen(P,po,'L',(.27,-.16,bz+.80)); L=rahmen(P,po)
    me=K.blech('Blech','#8a8370',.45); ru=K.blech('Rost','#5b5a50',.85); rm=K.riemen('Riemen','#33261b'); hz=K.oelzeug('Holz','#4a3220','#2c1d12',.4)
    G=zeug(); g=L.gel; kl,kr=g('lowerleg01.L'),g('lowerleg01.R'); br=g('spine02'); bo=float(L.B[:13380,2].min()); hu=(g('upperleg01.L')+g('upperleg01.R'))/2
    L.kleid('proxies/outfit_male_casualsuit04.pack',K.verfall(K.textil('Hemd','outfit_male_casualsuit04_solid.jpg',normal='outfit_male_casualsuit04_normal.jpg',ton='#a08d70',menge=.9),.6,[(kr+Z(0,-.06,0),.075),(kl+Z(.01,-.06,.03),.09),(br+Z(.02,-.17,-.02),.055),(br+Z(-.05,-.17,-.16),.05)],blut=[(br+Z(.05,-.17,-.10),.05)],schlamm=.85,boden=bo+.32))
    ma=L.mantel('Kittel',K.verfall(K.textil('Uniform',farbe='#3f4858',ton='#2c323d',menge=.85,rau=.95,web=420,boden=-.55,abrieb='#8b8d88'),.85,[(g('lowerarm01.L')+Z(.03,.05,0),.07),(g('lowerarm01.R')+Z(-.03,.05,0),.06),(br+Z(-.16,-.10,.0),.05),(br+Z(.17,-.08,-.18),.07),(hu+Z(-.15,-.05,-.10),.06),(br+Z(.05,.13,-.05),.08)],kante='#8f8c80',schlamm=.5,boden=bo+.55),zack=.045,wand=.0035,risse=((35,.20),(70,.12),(105,.26),(150,.14),(190,.3),(230,.12),(262,.24),(300,.16),(330,.22)),aermel={'L':.90,'R':.80},saum=.36,fall=.10,dick=.016,rest=.10,biege=.5,offen=.03,bilder=66)
    grund(L,'shoes01',K.oelzeug('Schuh','#3a2d22','#1c1510',.9,.6))
    nah=stoffe(L); bv=baum(nah,L); br=L.gel('spine02'); hu=(L.gel('upperleg01.L')+L.gel('upperleg01.R'))/2
    # Geldwechsler und Lochzange am Riemen, quer
    c=br+Z(0,0,-.03); p=gurt('Riemen',bv,c,(.72,0,.66),.036,rm,.004,.004,12); t=min((q for q in p if q.y<c.y),key=lambda q:q.z+abs(q.x-.10)*.5); t=min(p,key=lambda q:(q-Z(.12,-.3,hu.z+.10)).length)
    for i in range(4):
        q=t+Z(-.036+.024*i,-.022,0); koerperform('Rohr','zyl',me,(.022,.022,.085),q,(.06,0,0),.003,18); koerperform('Kappe','zyl',ru,(.024,.024,.01),q+Z(0,0,.046),(.06,0,0),.002,18)
    koerperform('Halter','wuerfel',ru,(.105,.012,.05),t+Z(0,-.006,0),(.06,0,0),.004)
    # Schulterstuecke, Knoepfe
    for s,h in((1,'L'),(-1,'R')): 
        q=L.gel(f'upperarm01.{h}').lerp(L.gel('neck01'),.42); hh=baum(nah).ray_cast(q+Z(0,0,.3),Z(0,0,-1))[0] or q; koerperform('Stueck','wuerfel',K.textil('Gold',farbe='#7a6232',ton='#54431f',menge=.6),(.10,.04,.008),hh+Z(0,0,.003),(0,.22*s,0),.002)
    # Gehstock aus einer Haltestange
    v=TO+TA*.045; u=Z(v.x-.03,v.y-.06,bo); f=v; koerperform('x','kugel',ru,(.04,.04,.03),u,seg=12); sm_=K.blech('Stange','#b59a2e',.6); stab('Stock',u,v,.0125,sm_); rohr('Griff',[TO-TA*.075,TO-TA*.03,TO+TA*.02,TO+TA*.058],.0135,hz); koerperform('Muffe','zyl',ru,(.036,.036,.04),v+(u-v).normalized()*.022,(u-v).to_track_quat('Z','Y').to_matrix(),.002)
    schal(L,K.verfall(K.textil('Schal',farbe='#64352c',ton='#41241f',menge=.9,rau=.97,web=300),0,grau=.1),3,.017)
    hq=g('head')+L.dreh('head')@Z(0,0,.15); muetze(L,K.verfall(K.textil('Tuch',farbe='#3b4452',ton='#282e38',menge=.9,web=420),.5,[(hq+Z(-.07,-.09,.0),.04)],kante='#8f8c80'),K.verfall(K.textil('Bd',farbe='#64532d',ton='#463a20',menge=.9),0),K.oelzeug('Lack','#26241f','#100f0d',.9,.6),.0,-9,1.3,ru)
    # Hoergeraet: altes Mikrofon am linken Ohr
    e=L.gel('head')+L.dreh('head')@Z(.083,.012,.062); koerperform('Hoer','zyl',ru,(.028,.028,.018),e+Z(-.006,0,-.02),(0,math.pi/2,0),.003,20); rohr('Draht',[e+Z(.008,.01,-.01),e+Z(.012,.03,-.06),e+Z(-.02,.045,-.12)],.0022,K.gummi('D','#1a1c1e'))
    k=g('head'); R=L.dreh('head'); h=lambda x,y,z:k+R@Z(x,y,z)
    L.koerper(K.wunden(K.haut('Haut','skin_old_caucasian_male.jpg','#e0cbbb',schmutz=1),brand=[(h(.05,-.075,.03),.028),(g('wrist.L')+Z(0,0,-.03),.05)],schorf=.8,russ=[(h(.033,-.095,.056),.03),(h(-.033,-.095,.056),.03),(h(0,-.11,.02),.03)],blass=.3),drunter=.006); L.augen('eyes_ice.png'); L.brauen(9,'#6b6356',True); k=L.J['head____head']
    w=lambda g:K.strang('W','#6f675a',.8,grau=.25,streu=.35)
    haare(L,'Rand',lambda p:p[2]<k[2]+.115 and p[2]>k[2]+.012 and p[1]>k[1]+.012,15000,.035,w(0),lambda p,n:n*.6+Z(0,.5,-.8),.00018,.08,.5,.8)
    ba=lambda p:p[1]<k[1]+.004 and p[2]<k[2]-.016+.75*max(0,p[1]-k[1]+.055) and p[2]>k[2]-.06
    haare(L,'Bart',lambda p:ba(p) and noise.noise(Vector(p)*38)>-.22,9500,lambda q:(.024+.045*max(0,1-abs(q[0])/.05))*(1+.8*noise.noise(Vector(q)*45)),w(0),lambda p,n:n*.7+Z(p.x*2,-.3,-1),.00024,.28,.9,.9)
    haare(L,'Schnauz',lambda p:abs(p[0])<.027 and k[2]+.0<p[2]<k[2]+.012 and p[1]<k[1]-.09,2200,.024,w(0),lambda p,n:Z(p.x*45,-.3,-.6),.00024,.15,.6,.5)
    bv,alle=huelle(L)
    for x,z,gx,gy,m_,w_ in((-.12,.02,.09,.10,2,8),(.13,-.10,.10,.11,0,-12),(-.10,-.24,.09,.09,1,5),(.0,-.12,.06,.07,1,14)): flicken(bv,br+Z(x,-.4,z),(0,1,0),(gx,gy),G['F'][m_],G['naht'],w_)
    for a_,m_,w_ in((kr+Z(.01,-.25,-.17),0,6),(kl+Z(0,-.25,.18),2,-8)): flicken(alle,a_,(0,1,0),(.08,.09),G['F'][m_],G['naht'],w_)
    q,_=umlauf(bv,hu+Z(0,0,.03),(0,.05,1),.006,90,glaett=6); seil(q,.008,G['hanf'],True)
    achse(alle,g('lowerarm01.L').lerp(g('wrist.L'),.78),g('wrist.L'),5,.03,G['vb'],ab=.0015,weit=.10); achse(alle,g('foot.R')+Z(0,0,.09),g('foot.R')+Z(0,0,.17),4,.032,G['vb'],weit=.12); achse(alle,kl+Z(0,0,-.12),kl+Z(0,0,-.18),3,.035,G['kb'],weit=.13)
    for t in(.35,.42,.75): achse(baum([o for o in bpy.data.objects if o.name.startswith('Stock')]),u.lerp(f,t),u.lerp(f,t+.03),2,.02,G['kb'],weit=.05,ab=.001)
    fransen(L,ma,1300,.03,G['faden']); fransen(L,ma,90,.09,G['faden'])
    return L
def vesna():
    neu(); P=form(0,51,.70,.20,.72,.62,extra={'cheek/l-cheek-bones-incr':1,'cheek/r-cheek-bones-incr':1,'cheek/l-cheek-volume-decr':.8,'cheek/r-cheek-volume-decr':.8,'chin/chin-prominent-incr':.5,'chin/chin-width-incr':.4,'nose/nose-hump-incr':.5,'nose/nose-scale-vert-incr':.35,'mouth/mouth-angles-down':.4,'eyebrows/eyebrows-angle-down':.7,'eyes/l-eye-height2-decr':.2,'eyes/r-eye-height2-decr':.3,'torso/torso-vshape-incr':.5,'eyes/l-eye-bag-incr':.6,'eyes/r-eye-bag-incr':.6,'head/head-age-incr':.5,'nose/nose-trans-out':.3})
    po={'spine03':(-4,0,0),'spine02':(-3,-6,1),'neck01':(4,6,0),'head':(4,10,0),'clavicle.R':(0,0,-2),'upperarm01.L':(2,0,-30),'upperarm01.R':(6,0,34),'lowerarm01.R':(-16,0,2),'lowerarm01.L':(-34,0,-2),'upperleg01.L':(-3,6,5),'upperleg01.R':(4,-4,-3),'lowerleg01.R':(4,0,0)}
    for q in list(po):
        if q[:5] in('upper','lower') and 'arm' in q: del po[q]
    TO=Vector((-.335,-.25,.15)); TA=Vector((-.06,-.90,-.42)).normalized(); TA=greif(P,po,'R',TO,TA,.0145,pol=(-.5,.8,-.4),kipp=28); haengen(P,po,'L',(.34,-.09,.05)); L=rahmen(P,po)
    me=K.blech('Blech','#3f4443',.8); st=K.blech('Stahl','#5f625f',.8,.5); ro=K.blech('Rot','#5c2420',.85); rm=K.riemen('Riemen','#1c1613'); gu=K.verfall(K.gummi('Gummi','#23241f',.8),0,schlamm=.8,boden=-.55); sw=K.textil('Neopren',farbe='#2b2c2a',ton='#1b1c1c',menge=.7,rau=.7,web=160)
    G=zeug(); g=L.gel; kl,kr=g('lowerleg01.L'),g('lowerleg01.R'); br=g('spine02'); bo=float(L.B[:13380,2].min()); hu=(g('upperleg01.L')+g('upperleg01.R'))/2
    K.verfall(sw,.45,[(br+Z(-.05,-.12,-.13),.06),(br+Z(.07,-.13,.10),.05),(br+Z(.12,-.06,-.02),.05)],kante='#5d574c',blut=[(br+Z(-.03,-.13,-.10),.06)]); L.kleid('proxies/outfit_female_sportsuit01.pack',sw); r=REG
    L.schale('Weste',np.isin(r,[2,3])&(L.A[:,2]>L.J['spine05____head'][2]-.05),.006,sw,.004); hos=np.isin(r,[7,8]); L.schale('Hose',hos,.006,K.verfall(K.oelzeug('Hose','#463c30','#29231c',.9,.6),.8,[(kr+Z(0,-.06,0),.08),(kl+Z(0,-.06,.05),.06),(hu+Z(.12,-.05,-.18),.07)],schlamm=.7,boden=bo+.4),.003,rauh=.008)
    L.mantel('Mantel',K.verfall(K.plane('Floss',['#6b241d','#521a15','#7a3a28','#33342f'],gr=5,menge=.8,rau=.5),.9,[(g('lowerarm01.R')+Z(-.03,.03,0),.06),(br+Z(-.14,.04,-.12),.07),(hu+Z(-.10,.10,-.25),.09),(hu+Z(.10,.10,-.30),.09)],kante='#a08a72',schlamm=.6,boden=bo+.4,grau=.12),zack=.06,wand=.0035,risse=((30,.4),(60,.2),(88,.5),(118,.28),(146,.55),(172,.3),(200,.5),(228,.22),(255,.42),(285,.3),(320,.5)),saum=.16,fall=.20,dick=.013,rest=.09,biege=.7,offen=.05,bilder=74,ohne_arm=('L',),aermel=.78)
    kit=L.mantel('Kittel',K.verfall(K.textil('Sack',farbe='#6d6048',ton='#4a4030',menge=.95,rau=.96,web=260),.9,[(br+Z(.09,-.12,.03),.06),(br+Z(-.10,-.10,-.16),.07)],kante='#9a8a6c',blut=[(br+Z(-.04,-.14,-.12),.09)]),saum=.40,fall=.08,dick=.026,abst=.021,rest=.10,biege=.5,bilder=58,ohne_arm=('L','R'),schlitz=False,hals=.0,zack=.06,wand=.003,risse=((10,.16),(38,.08),(70,.2),(120,.12),(160,.22),(205,.1),(250,.18),(290,.09),(325,.2)))
    grund(L,'shoes03',gu,True,K.oelzeug('Hand','#3a2c22','#1b1511',.8,.6),.02,'R')
    nah=stoffe(L); bv=baum(nah,L); br=L.gel('spine02'); hu=(L.gel('upperleg01.L')+L.gel('upperleg01.R'))/2
    p=gurt('Guertel',bv,hu+Z(0,0,.085),(0,.05,1),.06,rm,.003,.006,8); fr=min(p,key=lambda q:q.y); koerperform('Schnalle','zyl',st,(.075,.075,.014),fr+Z(0,-.006,0),(math.pi/2,0,0),.003,8); gurt('G2',bv,hu+Z(0,0,.03),(.22,.05,1),.035,rm,.006,.005,8)
    gurt('Brust',bv,br+Z(0,0,0),(-.66,0,.72),.05,rm,.005,.005,12)
    nk=L.gel('neck01'); 
    # Kragen aus Saegezaehnen, liegt um den Hals
    q=ring(nk+Z(0,-.012,-.008),.078,.082,L.dreh('neck01')@Matrix.Rotation(math.radians(16),3,'X'),40); rohr('Kette',q,.006,st,True)
    for i in range(0,40,2):
        d=(q[i]-nk); d.z=0; d.normalize(); koerperform('Zahn','kegel',st,(.017,.005,.036),q[i]+d*.010+Z(0,0,-.018),(d.to_track_quat('Y','Z').to_matrix()@Matrix.Rotation(math.pi-.35,3,'X')),.0008,4)
    # Schulterpanzer rechts, drei Lagen Rumpfblech
    sr=L.J['upperarm01.R____head']; er=L.J['lowerarm01.R____head']; tt=((L.A-sr)@(er-sr))/((er-sr)@(er-sr)); arm=np.isin(r,[4])&(L.A[:,0]<0); ru_=np.isin(r,[2])&(L.A[:,0]<-.085)&(L.A[:,2]>sr[2]-.03)&(((L.A-sr)**2).sum(1)<.13**2)
    L.panzer('S1',(arm|ru_)&(tt<.22)&(L.A[:,2]>sr[2]-.075),.052,ro,.007); L.panzer('S2',arm&(tt>.02)&(tt<.45)&(L.A[:,0]<sr[0]+.03),.042,st,.006); L.panzer('S3',arm&(tt>.3)&(tt<.66),.034,ro,.006)
    # Stahlarm links
    a=L.gel('upperarm01.L'); e=L.gel('lowerarm01.L'); w=L.gel('wrist.L'); h=L.gel('finger3-1.L'); d=(w-e).normalized(); koerperform('Kugel','kugel',st,(.115,.115,.115),a+Z(.012,0,.0),seg=24); rohr('OA',[a,e],.030,me); rohr('OA2',[a+Z(.02,-.036,-.02),e+Z(.01,-.034,.01)],.011,st); rohr('OA3',[a+Z(.02,.036,-.02),e+Z(.01,.034,.01)],.011,st); q=(e-a).to_track_quat('Z','Y').to_matrix(); 
    for t in(.25,.45,.8): koerperform('Ring','zyl',st,(.082,.082,.018),a.lerp(e,t),q,.003,24)
    koerperform('Ellb','zyl',st,(.085,.085,.085),e,(0,math.pi/2,0),.006,24); koerperform('EB','zyl',ro,(.05,.05,.098),e,(0,math.pi/2,0),.004,6); q=(w-e).to_track_quat('Z','Y').to_matrix(); 
    for x,y in((.024,.0),(-.024,.0)): rohr('UA',[e+q@Z(x,y,0),w+q@Z(x*.7,y,0)],.012,me)
    koerperform('UP','wuerfel',ro,(.085,.02,.17),e.lerp(w,.55)+q@Z(0,.032,0),q,.006); koerperform('UZ','zyl',st,(.034,.034,.15),e.lerp(w,.5)+q@Z(0,-.02,0),q,.003,20); koerperform('HG','zyl',st,(.066,.066,.03),w,q,.004,24); vo=Vector((0,-1,0)); vo=(vo-d*vo.dot(d)).normalized(); pa=d.cross(vo).normalized(); pa=pa if pa.x<0 else -pa; qh=Matrix((vo,pa,d)).transposed()
    koerperform('HP','wuerfel',me,(.078,.030,.075),w+d*.048,qh,.007); koerperform('HP2','wuerfel',ro,(.060,.008,.055),w+d*.048-pa*.018,qh,.003)
    def glied(p0,ri,laeng,bie,dr):
        p=Vector(p0); wi=0
        for l_,b_ in zip(laeng,bie):
            wi+=math.radians(b_); z_=(ri*math.cos(wi)+dr*math.sin(wi)).normalized(); e_=p+z_*l_; koerperform('Gl','kugel',ru_m,(.0195,.0195,.0195),p,seg=12); koerperform('Fi','wuerfel',st,(.0155,.0145,l_*.86),(p+e_)/2,Matrix((z_.cross(dr).normalized() if False else vo-z_*vo.dot(z_),(z_.cross(vo)).normalized(),z_)).transposed() if abs(z_.dot(vo))<.9 else z_.to_track_quat('Z','Y').to_matrix(),.003); p=e_
        koerperform('Kuppe','kugel',gu,(.016,.016,.020),p,z_.to_track_quat('Z','Y').to_matrix(),seg=12)
    ru_m=K.blech('Gelenk','#4a4743',.7,.4)
    for x_,l_,be in((.029,1.0,0),(.010,1.08,4),(-.010,1.0,8),(-.029,.82,13)): glied(w+d*.088+vo*x_,d,(.040*l_,.030*l_,.022*l_),(16+be,28+be,22+be),pa)
    glied(w+d*.040+vo*.040+pa*.006,(d*.72+vo*.62+pa*.25).normalized(),(.036,.028),(4,24),(pa*.6-vo*.7).normalized())
    koerperform('Lampe','kugel',K.licht('Rot','#ff3d2e',5),(.013,.013,.013),e.lerp(w,.32)+q@Z(.0,.046,0),seg=10)
    for s in(-1,1): rohr('Schl',[a+Z(.03,.03*s,.03),a.lerp(e,.5)+Z(.05,.045*s,0),e+Z(.045,.03*s,.02),e.lerp(w,.3)+Z(.02,.03*s,.0)],.006,gu)
    # Axt rechts aus einem Ruderblatt
    u=TO+TA*.40; o=TO-TA*.22; stab('Stiel',o,u,.0145,K.oelzeug('Holz','#4a3422','#241911',.8,.6)); st_=baum([x for x in bpy.data.objects if x.name.startswith('Stiel')])
    achse(st_,TO-TA*.07,TO+TA*.07,8,.024,G['vb'],weit=.04,ab=.0004,wirr=.08,dick=.0012); achse(st_,u-TA*.10,u-TA*.05,4,.02,G['hanf'],weit=.04,ab=.001,wirr=.2)
    ob_=Vector((1,0,0)).cross(TA).normalized(); ob_=ob_ if ob_.z<0 else -ob_; q_=Matrix((ob_,ob_.cross(TA)*-1,TA)).transposed(); q_=q_ if q_.determinant()>0 else Matrix((ob_,ob_.cross(TA),TA)).transposed()
    platte('Blatt',[(-.03,-.035),(.05,-.05),(.135,-.10),(.165,-.03),(.168,.04),(.14,.09),(.05,.04),(-.03,.035)],st,u-TA*.045,q_,.011)
    L.koerper(K.wunden(K.haut('Haut','skin_old_caucasian_female.jpg','#e6d2c4',schmutz=1),brand=[(L.gel('head')+L.dreh('head')@Z(.055,-.03,.0),.055),(L.gel('neck01')+Z(.05,-.03,.0),.05)],schorf=.7,russ=[(L.gel('head')+L.dreh('head')@Z(s_*.032,-.09,.058),.034) for s_ in(-1,1)]+[(L.gel('head')+L.dreh('head')@Z(-.03,-.10,.0),.02)],blass=.3),drunter=.005,weg=np.where((np.isin(r,[4,5,6]))&(L.A[:,0]>0))[0]); L.augen('eyes_ice.png'); L.brauen(4,'#5c5148',True); k=L.J['head____head']; w=K.strang('W','#6d665b',.8,grau=.25,streu=.3); du=K.strang('D','#2c2824',.8,grau=.2)
    ob=lambda p:p[2]>k[2]+.125-.25*max(0,p[1]-k[1]+.03) and p[2]>k[2]+.02
    haare(L,'Kurz',ob,24000,.006,du,lambda p,n:n+Z(0,.4,-.3),.00014); haare(L,'Kamm',lambda p:p[2]>k[2]+.10 and abs(p[0])<.034 and p[1]>k[1]-.075 and noise.noise(Vector(p)*34)>-.2,5200,lambda q:.13+.10*noise.noise(Vector(q)*40),w,lambda p,n:Z(-.6,.6,.10)+n*.35,.00026,.16,.7,1.7,11)
    ey=L.gel('eye.L'); bv=baum([o for o in L.teile if o.name.startswith('Koerper')]); q=[bv.ray_cast(Z(ey.x+.020-.012*t,ey.y-.3,ey.z+.048-.10*t),Z(0,1,0))[0] for t in np.linspace(0,1,16)]
    nm=K.haut('N','skin_middleage_caucasian_female.jpg','#7a4238',schmutz=.3)
    for a_,b_ in((0,6),(10,16)): rohr('Narbe',[x+Z(0,.0011,0) for x in q[a_:b_]],.0019,nm)
    bv,alle=huelle(L)
    for x,z,gx,gy,m_,w_ in((.06,-.03,.09,.08,0,-9),(-.04,-.24,.08,.07,1,12)): flicken(alle,br+Z(x,-.4,z),(0,1,0),(gx,gy),G['F'][m_],G['naht'],w_)
    flicken(alle,kr+Z(0,-.25,.20),(0,1,0),(.09,.11),G['F'][0],G['naht'],8); flicken(alle,kl+Z(0,-.25,.13),(0,1,0),(.08,.08),G['F'][2],G['naht'],-14)
    for x,z,m_ in((-.08,-.05,1),(.07,-.25,0),(-.03,-.48,2)): flicken(bv,br+Z(x,.4,z),(0,-1,0),(.12,.13),G['F'][m_],G['naht'],x*100)
    achse(alle,kl+Z(0,0,.02),kl+Z(0,0,.10),5,.036,G['vb'],weit=.14); achse(alle,kr+Z(0,0,-.16),kr+Z(0,0,-.24),4,.036,G['kb'],weit=.13); achse(alle,L.gel('lowerarm01.R').lerp(L.gel('wrist.R'),.70),L.gel('wrist.R'),6,.028,G['vb'],ab=.0015,weit=.10)
    fransen(L,kit,900,.03,G['faden']); fransen(L,bpy.data.objects['Mantel'],1600,.035,G['faden']); fransen(L,bpy.data.objects['Mantel'],140,.12,G['faden'])
    return L
def bolle():
    neu(); P=form(1,54,.62,.62,.60,.42,extra={'nose/nose-volume-incr':.6,'nose/nose-width2-incr':.6,'head/head-round':.6,'head/head-fat-incr':.6,'neck/neck-double-incr':.4,'stomach/stomach-pregnant-incr':.5,'cheek/l-cheek-volume-incr':.5,'cheek/r-cheek-volume-incr':.6,'torso/measure-shoulder-dist-incr':.4,'eyes/l-eye-bag-incr':.9,'eyes/r-eye-bag-incr':.9,'head/head-age-incr':.5,'nose/nose-trans-in':.4})
    po={'spine02':(-3,4,0),'neck01':(4,-3,0),'head':(3,-6,0),'upperarm01.L':(6,0,-31),'upperarm01.R':(-22,0,24),'lowerarm01.R':(-52,0,4),'lowerarm01.L':(-26,-10,-2),'upperleg01.L':(-4,8,4),'upperleg01.R':(2,-6,-4)}
    for q in list(po):
        if q[:5] in('upper','lower') and 'arm' in q: del po[q]
    TO=Vector((-.36,-.40,.50)); TA=Vector((-.03,.03,1)).normalized(); TA=greif(P,po,'R',TO,TA,.0155,pol=(-.75,.35,-.7)); haengen(P,po,'L',(.36,-.10,.06)); L=rahmen(P,po)
    me=K.blech('Blech','#565b57',.6); ge=K.blech('Tonne','#8f6d22',.92); ru=K.blech('Rost','#6b6a5e',.9); rm=K.riemen('Riemen','#2b2018'); gu=K.gummi('Gummi','#22231f',.8)
    G=zeug(); g=L.gel; kl,kr=g('lowerleg01.L'),g('lowerleg01.R'); br=g('spine02'); bo=float(L.B[:13380,2].min()); hu=(g('upperleg01.L')+g('upperleg01.R'))/2
    L.kleid('proxies/outfit_male_worksuit01.pack',K.verfall(K.textil('Latz','outfit_male_worksuit01_solid.jpg',normal='outfit_male_worksuit01_normal.jpg',ton='#5e5b4a',menge=.95),.55,[(kl+Z(.0,-.08,.03),.09),(kr+Z(0,-.08,-.04),.06),(hu+Z(-.10,-.10,-.2),.06)],schlamm=.9,boden=bo+.38))
    ma=L.mantel('Jacke',K.verfall(K.oelzeug('Oel','#7a6533','#524526',.9,.5),.85,[(g('lowerarm01.L')+Z(.04,.03,0),.07),(g('lowerarm01.R')+Z(-.04,.03,.0),.06),(hu+Z(.17,-.05,-.02),.07),(hu+Z(-.16,-.06,.05),.07),(br+Z(.0,.16,-.1),.08)],schlamm=.5,boden=bo+.6,grau=.12),zack=.05,wand=.004,abst=.0081,risse=((40,.18),(72,.1),(110,.24),(150,.12),(185,.26),(222,.14),(258,.22),(305,.12),(328,.2)),aermel={'L':.88,'R':.70},saum=.44,fall=.07,dick=.018,rest=.09,biege=.8,offen=.035,bilder=62)
    grund(L,'shoes03',gu,True,K.oelzeug('Hand','#4a3423','#2d2119'))
    nah=stoffe(L); bv=baum(nah,L); br=L.gel('spine02'); hu=(L.gel('upperleg01.L')+L.gel('upperleg01.R'))/2
    # Brustplatte aus einer Fahrwassertonne, Schultern aus Reifengummi
    r=REG; n=L.J['neck01____head']; bz=L.J['spine03____head'][2]; vorn=L.A[:,1]<n[1]-.035
    L.panzer('Brust',np.isin(r,[2,3])&vorn&(abs(L.A[:,0])<.150)&(L.A[:,2]>bz-.035)&(L.A[:,2]<n[2]-.055),.038,ge,.007,glaettung=14)
    bv=baum(stoffe(L),L)
    for x,z in((-.11,.135),(.11,.135),(-.12,-.08),(.12,-.08),(0,-.10),(0,.13)):
        h=bv.ray_cast(br+Z(x,-.7,z),Z(0,1,0))[0]
        if h: koerperform('Niet','kugel',ru,(.018,.018,.014),h,seg=8)
    for hh,s_ in(('L',1),('R',-1)):
        sr=L.J[f'upperarm01.{hh}____head']; er=L.J[f'lowerarm01.{hh}____head']; tt=((L.A-sr)@(er-sr))/((er-sr)@(er-sr)); arm=np.isin(r,[4])&(L.A[:,0]*s_>0); ru_=np.isin(r,[2])&(L.A[:,0]*s_>.09)&(L.A[:,2]>sr[2]-.03)&(((L.A-sr)**2).sum(1)<.13**2)
        L.panzer('G1',(arm|ru_)&(tt<.2)&(L.A[:,2]>sr[2]-.075),.05,gu,.010); L.panzer('G2',arm&(tt>.05)&(tt<.42),.043,gu,.010)
    p=gurt('Guertel',bv,hu+Z(0,0,.10),(0,.04,1),.055,rm,.004,.006,10)
    for i,gx in((10,(.08,.05,.10)),(33,(.10,.05,.11))): tasche('Tasche',p[i],hu+Z(0,0,.10),gx,K.riemen('T','#4a3826'),me)
    # Nebelhorn am Guertel
    q=p[27]; koerperform('Horn','kegel',ge,(.07,.07,.13),q+Z(-.02,-.04,-.08),(math.radians(200),0,0),.003); koerperform('HornT','zyl',ru,(.03,.03,.05),q+Z(-.02,-.04,.0),(0,0,0),.003)
    # Bootshaken
    f=TO; bo=L.B[:13380,2].min(); u=TO+TA*((bo-TO.z)/TA.z); o=TO+TA*((bo+2.15-TO.z)/TA.z); stab('Stange',u,o,.0155,K.oelzeug('Holz','#4d3622','#2a1d12',.5)); koerperform('Huelse','kegel',ru,(.045,.045,.12),o+Z(0,0,-.02),(0,0,0),.003); rohr('Haken',[o,o+Z(0,-.0,.10),o+Z(-.05,-.03,.15),o+Z(-.11,-.05,.10),o+Z(-.10,-.05,.05)],.011,ru); koerperform('Spitze','kegel',ru,(.024,.024,.16),o+Z(0,0,.12),(0,0,0),.002)
    koerperform('Laterne','zyl',me,(.075,.075,.11),o+Z(-.07,-.02,-.20),(0,0,0),.006); koerperform('Flamme','zyl',K.licht('Warm','#ffb04a',7),(.060,.060,.07),o+Z(-.07,-.02,-.20),(0,0,0),.004)
    for i in range(6): w=i*math.pi/3; rohr('Gitter',[o+Z(-.07+.04*math.cos(w),-.02+.04*math.sin(w),-.25),o+Z(-.07+.04*math.cos(w),-.02+.04*math.sin(w),-.15)],.003,ru)
    rohr('Buegel',[o+Z(-.07,-.02,-.145),o+Z(-.045,-.01,-.09),o+Z(0,0,-.07)],.004,ru)
    muetze(L,K.verfall(K.textil('Tuch',farbe='#45463c',ton='#2f302a',menge=.95,web=420),.5,[(g('head')+L.dreh('head')@Z(.08,-.07,.15),.045)]),K.verfall(K.textil('Bd',farbe='#2e2f29',ton='#1f201c',menge=.9),0),K.oelzeug('Lack','#17181a','#0c0d0e',.4,.3),.004,-5,1.22,ge)
    k=g('head'); R=L.dreh('head'); h=lambda x,y,z:k+R@Z(x,y,z); L.koerper(K.wunden(K.haut('Haut','skin_old_caucasian_male.jpg','#e8bfa8',schmutz=1),brand=[(h(-.055,-.06,.075),.045),(g('lowerarm01.R').lerp(g('wrist.R'),.7),.06)],schorf=.9,russ=[(h(.034,-.095,.056),.032),(h(-.034,-.095,.056),.032)],blass=.15),drunter=.006); L.augen('eyes_brownlight.png'); L.brauen(9,'#5a2c14',True); k=L.J['head____head']; w=K.strang('R','#4a2413',.8,grau=.12,streu=.4)
    haare(L,'Rand',lambda p:p[2]<k[2]+.115 and p[2]>k[2]+.012 and p[1]>k[1]+.012,14000,.025,w,lambda p,n:n*.6+Z(0,.5,-.8),.00018,.1,.5,.8)
    ba=lambda p:p[1]<k[1]+.006 and p[2]<k[2]-.014+.75*max(0,p[1]-k[1]+.055) and p[2]>k[2]-.07
    haare(L,'Bart',lambda p:ba(p) and noise.noise(Vector(p)*36)>-.2,13000,lambda q:(.035+.06*max(0,1-abs(q[0])/.055))*(1+.8*noise.noise(Vector(q)*42)),w,lambda p,n:n*.9+Z(p.x*3,-.3,-.9),.00026,.42,.9,.8,10)
    haare(L,'Schnauz',lambda p:abs(p[0])<.034 and k[2]+.0<p[2]<k[2]+.012 and p[1]<k[1]-.085,4000,.03,w,lambda p,n:Z(p.x*30,-.4,-.7),.0002,.1,.3,.5)
    g=L.gel; bv,alle=huelle(L)
    for x,z,gx,gy,m_,w_ in((-.13,-.22,.09,.10,0,8),(.15,-.20,.08,.09,2,-10)): flicken(bv,br+Z(x,-.45,z),(0,1,0),(gx,gy),G['F'][m_],G['naht'],w_)
    for a_,m_,w_ in((kr+Z(.0,-.25,.13),1,6),(kl+Z(.0,-.25,.22),0,-8)): flicken(alle,a_,(0,1,0),(.10,.11),G['F'][m_],G['naht'],w_)
    achse(alle,g('lowerarm01.R').lerp(g('wrist.R'),.80),g('wrist.R'),4,.03,G['vb'],ab=.0015,weit=.11); achse(alle,kl+Z(0,0,-.12),kl+Z(0,0,-.2),4,.04,G['kb'],weit=.14); achse(alle,kr+Z(0,0,-.10),kr+Z(0,0,-.15),3,.036,G['vb'],weit=.14)
    st=baum([o for o in bpy.data.objects if o.name.startswith('Stange')])
    for t in(.30,.34,.62,.80): achse(st,u.lerp(o,t),u.lerp(o,t+.015),2,.025,G['kb'] if t<.5 else G['vb'],weit=.05,ab=.001)
    fransen(L,ma,1300,.03,G['faden']); fransen(L,ma,90,.09,G['faden'])
    return L
def kira(waffe=None):
    neu(); P=form(0,29,.68,.17,.60,.62,extra={'nose/nose-hump-incr':.9,'asym/asym-nose-1-l':.9,'asym/asym-nose-3-l':.6,'nose/nose-width2-incr':.3,'cheek/l-cheek-bones-incr':.7,'cheek/r-cheek-bones-incr':.7,'cheek/l-cheek-volume-decr':.6,'cheek/r-cheek-volume-decr':.6,'head/head-diamond':.35,'chin/chin-prominent-incr':.25,'mouth/mouth-angles-down':.15,'mouth/mouth-lowerlip-volume-incr':.2,'eyes/l-eye-bag-incr':.4,'eyes/r-eye-bag-incr':.4,'eyes/l-eye-height2-decr':.35,'eyes/r-eye-height2-decr':.35,'eyebrows/eyebrows-angle-down':.05,'neck/neck-scale-horiz-decr':.2,'torso/torso-vshape-incr':.25})
    po={'spine03':(-2,0,-3),'spine02':(0,-5,2),'spine01':(0,0,2),'neck01':(4,8,0),'head':(-2,10,3),'clavicle.R':(0,0,-3),'upperleg01.L':(-9,5,7),'upperleg01.R':(2,-5,-1),'lowerleg01.L':(15,0,0),'lowerleg01.R':(2,0,0)}
    M=posen(P,po); sh=Vector(B2((M[BN.index('upperarm01.R')]@np.append(P[BM['joints'][next(b for b in BM['bones'] if b['name']=='upperarm01.R')['head']]].mean(0),1))[None,:3])[0])
    if waffe: import waffen; hw=waffen.halten(P,po,waffe)
    else: auf=sh+Z(.012,.0,.088); TO=auf+Z(.02,-.185,-.08); TA=(auf-TO).normalized(); greif(P,po,'R',TO,TA,.0150,pol=(-.3,-.1,-1)); TO=Vector(TO); haengen(P,po,'L',(.335,-.135,.07))
    L=rahmen(P,po)
    me=K.blech('Blech','#4b5552',.7); ru=K.blech('Rost','#6b6a5e',.9); st=K.blech('Stahl','#767a77',.6,.45); rm=K.riemen('Riemen','#3a2c1f'); gu=K.gummi('Gummi','#23241f',.8); al=K.blech('Orange','#a34a1c',.75); hz=K.oelzeug('Holz','#4a3422','#241911',.8,.6)
    G=zeug(); g=L.gel; kl,kr=g('lowerleg01.L'),g('lowerleg01.R'); br=g('spine02'); bo=float(L.B[:13380,2].min()); hu=(g('upperleg01.L')+g('upperleg01.R'))/2; r=REG; zk=lambda f=9: np.array([noise.noise(Vector(p)*f) for p in L.A])
    # verwaschenes Hemd, Neoprenhose: rechts unter dem Knie abgerissen
    L.kleid('proxies/outfit_female_casualsuit02.pack',K.verfall(K.textil('Hemd','outfit_female_casualsuit02_solid.jpg',normal='outfit_female_casualsuit02_normal.jpg',ton='#7a705c',menge=.95),.5,[(br+Z(.03,-.14,-.10),.05)],blut=[(br+Z(-.05,-.14,-.12),.05)]))
    knie=L.J['lowerleg01.L____head'][2]; fuss=L.J['foot.L____head'][2]; hos=(np.isin(r,[7,8])|(np.isin(r,[3])&(L.A[:,2]<L.J['spine05____head'][2]+.06)))&(L.A[:,2]>fuss+.01)&((L.A[:,0]>0)|(L.A[:,2]>knie-.13+.05*zk(14)))
    np_=K.plane('NeoH',['#20272a','#2b3435','#3b3a33','#1c2022'],gr=4.2,menge=.7,rau=.7); ho=L.schale('Hose',hos&(np.arange(len(r))<13380),.007,K.verfall(np_,.6,[(kl+Z(.01,-.07,.02),.075),(kr+Z(.0,-.07,.05),.06),(hu+Z(.12,-.06,-.20),.06),(hu+Z(-.13,-.04,-.12),.05)],kante='#6d6a5e',schlamm=.7,boden=bo+.36),.003,rauh=.007)
    # kurze Neoprenjacke, Aermel ueber dem Ellbogen abgeschnitten
    ja=K.plane('NeoJ',['#28474a','#28474a','#1d2526','#7a4322'],gr=4.6,menge=.75,rau=.68); K.verfall(ja,.65,[(br+Z(.15,-.07,-.03),.055),(br+Z(-.09,-.13,.10),.04),(g('upperarm01.L')+Z(.06,-.03,-.03),.05),(br+Z(.04,.12,.0),.06)],kante='#7d7a6a',blut=[(br+Z(-.13,-.10,-.05),.05)],grau=.2)
    ma=L.mantel('Jacke',ja,saum=.565,fall=.02,dick=.014,rest=.07,biege=2.2,bilder=56,aermel=.47,zack=.03,offen=.028,wand=.006,seite=.01,risse=((60,.07),(120,.05),(205,.09),(280,.06)))
    grund(L,'shoes03',gu); sr_=np.isin(r,[7,8])&(L.A[:,2]<knie-.10)&(L.A[:,2]>fuss-.02)&(L.A[:,0]>0); L.schale('Schaft',sr_,.020,gu,.004,rauh=.012)
    nah=stoffe(L); bv=baum(nah,L)
    # Gurtzeug: Hueftgurt, Beinschlaufen, Schultergurte, Karabiner
    c=hu+Z(0,0,.095); p=gurt('Guertel',bv,c,(0,.05,1),.052,rm,.004,.006,10); vorn=min(p,key=lambda q:q.y); koerperform('Platte','wuerfel',st,(.07,.012,.055),vorn+Z(0,-.007,0),None,.004)
    for h,s in(('L',1),('R',-1)):
        ob_=g(f'upperleg01.{h}').lerp(g(f'lowerleg01.{h}'),.20); d=(g(f'lowerleg01.{h}')-g(f'upperleg01.{h}')).normalized(); q=gurt('Bein',bv,ob_+Z(.006*s,0,0),d+Z(-.35*s,0,0),.036,rm,.003,.005,8,72,.19); v_=min(q,key=lambda a:a.y); w_=min(p,key=lambda a:(a-v_).length); gurt_=[(lambda a:(bv.ray_cast(a+Z(0,-.25,0),Z(0,1,0))[0] or a)+Z(0,-.006,0))(w_.lerp(v_,t)) for t in np.linspace(0,1,7)]
        me_=bpy.data.meshes.new('Steg'); me_.from_pydata([tuple(a+Z(x,0,0)) for a in gurt_ for x in(-.014,.014)],[],[(2*i,2*i+1,2*i+3,2*i+2) for i in range(6)]); o=obj('Steg',me_); mod(o,'SOLIDIFY',thickness=.005); o.data.materials.append(rm); koerperform('Schnalle','wuerfel',st,(.044,.008,.026),v_+Z(0,-.006,0),None,.002)
    bs=baum(nah); traeger('Schulter',bs,br+Z(.095,0,.05),(1,.0,.10),.038,rm,c.z); traeger('Schulter',bs,br+Z(-.095,0,.05),(1,.0,-.10),.038,G['F'][1],c.z); bz_=gurt('Brust',bv,br+Z(0,0,.105),(0,.06,1),.034,rm,.006,.005,10); bv_=min(bz_,key=lambda q:q.y)
    def karabiner(q,gr=.026,m_=st): rohr('Kara',[q+Z(gr*.55*math.cos(w),-.008+.004*math.sin(w*2),-gr+gr*1.25*math.sin(w)) for w in np.linspace(0,2*math.pi,18,endpoint=False)],.0036,m_,True)
    ra_=lambda q,w=.018: q+(lambda d:d.normalized()*w)(Z(q.x-c.x,q.y-c.y,0)); karabiner(ra_(bv_),.030); karabiner(ra_(min(p,key=lambda q:(q-c-Z(.09,-.2,0)).length))); karabiner(ra_(min(p,key=lambda q:(q-c-Z(-.10,-.2,0)).length)),.026,al)
    # Seilrolle an der linken Huefte: Winde mit Kurbel
    t=max(p,key=lambda q:q.x); m=t+Z(.050,.060,-.055); q=Matrix.Rotation(math.radians(90),3,'Y')@Matrix.Rotation(math.radians(6),3,'X')
    for s in(-1,1):
        koerperform('Scheibe','zyl',ru,(.185,.185,.008),m+Z(s*.036,0,0),q,.002,40)
        for a_ in range(5): w=a_*2*math.pi/5+.3; koerperform('Bo','kugel',st,(.012,.012,.012),m+Z(s*.041,.062*math.cos(w),.062*math.sin(w)),q,seg=8)
    koerperform('Halter','wuerfel',me,(.012,.09,.12),t+Z(.004,.045,-.035),None,.004)
    for j in range(3):
        for i in range(7-j%2):
            w=ring(m+Z(-.028+.0045*(j%2)+i*.0092,0,0),.046+j*.0105,.046+j*.0105,q,36,.0025,i+j*3); rohr('Wickel',w,.0052,G['hanf'],True)
    koerperform('Nabe','zyl',al,(.05,.05,.03),m+Z(.050,0,0),q,.004); rohr('Kurbel',[m+Z(.066,0,0),m+Z(.070,.03,-.035),m+Z(.070,.05,-.055),m+Z(.105,.05,-.055)],.0055,st); koerperform('Griff','zyl',hz,(.022,.022,.038),m+Z(.105,.05,-.055),(0,math.pi/2,0),.003,14); koerperform('Lampe','kugel',K.licht('Amber','#ff9a2e',5),(.011,.011,.011),t+Z(.016,-.03,.026),seg=10)
    if waffe: waffen.bauen(L,waffe,hw)
    else:
        # Harpune ueber der rechten Schulter: Rohr, Holzschaft, Gummizuege, Speer mit Widerhaken
        X=TA; se=Z(0,0,1).cross(X).normalized(); hoch=X.cross(se).normalized(); Q=Matrix((se,hoch,X)).transposed(); pt=lambda l,h=0,s=0: TO+X*l+hoch*h+se*s
        stab('Lauf',pt(-.10),pt(.86),.0150,me); koerperform('Kolben','wuerfel',hz,(.034,.062,.16),pt(-.17,-.012),Q,.010); koerperform('Kappe','wuerfel',gu,(.037,.068,.014),pt(-.255,-.012),Q,.004); koerperform('Kasten','wuerfel',ru,(.034,.046,.12),pt(.135,-.014),Q,.004); rohr('Abzug',[pt(.10,-.035),pt(.10,-.062),pt(.15,-.066),pt(.165,-.036)],.0032,st); koerperform('Muendung','wuerfel',al,(.050,.056,.055),pt(.84,.004),Q,.006)
        rohr('Speer',[pt(.12,.022),pt(.5,.0225),pt(1.12,.022)],.0050,st); koerperform('Spitze','kegel',st,(.020,.020,.075),pt(1.15,.022),Q,.0006,8)
        for s in(-1,1): rohr('Haken',[pt(1.105,.022),pt(1.085,.022+.0,s*.012),pt(1.05,.022,s*.030)],.0030,st); rohr('Zug',[pt(.83,.004,s*.026),pt(.55,.014,s*.024),pt(.25,.020,s*.016),pt(.215,.030,0)],.0058,gu)
        for l in(.30,.62): koerperform('Schelle','zyl',ru,(.040,.040,.020),pt(l),Q,.002,20)
        lauf=baum([o for o in bpy.data.objects if o.name.startswith('Lauf')]); achse(lauf,pt(-.055),pt(.055),8,.020,G['vb'],weit=.04,ab=.0004,wirr=.08,dick=.0012); achse(lauf,pt(.44),pt(.50),4,.022,G['kb'],weit=.04,ab=.001)
        ru2=[pt(.80,-.02),pt(.55,-.10),pt(.32,-.16)+Z(.05,0,0),g('spine01')+Z(-.03,.17,-.05),br+Z(.06,.17,-.16),hu+Z(.15,.13,.05),m+Z(0,.055,.03)]
        from mathutils.geometry import interpolate_bezier
        fein=[]; 
        for i in range(len(ru2)-1):
            a,b=Vector(ru2[i]),Vector(ru2[i+1]); ta=(Vector(ru2[min(i+1,len(ru2)-1)])-Vector(ru2[max(i-1,0)]))/6; tb=(Vector(ru2[min(i+2,len(ru2)-1)])-Vector(ru2[i]))/6; fein+=interpolate_bezier(a,a+ta,b-tb,b,14)[:-1]
        seil(fein,.0062,G['hanf'])
    # Haut: vom Wind geroetet, Seilnarben an den Unterarmen
    k=g('head'); R=L.dreh('head'); h=lambda x,y,z:k+R@Z(x,y,z)
    L.koerper(K.wunden(K.haut('Haut','skin_middleage_caucasian_female.jpg','#dcc0b0',schmutz=1),brand=[(h(.062,-.055,.035),.022),(g('lowerarm01.L').lerp(g('wrist.L'),.72),.028)],schorf=.42,russ=[(h(.033,-.095,.058),.024),(h(-.033,-.095,.058),.022),(h(.05,-.07,.0),.022),(kr+Z(0,-.05,-.17),.05)],blass=.24,blut=[(h(-.022,-.12,.020),.010)]),drunter=.005); L.augen('eyes_grey.png'); L.brauen(4,'#4a3a2a',True)
    bk=baum([o for o in L.teile if o.name.startswith('Koerper')]); nm=K.haut('N','skin_middleage_caucasian_female.jpg','#9a5546',schmutz=.3)
    for hd,ts in(('L',(.30,.36,.44,.58,.64)),('R',(.34,.42,.48,.62))):
        a,b=g(f'lowerarm01.{hd}'),g(f'wrist.{hd}'); d=(b-a).normalized()
        for t_ in ts: q_,_=umlauf(bk,a.lerp(b,t_),d+Vector(rng.normal(0,.16,3)),-.0006,60,.075,2); n_=int(rng.integers(0,60)); q_=q_[n_:]+q_[:n_]; rohr('Narbe',q_[:int(rng.integers(34,52))],.0021,nm)
    nb=[bk.ray_cast(h(-.024+.050*t,-.3,.040-.012*t),R@Z(0,1,0))[0] for t in np.linspace(0,1,14)]; rohr('Narbe',[x+Z(0,.0010,0) for x in nb if x],.0016,nm)
    bv,alle=huelle(L)
    achse(alle,g('lowerarm01.L').lerp(g('wrist.L'),.86),g('finger3-1.L').lerp(g('wrist.L'),.45),6,.026,G['vb'],ab=.0012,weit=.075,wirr=.14); achse(alle,kr+Z(0,0,-.02),kr+Z(0,0,.055),4,.034,G['vb'],weit=.13)
    for x,z,gx,gy,m_,w_ in((.09,-.02,.07,.08,2,-9),(-.10,.09,.06,.06,0,14)): flicken(bv,br+Z(x,-.4,z),(0,1,0),(gx,gy),G['F'][m_],G['naht'],w_)
    flicken(alle,kl+Z(.01,-.25,.18),(0,1,0),(.085,.10),G['F'][0],G['naht'],7); flicken(bv,br+Z(-.05,.4,-.02),(0,-1,0),(.11,.12),G['F'][2],G['naht'],-12)
    # Haare: rechts abrasiert, links lang, vom Salz gebleicht und verfilzt
    kj=L.J['head____head']; du=K.strang('D','#241a12',.8,grau=.05); sa=K.strang('S','#2e2015',.85,grau=.07,streu=.6); ob=lambda p:p[2]>kj[2]+.112+.018*noise.noise(Vector(p)*45)-.25*max(0,p[1]-kj[1]+.03) and p[2]>kj[2]+.015
    haare(L,'Kurz',lambda p:ob(p) and p[0]<-.018,17000,.007,du,lambda p,n:n*.8+Z(0,.4,-.4),.00015,.05,.6)
    filz(haare(L,'Lang',lambda p:ob(p) and p[0]>=-.026+.02*noise.noise(Vector(p)*50) and noise.noise(Vector(p)*30)>-.32,5200,lambda p:.115+.10*noise.noise(Vector(p)*36),sa,lambda p,n:Z(.55,.55,-.25)+n*.25,.00021,.22,.7,2.4),70,.92)
    fransen(L,ma,520,.022,G['faden']); fransen(L,ho,160,.03,G['faden'])
    return L
if __name__=='__main__':
    for n in sys.argv[1:]:
        t=time.time(); L={'krause':krause,'vesna':vesna,'bolle':bolle,'strippe':strippe2.bau,'kira':kira}[n](); print(n,'gebaut',time.time()-t,flush=True); strippe2.bilder(L,n+'2'); print(n,time.time()-t,flush=True)
