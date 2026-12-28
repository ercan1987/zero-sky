import sys
"""Der Abholer: weisser Taucheranzug mit Motor, Kugelhelm, Luftflaschen und Schlauch. Sauber, wo alles andere dreckig ist."""
from gegner import *
ALLE=('abholer',)
def abholer():
    neu(); P=form(1,45,.55,.50,1.0,.5)
    po={'spine03':(3,0,0),'spine02':(6,0,0),'spine01':(4,0,0),'neck01':(4,0,0),'head':(-6,0,0),'clavicle.L':(0,0,5),'clavicle.R':(0,0,-5),'upperleg01.L':(-7,8,3),'upperleg01.R':(5,-8,-3),'lowerleg01.L':(13,0,0),'lowerleg01.R':(7,0,0)}
    TO=Z(-.50,-.42,.50); TA=Z(-.03,.02,1).normalized(); TA=greif(P,po,'R',TO,TA,.0180,pol=(-.6,.7,-.5)); haengen(P,po,'L',(.62,-.20,.12)); L=rahmen(P,po); r=REG; ko=np.arange(len(r))<13380
    G=zeug(); g=L.gel; br=g('spine02'); bo=float(L.B[:13380,2].min()); hu=(g('upperleg01.L')+g('upperleg01.R'))/2; kl,kr=g('lowerleg01.L'),g('lowerleg01.R')
    em=altblech('Email','#e4e6e0',.10,.32); ra=altblech('Rand','#aeb4b0',.22,.35); st=altblech('Stahl','#8b9492',.15,.3); du=altblech('Dunkel','#2e3536',.2,.4); gu=K.gummi('Gu','#1b1d1e',.6); sch=K.gummi('Schlauch','#d9d7cc',.5); rot=altblech('Rot','#8e1f18',.12,.35); kalt=K.licht('Kalt','#cfefff',11); rl=K.licht('Rotlicht','#ff3a22',6)
    # Gummierter weisser Anzug, prall und fast ohne Flecken
    an=K.verfall(K.oelzeug('Anzug','#d8dbd4','#8c918b',.22,.42),.0,[],kante='#c9ccc4',schlamm=.55,boden=bo+.20,grau=.05)
    hand=(((L.A-L.J['wrist.L____head'])**2).sum(1)<.07**2)|(((L.A-L.J['wrist.R____head'])**2).sum(1)<.07**2); fz=L.J['foot.L____head'][2]
    m=np.isin(r,[2,3,4,5,7,8])&~hand&ko&(L.A[:,2]>fz+.02)&(L.A[:,2]<L.J['neck01____head'][2]-.040); o=L.schale('Anzug',m,.046,an,.004,sub=2); o.modifiers.clear(); mod(o,'SMOOTH',iterations=7,factor=.5); t=bpy.data.textures.new('F','CLOUDS'); t.noise_scale=.11; t.noise_depth=1; q=mod(o,'DISPLACE',strength=.034,mid_level=.42); q.texture=t; mod(o,'SUBSURF',levels=1,render_levels=1); mod(o,'SOLIDIFY',thickness=.004,offset=1); mod(o,'SUBSURF',levels=1,render_levels=1)
    L.schale('Handschuh',(np.isin(r,[6])|hand)&ko&(np.isin(r,[5,6])),.009,K.oelzeug('Hand','#23282a','#101314',.4,.45),.003)
    L.kleid('proxies/shoes_shoes03.pack',K.oelzeug('Stiefel','#2b3032','#141718',.4,.45)); nah=stoffe(L); bv=baum(nah,L); alle=baum(nah)
    for h in 'LR':
        f=g(f'foot.{h}'); koerperform('Blei','wuerfel',du,(.150,.33,.050),Z(f.x*1.04,f.y-.075,bo+.020),(0,0,(.12 if h=='L' else -.12)),.010); koerperform('Kappe_','wuerfel',ra,(.140,.10,.075),Z(f.x*1.04+(.012 if h=='L' else -.012),f.y-.190,bo+.055),(0,0,(.12 if h=='L' else -.12)),.024)
        a,b=g(f'lowerarm01.{h}'),g(f'wrist.{h}'); d=(b-a).normalized(); koerperform('Manschette','zyl',ra,(.150,.150,.040),a.lerp(b,.86),d.to_track_quat('Z','Y').to_matrix(),.005,30)
        for t_ in(.76,.80): rohr('Ring',ring(a.lerp(b,t_),.072,.072,d.to_track_quat('Z','Y').to_matrix(),28),.008,gu,True)
        a,b=g(f'upperarm01.{h}'),g(f'lowerarm01.{h}'); gurt('Band',alle,a.lerp(b,.62),(b-a).normalized(),.040,gu,.002,.008,6,60,.17)
        a,b=g(f'upperleg01.{h}'),g(f'lowerleg01.{h}'); gurt('Band',alle,a.lerp(b,.50),(b-a).normalized(),.050,gu,.002,.008,6,60,.22)
        # Motoren an Knien und Ellbogen: der Anzug geht, nicht der Mensch darin
        s=1 if h=='L' else -1; koerperform('Motorb','zyl',ra,(.085,.085,.045),b+Z(s*.105,0,0),(0,math.pi/2,0),.006,26); koerperform('Achseb','zyl',du,(.034,.034,.054),b+Z(s*.110,0,0),(0,math.pi/2,0),.003,18)
        a2,b2=g(f'lowerarm01.{h}'),g(f'wrist.{h}'); koerperform('Motora','zyl',ra,(.070,.070,.040),a2+Z(s*.075,.01,0),(0,math.pi/2,0),.005,24)
    kr_=L.dreh('spine01'); koerperform('Kragen','zyl',gu,(.400,.370,.150),g('neck01')+Z(0,-.005,-.085),kr_,.045,48); koerperform('Hals_','zyl',gu,(.300,.290,.200),g('neck01')+Z(0,-.005,.03),kr_,.02,40)
    # Helm: weisse Kugel, ein rundes Fenster, dahinter nichts als Licht
    Rn=L.dreh('spine01'); nk=g('neck01')+Z(0,-.005,-.030); hk=nk+Rn@Z(0,-.010,.205)
    for z,ra_,ri in((0,.190,.020),(.030,.178,.015),(-.034,.212,.016)): rohr('Halsring',ring(nk+Rn@Z(0,0,z),ra_,ra_*.95,Rn,60),ri,ra,True)
    for i in range(12): w=i*math.pi/6; koerperform('Schraube','zyl',st,(.022,.022,.034),nk+Rn@Z(.196*math.cos(w),.188*math.sin(w),.006),Rn,.002,6)
    koerperform('Helm','kugel',em,(.385,.400,.390),hk,Rn,seg=64); vor=(Rn@Z(0,-1,.02)).normalized(); qf=vor.to_track_quat('Z','Y').to_matrix(); fe=hk+vor*.170
    koerperform('Tubus','zyl',ra,(.250,.250,.075),fe,qf,.012,48); koerperform('Scheibe','zyl',K.glas('Glas','#0b1416',.05),(.196,.196,.078),fe+vor*.004,qf,.004,48); koerperform('Tiefe','zyl',K.licht('Innen','#5fa9b8',.55),(.070,.070,.004),fe+vor*.0445,qf,0,40)
    for i in range(8): w=i*math.pi/4+.39; koerperform('Bolzen','zyl',st,(.020,.020,.018),fe+vor*.040+qf@Z(.112*math.cos(w),.112*math.sin(w),0),qf,.002,6)
    for s in(-1,0,1): rohr('Gitter',[fe+vor*.052+qf@Z(s*.052,-.100,0),fe+vor*.064+qf@Z(s*.052,0,0),fe+vor*.052+qf@Z(s*.052,.100,0)],.0055,st)
    for s in(-1,1): c=hk+Rn@Z(s*.188,.0,.0); koerperform('Seite','zyl',ra,(.105,.105,.040),c,(0,math.pi/2,0),.006,30); koerperform('Seitl','zyl',gu,(.066,.066,.046),c,(0,math.pi/2,0),.003,26)
    # Stirnlampe
    la=hk+Rn@Z(0,-.105,.190); koerperform('Lampenarm','zyl',st,(.030,.030,.07),la+Rn@Z(0,.030,-.030),Rn,.003,14); koerperform('Lampe','zyl',ra,(.105,.105,.085),la,qf,.012,32); koerperform('Birne','zyl',kalt,(.082,.082,.006),la+vor*.045,qf,0,32)
    # Brustplatte mit elf Strichen
    Rb=L.dreh('spine02'); C=br+Rb@Z(0,-.232,.030); koerperform('Platte_','wuerfel',em,(.330,.055,.270),C,Rb,.024); f=C+Rb@Z(0,-.030,0); koerperform('Leiste','wuerfel',du,(.262,.006,.090),f+Rb@Z(0,-.001,.050),Rb,.004)
    for i in range(11): koerperform('Strich','wuerfel',rl if i==0 else ra,(.0085,.006,.058),f+Rb@Z(-.110+.022*i,-.005,.050),Rb,.001)
    text('1 / 11',.060,f+Rb@Z(0,-.0015,-.055),Rb@Matrix.Rotation(math.pi/2,3,'X'),du)
    for s in(-1,1): traeger('Traeger',bv,br+Rb@Z(s*.150,0,.05),(1,0,0),.055,gu,br.z-.02)
    p=gurt('Guertel',bv,hu+Z(0,0,.085),(0,.03,1),.075,gu,.004,.010,8,72,.32)
    for i in range(0,72,8): q_=p[i]; n_=(q_-(hu+Z(0,0,.085))).normalized(); koerperform('Gewicht','wuerfel',ra,(.075,.045,.085),q_+n_*.020,n_.to_track_quat('Y','Z').to_matrix(),.008)
    # Ruecken: zwei Luftflaschen, ein Ventil, der Schlauch. Da ist er verwundbar
    D=br+Rb@Z(0,.235,.060)
    koerperform('Ruecken','wuerfel',ra,(.36,.07,.42),br+Rb@Z(0,.185,.050),Rb,.012)
    for s in(-1,1): c=D+Rb@Z(s*.092,.040,.0); koerperform('Flasche','zyl',rot,(.165,.165,.560),c,Rb,.060,36); koerperform('Flaschh','zyl',st,(.055,.055,.070),c+Rb@Z(0,0,.300),Rb,.005,20); [koerperform('Schelle','zyl',ra,(.176,.176,.022),c+Rb@Z(0,0,z),Rb,.003,36) for z in(-.14,.12)]
    v=D+Rb@Z(0,.050,.345); koerperform('Ventil','zyl',st,(.060,.060,.200),v,Rb@Matrix.Rotation(math.pi/2,3,'Y'),.006,20); koerperform('Hahn','zyl',rot,(.085,.085,.018),v+Rb@Z(0,.045,0),Rb@Matrix.Rotation(math.pi/2,3,'X'),.003,8)
    hh=hk+Rn@Z(.06,.185,-.02); koerperform('Stutzen','zyl',ra,(.075,.075,.050),hh,Rn@Matrix.Rotation(math.pi/2,3,'X'),.005,24)
    def schl(P_,d,n=60,name='Schlauch'):
        L_=[Z(*x) for x in lauf(P_,n)]; rohr(name,L_,d,sch)
        for i in range(2,n-1,2): t_=(L_[i+1]-L_[i-1]).normalized(); rohr('Rippe',ring(L_[i],d*1.02,d*1.02,t_.to_track_quat('Z','Y').to_matrix(),14),d*.20,ra,True)
    schl([v+Rb@Z(.06,.02,0),hh+Z(.10,.13,.05),hh+Z(.02,.10,.02),hh],.021,26)
    # der lange Schlauch zurueck ins Wasser
    e_=D+Rb@Z(-.02,.13,-.24); koerperform('Kupplung','zyl',st,(.085,.085,.085),e_,Rb@Matrix.Rotation(math.pi/2,3,'X'),.006,24); schl([e_,e_+Z(-.01,.10,-.03),e_+Z(-.02,.16,-.14),e_+Z(-.02,.17,-.26)],.026,18,'Leine')
    # Fanghaken: lange Stange mit offenem Ring
    u=TO+TA*((bo+.03-TO.z)/TA.z); o_=TO+TA*((bo+2.06-TO.z)/TA.z); stab('Stange',u,o_,.0175,st); sb=baum([x for x in bpy.data.objects if x.name.startswith('Stange')]); achse(sb,TO-TA*.10,TO+TA*.10,9,.028,gu,weit=.05,ab=.0004,wirr=.0,dick=.002); qs=TA.to_track_quat('Z','Y').to_matrix()
    c=o_+TA*.135; W=[math.radians(-60+i*300/26) for i in range(27)]; rohr('Fang',[c+qs@Z(.135*math.sin(w),0,-.135*math.cos(w)) for w in [math.radians(18+i*300/30) for i in range(31)]],.0125,em); koerperform('Klemme','zyl',ra,(.062,.062,.110),o_-TA*.02,qs,.008,24); koerperform('Funke','kugel',kalt,(.026,.026,.026),o_-TA*.095+Z(0,-.022,0),seg=14)
    rohr('Leitung',[Z(*x) for x in lauf([o_-TA*.10+Z(.02,.02,0),TO+TA*.40+Z(.14,.16,-.04),D+Rb@Z(-.18,.02,.10)],30)],.010,gu)
    gesicht(L,'skin_old_caucasian_female.jpg','#dcd4cb',[],'eyes_ice.png',0,False,.7,braue=0,bton='#c8c2b8') if False else None
    L.koerper(K.haut('Haut','skin_old_caucasian_female.jpg','#dcd4cb',schmutz=.1),drunter=.012); return L
import leute
from leute import anfang,ende_,straehnen,anzug
ALLE=('abholer','lore','intendantin')
def lore():
    """Lore Krause, 79, im offenen Helm: 46 Jahre keine Sonne, kaum Haare, kein Schmutz"""
    c=anfang(0,88,.22,.16,.50,.40,{'head/head-age-incr':.9,'cheek/l-cheek-volume-decr':.6,'cheek/r-cheek-volume-decr':.6,'eyes/l-eye-bag-incr':.7,'eyes/r-eye-bag-incr':.7,'mouth/mouth-laugh-lines-in':.5,'neck/neck-scale-horiz-decr':.3},{'spine02':(3,0,0),'neck01':(4,0,0),'head':(-6,5,3)},(.36,-.14,.08)); L=c.L; g=c.g
    anzug(c,'female_casualsuit02','#c9ccc6',.0); ra=altblech('Rand','#aeb4b0',.22,.35); em=altblech('Email','#e4e6e0',.10,.32); gu=K.gummi('Gu','#1b1d1e',.6); st=altblech('Stahl','#8b9492',.15,.3); Rn=L.dreh('spine01'); nk=g('neck01')+Z(0,-.005,-.020)
    koerperform('Kragen','zyl',gu,(.330,.310,.10),nk-Z(0,0,.035),Rn,.03,48)
    for z,a,ri in((0,.175,.018),(.026,.165,.013),(-.034,.195,.015)): rohr('Halsring',ring(nk+Rn@Z(0,0,z),a,a*.95,Rn,60),ri,ra,True)
    for i in range(12): w=i*math.pi/6; koerperform('Schraube','zyl',st,(.020,.020,.030),nk+Rn@Z(.180*math.cos(w),.172*math.sin(w),.006),Rn,.002,6)
    # der aufgeklappte Helm hinter dem Kopf
    hk=g('head')+Z(0,.19,.11); o=koerperform('Helm','kugel',em,(.42,.30,.42),hk,Matrix.Rotation(-.5,3,'X'),seg=48)
    def s_(a,b_): k=c.k; straehnen(c,'#d9d6cc',lambda p:p[2]>k[2]+.098-.45*max(0,p[1]-k[1]+.03) and p[2]>k[2]-.02,24000,.060,lambda p,n:Z(-p.x*1.2,1.2,-.05),kraus=.03,fallen=.25,norm=.05,bueschel=0,grau=.0,dick=.00026)
    return ende_(c,'skin_old_caucasian_female.jpg','#efe6df','eyes_blue.png',8,'#cfc8bc',[],0,False,.55,(),[],[],10,s_)
def intendantin():
    """Die Intendantin auf dem Bildschirm: gepflegt, muede, keine Falte im Kragen"""
    c=anfang(0,74,.35,.18,.60,.50,{'head/head-age-incr':.4,'cheek/l-cheek-bones-incr':.8,'cheek/r-cheek-bones-incr':.8,'cheek/l-cheek-volume-decr':.4,'cheek/r-cheek-volume-decr':.4,'nose/nose-scale-vert-incr':.4,'mouth/mouth-angles-down':.2,'eyes/l-eye-bag-incr':.8,'eyes/r-eye-bag-incr':.8,'neck/neck-scale-vert-incr':.3},{'spine02':(-1,0,0),'neck01':(-2,0,0),'head':(3,-4,0)},(.34,-.12,.08)); L=c.L; g=c.g; r=REG; ko=np.arange(len(r))<13380
    anzug(c,'female_casualsuit02','#39434a',.0); zz=L.J['neck01____head'][2]; tu=K.textil('Kragen',farbe='#e9e8e2',ton='#c9c8c0',menge=.15,rau=.9,web=500)
    L.schale('Jacke',np.isin(r,[2,4])&ko&(L.A[:,2]<zz+.03),.008,K.textil('Jacke',farbe='#39444b',ton='#2c353b',menge=.2,rau=.92,web=420),.004); schal(L,tu,3,.019)
    if '--koerper' in sys.argv or 1: hs=K.textil('Hosen',farbe='#39444b',ton='#2c353b',menge=.2,rau=.92,web=420); L.schale('Hosen',np.isin(r,[3,7,8])&ko&(L.A[:,2]>c.fz+.02),.007,hs,.003); ki=K.textil('Kittelw',farbe='#dfe1dc',ton='#bfc4c0',menge=.18,rau=.92,web=460); L.mantel('Kittelw',ki,saum=.26,fall=.07,dick=.040,rest=.13,biege=.8,bilder=60,aermel={'L':.95,'R':.95},offen=.10,wand=.004)
    br=c.br; koerperform('Brosche','zyl',altblech('Silber','#c8ccca',.05,.25),(.034,.034,.008),g('neck01')+Z(.02,-.118,-.050),(math.pi/2-.3,0,0),.002,11); [koerperform('Perle','kugel',altblech('Perle','#e9e6da',.0,.2),(.013,.013,.013),c.kf(q*.083,.0,.006),seg=12) for q in(-1,1)]
    def s_(a,b_):
        k=c.k; straehnen(c,'#e4e2da',lambda p:p[2]>k[2]+.098-.45*max(0,p[1]-k[1]+.03) and p[2]>k[2]-.01,34000,.075,lambda p,n:Z(-p.x*1.2,1.2,-.05),kraus=.015,fallen=.25,norm=.05,bueschel=0,grau=.1,dick=.0003); kn=c.kf(0,.060,.185); o=koerperform('Knoten','kugel',K.textil('Kb',farbe='#cfccc2',ton='#b0ada2',menge=.3),(.115,.110,.080),kn,seg=20); monster.fell(o,12000,.03,K.strang('Kn','#e4e2da',.85,grau=.1,streu=.2),None,(.6,.2,.3),.0004,.3)
    return ende_(c,'skin_middleage_caucasian_female.jpg','#ecdcd0','eyes_grey.png' if os.path.exists('/home/claude/figur/npm') and False else 'eyes_ice.png',8,'#8f8a80',[],0,False,.25,(),[],[],10,s_)
