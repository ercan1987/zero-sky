from figuren2 import *; from monster import altblech,wurst,lauf,text,basis,chitin,platine,rauh; import monster
def arme_weg(po):
    for q in list(po):
        if q[:5] in('upper','lower') and 'arm' in q: del po[q]
def saege(name,r,n,mat,ort,q,dick=.003,loch=.02,bruch=0):
    """Kreissaegeblatt, optional mit fehlendem Stueck"""
    V=[(0,0,0)];F=[]
    for i in range(n*3):
        w=2*math.pi*i/(n*3); g=math.degrees(w); ra=(r,r*.86,r*.90)[i%3]
        if bruch and g<bruch: ra=r*(.45+.18*noise.noise(Vector((i*.7,1,2))))
        V.append((ra*math.cos(w),ra*math.sin(w),.0025*math.sin(w*2)))
    for i in range(n*3): F.append((0,1+i,1+(i+1)%(n*3)))
    me=bpy.data.meshes.new(name); me.from_pydata(V,[],F); o=obj(name,me); o.matrix_world=Matrix.LocRotScale(Vector(ort),Matrix(q).to_quaternion(),None); o.data.materials.append(mat); mod(o,'SOLIDIFY',thickness=dick,offset=0); koerperform(name,'zyl',mat,(loch*2,loch*2,dick*3),ort,q,.001,16); return o
def gebiss(L,mat,zahn,bis=.030,oben=True):
    """Kiefermaske aus Blech mit Saegezaehnen, folgt dem Gesicht"""
    k=L.J['head____head']; m=(REG==0)&(L.A[:,1]<k[1]-.030)&(L.A[:,2]<k[2]+bis-.35*np.maximum(0,L.A[:,1]-k[1]+.10))&(L.A[:,2]>k[2]-.10)&(np.arange(len(REG))<13380); o=L.panzer('Maske',m,.011,mat,.004,glaettung=14)
    bk=baum([o]); K0=L.gel('head'); R=L.dreh('head')
    for reihe,(z,ri) in enumerate(((.004,-1),(-.042,1))):
        for i in range(9):
            t=(i-4)/4; w=t*1.05; d=R@Z(math.sin(w),-math.cos(w),0); c=K0+R@Z(0,-.045,z-.010*abs(t)*ri); h=bk.ray_cast(c+d*.3,-d)
            if h[0] is None: continue
            q=Matrix((d.cross(R@Z(0,0,1)),d,R@Z(0,0,1))).transposed(); l=.030-.009*abs(t)+rng.normal(0,.002); p=h[0]+d*.0035; V=[p+q@Z(-.0085,0,-ri*.004),p+q@Z(.0085,0,-ri*.004),p+q@Z(rng.normal(0,.002),.006,ri*l)]
            me=bpy.data.meshes.new('Zahn'); me.from_pydata([tuple(x) for x in V],[],[(0,1,2)]); x=obj('Zahn',me); x.data.materials.append(zahn); mod(x,'SOLIDIFY',thickness=.003,offset=0)
    return o
def flosse(L,mat,ort,h,lang,schraeg=0,rumpf='spine02'):
    """Haifischflosse aus genietetem Blech"""
    R=L.dreh(rumpf); q=R@Matrix.Rotation(schraeg,3,'Y')@Matrix((Vector((0,1,0)),Vector((0,0,1)),Vector((1,0,0)))).transposed(); U=[(0,-lang*.52),(h*.35,-lang*.42),(h*.72,-lang*.40),(h,-lang*.50),(h*.93,-lang*.30),(h*.70,-lang*.02),(h*.38,lang*.28),(0,lang*.50)]
    platte('Flosse',U,mat,ort,q,.005)
    for i in range(5): koerperform('Niet','kugel',mat,(.012,.012,.012),Vector(ort)+q@Z(.020,.004,-lang*.42+lang*.20*i),seg=8)
def gesicht(L,bild,ton,brand,auge,schorf=.7,russ=True,blass=.2,weg=None,braue=4,bton='#3a2d22'):
    g=L.gel; R=L.dreh('head'); h=lambda x,y,z:g('head')+R@Z(x,y,z)
    L.koerper(K.wunden(K.haut('Haut',bild,ton,schmutz=1),brand=[((h(*p) if len(p)==3 else p[:3]),r) for p,r in brand],schorf=schorf,russ=[(h(s*.033,-.095,.058),.032) for s in(-1,1)] if russ else [],blass=blass),drunter=.005,**({'weg':weg} if weg is not None else {})); L.augen(auge); L.brauen(braue,bton,True)
def horcher():
    neu(); P=form(1,89,.18,.06,.74,.30,extra={'head/head-age-incr':1,'cheek/l-cheek-volume-decr':1,'cheek/r-cheek-volume-decr':1,'cheek/l-cheek-bones-incr':.7,'cheek/r-cheek-bones-incr':.7,'eyes/l-eye-bag-incr':1,'eyes/r-eye-bag-incr':1,'forehead/forehead-temple-decr':1,'nose/nose-point-down':.5,'nose/nose-scale-vert-incr':.3,'neck/neck-scale-horiz-decr':.7,'mouth/mouth-angles-down':.5,'mouth/mouth-lowerlip-volume-decr':.6,'ears/l-ear-scale-incr':.7,'ears/r-ear-scale-incr':.7})
    po={'spine03':(4,0,0),'spine02':(8,0,2),'spine01':(6,0,0),'neck01':(16,0,0),'neck02':(8,0,0),'head':(-20,6,7),'upperleg01.L':(-6,6,5),'upperleg01.R':(4,-6,-5),'lowerleg01.L':(12,0,0),'lowerleg01.R':(6,0,0)}
    TO=Z(-.36,-.46,.58); TA=Z(-.04,.04,1).normalized(); TA=greif(P,po,'R',TO,TA,.0175,pol=(-.5,.7,-.5)); haengen(P,po,'L',(.40,-.14,.08)); L=rahmen(P,po); r=REG; ko=np.arange(len(r))<13380
    G=zeug(); g=L.gel; br=g('spine02'); bo=float(L.B[:13380,2].min()); hu=(g('upperleg01.L')+g('upperleg01.R'))/2; kl,kr=g('lowerleg01.L'),g('lowerleg01.R')
    ka=altblech('Schrank','#77806c',.45); ru=altblech('Rost','#4a443a',.95); me=altblech('Blech','#4c5a58',.5); st=altblech('Stahl','#5c605e',.4,.38); ms=altblech('Messing','#8a6a2c',.35,.35); gu=K.gummi('Gu','#1d1c19',.7); kab=K.gummi('Kabel','#8a4a1c',.7); kab2=K.gummi('Kabel2','#25292b',.6); kab3=K.gummi('Kabel3','#8d8468',.7); li=K.licht('Amber','#ff8a1e',6)
    # Taucheranzug aus Segeltuch, viel zu weit, gebeult
    an=K.verfall(K.textil('Anzug',farbe='#9a8d6e',ton='#6e6249',menge=1,rau=.95,web=240,boden=bo+.35),.45,[(kl+Z(0,-.10,.02),.08),(g('lowerarm01.L')+Z(.05,0,0),.05),(hu+Z(-.14,-.10,-.15),.06)],kante='#c0b08c',schlamm=.9,boden=bo+.42,blut=[(g('neck01')+Z(0,-.12,-.05),.05)],grau=.15)
    hand=(((L.A-L.J['wrist.L____head'])**2).sum(1)<.07**2)|(((L.A-L.J['wrist.R____head'])**2).sum(1)<.07**2); fz=L.J['foot.L____head'][2]
    m=np.isin(r,[2,3,4,5,7,8])&~hand&ko&(L.A[:,2]>fz+.02)&(L.A[:,2]<L.J['neck01____head'][2]-.045); o=L.schale('Anzug',m,.030,an,.004,sub=2); o.modifiers.clear(); mod(o,'SMOOTH',iterations=5,factor=.5); t=bpy.data.textures.new('F','CLOUDS'); t.noise_scale=.085; t.noise_depth=2; q=mod(o,'DISPLACE',strength=.055,mid_level=.42); q.texture=t; mod(o,'SUBSURF',levels=1,render_levels=1); t2=bpy.data.textures.new('F2','DISTORTED_NOISE'); t2.noise_scale=.060; t2.distortion=1.6; q=mod(o,'DISPLACE',strength=.020,mid_level=.5); q.texture=t2; mod(o,'SOLIDIFY',thickness=.004,offset=1); mod(o,'SUBSURF',levels=1,render_levels=1)
    L.schale('Handschuh',(np.isin(r,[6])|hand)&ko&(np.isin(r,[5,6])),.004,K.oelzeug('Hand','#2a2520','#15120f',.8,.6),.0025)
    L.kleid('proxies/shoes_shoes03.pack',gu)
    nah=stoffe(L); bv=baum(nah,L); alle=baum(nah)
    for h in 'LR': # Bleischuhe, Manschetten
        f=g(f'foot.{h}'); koerperform('Blei','wuerfel',me,(.125,.30,.030),Z(f.x*1.02,f.y-.075,bo+.012),(0,0,(.12 if h=='L' else -.12)),.006); a,b=g(f'lowerarm01.{h}'),g(f'wrist.{h}'); d=(b-a).normalized(); koerperform('Manschette','zyl',ms,(.105,.105,.028),a.lerp(b,.84),d.to_track_quat('Z','Y').to_matrix(),.003,26)
        for t_ in(.78,.90): rohr('Ring',ring(a.lerp(b,t_),.050,.050,d.to_track_quat('Z','Y').to_matrix(),26),.007,gu,True)
        a,b=g(f'lowerleg01.{h}'),g(f'foot.{h}'); d=(b-a).normalized(); gurt('Wade',alle,a.lerp(b,.55),d,.035,G['F'][1],.004,.004,6,60,.19)
    ob=g('upperleg01.L'); 
    for h in 'LR':
        a,b=g(f'upperleg01.{h}'),g(f'lowerleg01.{h}'); d=(b-a).normalized(); gurt('Band',alle,a.lerp(b,.45),d,.045,K.riemen('Rb','#2b2018'),.001,.005,6,60,.19); achse(alle,a.lerp(b,.88),a.lerp(b,.98),3,.045,G['kb'],ab=.002,weit=.17); a,b=g(f'upperarm01.{h}'),g(f'lowerarm01.{h}'); gurt('Band',alle,a.lerp(b,.60),(b-a).normalized(),.035,K.riemen('Rb','#2b2018'),.001,.005,6,60,.13)
    for x,z,gx,gy,m_,w_ in((.13,-.24,.12,.14,0,8),(-.10,-.30,.10,.10,2,-12)): flicken(alle,br+Z(x,-.5,z),(0,1,0),(gx,gy),G['F'][m_],G['naht'],w_)
    for a_,m_,w_ in((kr+Z(0,-.3,.05),1,6),(kl+Z(.02,-.3,-.20),0,-9)): flicken(alle,a_,(0,1,0),(.12,.15),G['F'][m_],G['naht'],w_)
    # Halsring des Helms, der Helm fehlt
    nk=g('neck01')+Z(0,-.005,-.030); Rn=L.dreh('spine01')@Matrix.Rotation(math.radians(8),3,'X'); 
    for z,ra,ri in((0,.150,.016),(.026,.140,.012),(-.028,.165,.012)): rohr('Halsring',ring(nk+Rn@Z(0,0,z),ra,ra*.95,Rn,56),ri,ms,True)
    for i in range(12): w=i*math.pi/6; koerperform('Schraube','zyl',st,(.018,.018,.030),nk+Rn@Z(.156*math.cos(w),.150*math.sin(w),.004),Rn,.002,6)
    # Schaltschrank auf der Brust
    Rb=L.dreh('spine02'); C=br+Rb@Z(0,-.235,.045); koerperform('Schrank','wuerfel',ka,(.34,.13,.36),C,Rb,.008); f=C+Rb@Z(0,-.066,0); q=Rb@Matrix.Rotation(math.pi/2,3,'X')
    koerperform('Tuerblatt','wuerfel',ka,(.155,.006,.32),f+Rb@Z(.135,-.045,0),Rb@Matrix.Rotation(-1.05,3,'Z'),.002); koerperform('Innen','wuerfel',gu,(.150,.004,.30),f+Rb@Z(.078,.0,0),Rb); koerperform('Platte','wuerfel',platine('Pl'),(.120,.004,.20),f+Rb@Z(.078,-.004,.03),Rb)
    for i in range(16): a=f+Rb@Z(rng.uniform(.02,.14),-.006,rng.uniform(-.12,.13)); b=f+Rb@Z(rng.uniform(.02,.14),-.006,rng.uniform(-.13,.13)); rohr('Draht',[Z(*x) for x in lauf([a,a.lerp(b,.5)+Rb@Z(0,-.035,-.02),b],12)],rng.uniform(.0025,.005),(kab,kab2,kab3)[i%3])
    for x,z in((-.115,.115),(-.045,.115),(-.115,.045)): koerperform('Uhr','zyl',ms,(.058,.058,.014),f+Rb@Z(x,-.004,z),q,.002,26); koerperform('Blatt','zyl',K.textil('Bl',farbe='#b9ae8c',ton='#8d8363',menge=.6),(.048,.048,.004),f+Rb@Z(x,-.012,z),q,0,24); koerperform('Zeiger','wuerfel',gu,(.003,.022,.002),f+Rb@Z(x,-.0155,z)+q@Matrix.Rotation(rng.uniform(-2,2),3,'Z')@Z(0,.008,0),q@Matrix.Rotation(rng.uniform(-2,2),3,'Z'))
    for i in range(7): koerperform('Schlitz','wuerfel',gu,(.105,.005,.005),f+Rb@Z(-.090,-.002,-.045-.014*i),Rb) # Lautsprecher aus dem Aufzug
    for i in range(3): koerperform('Lampe','kugel',li if i!=1 else gu,(.018,.014,.018),f+Rb@Z(-.055+.022*i,-.004,.055),seg=12)
    text('9',.085,f+Rb@Z(-.030,-.0015,.022-.0),q,gu) if False else None
    for s in(-1,1): traeger('Traeger',bv,br+Rb@Z(s*.125,0,.05),(1,0,0),.045,K.riemen('Rm','#2b2018'),br.z-.02)
    # Rueckenschrank mit Antennen und ausgerissenen Kabeln
    D=br+Rb@Z(0,.235,.05); koerperform('Kasten','wuerfel',ka,(.38,.17,.50),D,Rb,.010); koerperform('Dach','wuerfel',ru,(.41,.20,.012),D+Rb@Z(0,0,.258),Rb,.003)
    for i in range(8): koerperform('Lueft','wuerfel',gu,(.26,.004,.010),D+Rb@Z(0,.087,.17-.026*i),Rb)
    text('9',.20,D+Rb@Z(.0,.089,-.12),Rb@Matrix.Rotation(math.pi,3,'Z')@Matrix.Rotation(math.pi/2,3,'X'),altblech('Weiss','#b3ad98',.3))
    for x,l in((-.15,.42),(.16,.27)): a=D+Rb@Z(x,.03,.26); rohr('Antenne',[a,a+Z(x*.2,.03,l*.6),a+Z(x*.5,.09,l)],.0035,st)
    for i in range(20):
        a=D+Rb@Z(rng.uniform(-.17,.17),rng.uniform(.03,.09),-.25); l=rng.uniform(.35,1.12); l=min(l,a.z-bo-.02); e_=a+Z(rng.normal(0,.08),rng.uniform(.03,.20),-l); p=[a,a+Z(0,.06,-l*.35),e_]
        if l>.95: p[-1]=Z(e_.x,e_.y,bo+.012); p.append(Z(e_.x+rng.normal(0,.10),e_.y+rng.uniform(.08,.26),bo+.010))
        rohr('Kabel',[Z(*x) for x in lauf(p,22)],rng.uniform(.005,.011),(kab,kab2,kab3,gu)[i%4])
    # zwei Parabolschuesseln neben dem Kopf
    kp=g('head')+Z(0,0,.06)
    for s in(-1,1):
        c=kp+Z(s*.235,.055,.035); ax=Z(s*.52,-1,.12).normalized(); q=ax.to_track_quat('Z','Y').to_matrix(); V=[];F=[]
        for i in range(9):
            ra=.155*i/8
            for j in range(36): w=j*math.pi/18; V.append(c+q@Z(ra*math.cos(w),ra*math.sin(w),1.7*ra*ra-.03+(.022*noise.noise(Vector((w*1.6+s,ra*11,s))) if i>5 else 0)))
        for i in range(8):
            for j in range(36): F.append((i*36+j,i*36+(j+1)%36,(i+1)*36+(j+1)%36,(i+1)*36+j))
        me_=bpy.data.meshes.new('Schuessel'); me_.from_pydata([tuple(v) for v in V],[],F); o=obj('Schuessel',me_); o.data.materials.append(K.verfall(altblech('Sch','#8d8a78',.55),.0,grau=.1)); mod(o,'WELD',merge_threshold=.0004); mod(o,'SOLIDIFY',thickness=.004); glatt(o)
        f_=c+q@Z(0,0,.115)
        for j in range(3): w=j*2.094+.5; rohr('Strebe',[c+q@Z(.135*math.cos(w),.135*math.sin(w),.002),f_],.0032,st)
        koerperform('Empf','zyl',ms,(.030,.030,.040),f_,q,.003,16); rohr('Halter',[c-ax*.03,c-ax*.08+Z(0,.02,-.06),D+Rb@Z(s*.15,-.03,.25)],.011,ru)
        e=g('head')+L.dreh('head')@Z(s*.080,.010,.050); koerperform('Buchse','zyl',ms,(.030,.030,.016),e,(0,math.pi/2,0),.002,16); rohr('Nerv',[Z(*x) for x in lauf([e+Z(s*.006,0,0),e+Z(s*.05,.03,-.05),c-ax*.05+Z(0,0,-.03),c-ax*.02],18)],.0055,kab); rohr('Nerv2',[Z(*x) for x in lauf([e+Z(s*.006,.006,-.004),e+Z(s*.03,.06,-.08),D+Rb@Z(s*.10,-.05,.25)],16)],.004,kab2)
    # Schlauch in den Hals
    hl=g('neck01').lerp(g('head'),.55)+Z(.012,-.062,-.012); koerperform('Kanuele','zyl',ms,(.030,.030,.012),hl,(math.pi/2-.3,0,0),.002,18); rohr('Sonde',[Z(*x) for x in lauf([hl,hl+Z(.01,-.045,-.01),nk+Rn@Z(.07,-.10,.05),nk+Rn@Z(.12,-.13,-.02),C+Rb@Z(.10,-.0,.18)],24)],.008,kab3)
    # Schockstange
    u=TO+TA*((bo-TO.z)/TA.z); o=TO+TA*((bo+2.02-TO.z)/TA.z); stab('Stange',u,o,.0165,st); sb=baum([x for x in bpy.data.objects if x.name.startswith('Stange')]); achse(sb,TO-TA*.09,TO+TA*.09,9,.026,G['kb'],weit=.05,ab=.0004,wirr=.08,dick=.0012); qs=TA.to_track_quat('Z','Y').to_matrix()
    for t_ in range(5): koerperform('Isolator','zyl',K.oelzeug('Kera','#6a3f28','#3a2015',.6,.25),(.070-.004*t_,.070-.004*t_,.016),o-TA*(.20-.034*t_),qs,.004,24)
    for s in(-1,1): rohr('Zinke',[o-TA*.02,o+TA*.05+Z(s*.045,0,0),o+TA*.17+Z(s*.038,0,0)],.0065,st)
    koerperform('Funke','kugel',K.licht('Blitz','#6fe4ff',9),(.020,.014,.020),o+TA*.10,seg=12); rohr('Leitung',[Z(*x) for x in lauf([o-TA*.22+Z(.02,.02,0),TO+TA*.35+Z(.10,.12,-.04),D+Rb@Z(-.18,0,.10)],26)],.007,gu)
    gesicht(L,'skin_old_caucasian_male.jpg','#cfc6bb',[((.055,-.03,.075),.03),((-.05,.02,.10),.04)],'eyes_ice.png',.55,True,.5,braue=9,bton='#8a8478')
    k=L.J['head____head']; w=K.strang('W','#6f675a',.8,grau=.3,streu=.35); haare(L,'Rand',lambda p:p[2]<k[2]+.10 and p[2]>k[2]+.0 and p[1]>k[1]+.03 and noise.noise(Vector(p)*24)>.0,1500,.10,w,lambda p,n:n*.5+Z(0,.3,-1),.00018,.2,.5,1.2); haare(L,'Kinn',lambda p:abs(p[0])<.03 and k[2]-.09<p[2]<k[2]-.045 and p[1]<k[1]-.05,260,.05,w,lambda p,n:n*.4+Z(0,-.2,-1),.00018,.2,.5,1.1)
    fransen(L,bpy.data.objects['Anzug'],260,.03,G['faden']); return L
def hai(axt=True):
    neu(); P=form(1,41 if axt else 27,.86 if axt else .60,.42 if axt else .14,.66 if axt else .56,.55,extra={'nose/nose-hump-incr':.6,'nose/nose-width2-incr':.6,'head/head-square':.5 if axt else 0,'head/head-triangular':0 if axt else .4,'chin/chin-width-incr':.4,'forehead/forehead-temple-decr':.3,'neck/neck-scale-horiz-incr':.4 if axt else 0,'cheek/l-cheek-bones-incr':.5,'cheek/r-cheek-bones-incr':.5,'cheek/l-cheek-volume-decr':.5,'cheek/r-cheek-volume-decr':.5,'eyes/l-eye-bag-incr':.6,'eyes/r-eye-bag-incr':.6,'torso/torso-vshape-incr':.3})
    po={'spine03':(6,0,0),'spine02':(8,-6,1),'spine01':(6,0,0),'neck01':(6,4,0),'head':(-14,6,0),'clavicle.L':(0,0,4),'clavicle.R':(0,0,-4),'upperleg01.L':(-16,8,9),'upperleg01.R':(6,-8,-9),'lowerleg01.L':(24,0,0),'lowerleg01.R':(16,0,0)} if axt else {'spine03':(10,0,0),'spine02':(12,10,-2),'spine01':(6,0,0),'neck01':(4,-6,0),'head':(-20,-8,-4),'upperleg01.L':(-24,6,6),'upperleg01.R':(8,-10,-8),'lowerleg01.L':(38,0,0),'lowerleg01.R':(26,0,0)}
    if axt: TO=Z(-.36,-.27,.14); TA=Z(-.10,-.88,-.46).normalized(); TA=greif(P,po,'R',TO,TA,.0155,pol=(-.7,.7,-.4),kipp=28); haengen(P,po,'L',(.42,-.15,.04))
    else: TO=Z(-.27,-.36,.22); TA=Z(.12,-.95,.25).normalized(); TA=greif(P,po,'R',TO,TA,.0135,pol=(-.6,.6,-.7),kipp=28); haengen(P,po,'L',(.36,-.22,.08))
    L=rahmen(P,po); r=REG; ko=np.arange(len(r))<13380; G=zeug(); g=L.gel; br=g('spine02'); bo=float(L.B[:13380,2].min()); hu=(g('upperleg01.L')+g('upperleg01.R'))/2; kl,kr=g('lowerleg01.L'),g('lowerleg01.R'); k=L.J['head____head']
    ru=altblech('Rost','#4a443a',.95); me=altblech('Blech','#4c5a58',.5); st=altblech('Stahl','#7a7f7c',.45,.35); ro=altblech('Rot','#6e211b',.45); rm=K.riemen('Riemen','#241a14'); gu=K.verfall(K.gummi('Gummi','#23241f',.8),0,schlamm=.8,boden=-.55); rot=['#6b1d18','#4c1512','#7d2a1e','#2f2b27']
    L.kleid('proxies/outfit_male_casualsuit04.pack' if axt else 'proxies/outfit_male_casualsuit02.pack',K.verfall(K.textil('Hemd','outfit_male_casualsuit04_solid.jpg' if axt else 'outfit_male_casualsuit02_solid.jpg',ton='#5e564a',menge=1),1.0,[(br+Z(.05,-.17,-.10),.08),(br+Z(-.10,-.14,.05),.06)],blut=[(br+Z(0,-.17,0),.08)]))
    np_=K.verfall(K.plane('Neo',['#1e2224','#292c2b','#3a2420','#1a1c1d'],gr=4.2,menge=.75,rau=.7),.75,[(kr+Z(0,-.07,.03),.08),(kl+Z(0,-.07,0),.07),(hu+Z(.13,-.05,-.18),.06)],kante='#6d6a5e',schlamm=.8,boden=bo+.40); fz=L.J['foot.L____head'][2]; knie=L.J['lowerleg01.L____head'][2]
    zz=np.array([noise.noise(Vector(p)*14) for p in L.A]); m=(np.isin(r,[7,8,3])|((r==2)&(L.A[:,2]<L.J['spine05____head'][2]+.04)))&ko&(L.A[:,2]>fz+(.01 if axt else .13+.05*zz)); ho=L.schale('Hose',m,.007,np_,.003,rauh=.008); rauh(ho,.016,.055)
    # Weste oder Kapuzenjacke aus der Rettungsinsel
    pl=K.verfall(K.plane('Insel',rot,gr=5,menge=.85,rau=.5),.9,[(br+Z(.14,-.10,.0),.06),(br+Z(-.12,-.12,-.12),.07),(br+Z(.02,.14,.02),.08)],kante='#a5866c',blut=[(br+Z(.08,-.14,-.10),.07)],grau=.12,schlamm=.4,boden=bo+.6)
    ma=L.mantel('Weste',pl,saum=.46 if axt else .42,fall=.05 if axt else .08,dick=.020 if axt else .016,rest=.08,biege=1.2,bilder=60,achsel=.165,ohne_arm=('L','R') if axt else ('L',),aermel=.52,zack=.055,offen=.05 if axt else .02,wand=.005,seite=.0 if axt else .03,risse=((40,.12),(95,.07),(150,.14),(205,.09),(260,.13),(320,.10)))
    grund(L,'shoes03',gu); s_=np.isin(r,[7,8])&(L.A[:,2]<knie-.09)&(L.A[:,2]>fz-.02)&ko
    if axt: L.schale('Schaft',s_,.022,gu,.004,rauh=.012)
    else: L.schale('Schiene',s_&(L.A[:,0]<0)&(L.A[:,1]<L.J['foot.R____head'][1]+.0),.030,st,.004)
    # Neoprenhaube, Gebiss
    h_=(r==0)&ko&((L.A[:,2]>k[2]+.098-.30*np.maximum(0,L.A[:,1]-k[1]+.075))|(L.A[:,1]>k[1]+.012)); h_|=(r==1)&ko; hb=L.schale('Haube',h_,.006,K.verfall(K.gummi('Hb','#1f2223' if axt else '#3a1c19',.75),.35,kante='#6d6a5e',schlamm=0,grau=.1),.003,rauh=.006)
    nah=stoffe(L); bv=baum(nah,L); gebiss(L,ru if axt else me,st)
    R=L.dreh('head'); kf=lambda x,y,z:g('head')+R@Z(x,y,z)
    if axt:
        saege('Kamm',.115,16,st,kf(0,.005,.125),R@Matrix.Rotation(math.pi/2,3,'Y'),.004,.012,40)
    else: brille(L,ru,K.glas('Glas','#2a0d0a',.2),False,None,.026)
    flosse(L,st if axt else ro,br+L.dreh('spine02')@Z(.0,.145,.10),.30 if axt else .22,.36 if axt else .27,0)
    # Schulter: gebrochenes Saegeblatt, Kette
    sr=g('upperarm01.L'); d=Z(.72,-.12,.55).normalized(); q=d.to_track_quat('Z','Y').to_matrix(); sz=.135 if axt else .10
    srr=L.J['upperarm01.L____head']; er=L.J['lowerarm01.L____head']; tt=((L.A-srr)@(er-srr))/((er-srr)@(er-srr)); L.panzer('S1',(np.isin(r,[4])&(L.A[:,0]>0)|(np.isin(r,[2])&(L.A[:,0]>.09)&(((L.A-srr)**2).sum(1)<.12**2)))&(tt<.42)&(L.A[:,2]>srr[2]-.10),.030,ro if axt else me,.006); saege('Blatt',sz,14,st,sr+d*.085,q,.004,.018,70 if axt else 0); 
    if axt: d2=Z(-.72,-.12,.55).normalized(); srr=L.J['upperarm01.R____head']; er=L.J['lowerarm01.R____head']; tt=((L.A-srr)@(er-srr))/((er-srr)@(er-srr)); L.panzer('S2',np.isin(r,[4])&(L.A[:,0]<0)&(tt<.40),.028,gu,.008)
    p=gurt('Guertel',bv,hu+Z(0,0,.085),(0,.05,1),.055,rm,.004,.006,8); fr=min(p,key=lambda q:q.y); saege('Schnalle',.048,12,st,fr+Z(0,-.012,0),Matrix.Rotation(math.pi/2,3,'X'),.003,.010)
    gurt('Quer',bv,br,(-.62 if axt else .62,0,.76),.045,rm,.004,.005,12); kt,_=umlauf(bv,hu+Z(0,0,.055),(.12,.05,1),.012,64,glaett=8)
    for i in range(64): a=Vector(kt[i]); b=Vector(kt[(i+1)%64]); t=(b-a).normalized(); q=t.to_track_quat('Z','Y').to_matrix()@Matrix.Rotation(math.pi/2*(i%2),3,'Z'); rohr('Glied',[a+q@Z(.0075*math.cos(w),0,.0125*math.sin(w)) for w in np.linspace(0,2*math.pi,10,endpoint=False)],.0026,st,True)
    for i,(gx,m_) in zip((10,30,50),(((.08,.05,.10),0),((.10,.05,.11),1),((.07,.045,.13),2))): tasche('Tasche',p[i],hu+Z(0,0,.085),gx,G['F'][m_],me)
    # Waffe
    if axt:
        u=TO+TA*.52; o=TO-TA*.24; stab('Stiel',o,u,.0155,ru); sb=baum([x for x in bpy.data.objects if x.name.startswith('Stiel')]); achse(sb,TO-TA*.09,TO+TA*.09,10,.024,G['vb'],weit=.04,ab=.0004,wirr=.08,dick=.0012); ob_=Z(1,0,0).cross(TA).normalized(); ob_=ob_ if ob_.z<0 else -ob_; q_=Matrix((ob_,TA.cross(ob_),TA)).transposed()
        platte('Blatt',[(-.05,-.05),(.05,-.055),(.12,-.12),(.205,-.13),(.230,.0),(.205,.13),(.12,.10),(.05,.05),(-.05,.045)],me,u-TA*.05,q_,.012); koerperform('Motor','zyl',ru,(.075,.075,.11),u-TA*.05-ob_*.07,q_@Matrix.Rotation(math.pi/2,3,'Y'),.005,22)
        gl=K.licht('Glut','#ff5a1c',7); rohr('Glut',[Z(*x) for x in lauf([u-TA*.05+q_@Z(.206,0,-.126),u-TA*.05+q_@Z(.231,0,0),u-TA*.05+q_@Z(.206,0,.126)],16)],.0045,gl); rohr('Zul',[Z(*x) for x in lauf([u-TA*.08-ob_*.05,TO+TA*.2-ob_*.05,TO+TA*.1-ob_*.03],12)],.005,gu)
    else:
        stab('Griff',TO-TA*.065,TO+TA*.065,.0135,rm); ob_=Z(1,0,0).cross(TA).normalized(); ob_=ob_ if ob_.z>0 else -ob_; q_=Matrix((ob_,TA.cross(ob_),TA)).transposed(); koerperform('Parier','wuerfel',ru,(.070,.024,.014),TO+TA*.072,q_,.002)
        platte('Klinge',[(-.016,.0),(.018,.0),(.020,.10),(.030,.12),(.021,.14),(.031,.17),(.021,.19),(.030,.22),(.018,.25),(.0,.36),(-.014,.24)],st,TO+TA*.075,q_,.005); rohr('Summ',[TO+TA*.09+q_@Z(-.010,.004,0),TO+TA*.30+q_@Z(-.008,.004,0)],.0022,K.licht('Cy','#5fe8e0',6)); koerperform('Zelle','zyl',me,(.032,.032,.035),TO-TA*.080,q_,.003,18)
    er_=g('lowerarm01.R'); wr=g('wrist.R'); el=g('lowerarm01.L'); wl=g('wrist.L')
    gesicht(L,'skin_middleage_caucasian_male.jpg' if axt else 'skin_young_caucasian_male.jpg','#cdb09c' if axt else '#d3bba8',[(tuple(g('upperarm01.R').lerp(er_,.6))+(0,),.07),(tuple(el.lerp(wl,.35))+(0,),.06),((.05,-.07,.09),.03)],'eyes_grey.png' if axt else 'eyes_ice.png',.8,True,.2,braue=12 if axt else 4)
    bv,alle=huelle(L); achse(alle,er_.lerp(wr,.62),wr,7,.028,G['vb'],ab=.0015,weit=.10); achse(alle,el.lerp(wl,.55),el.lerp(wl,.75),5,.032,G['kb'],ab=.0015,weit=.10); achse(alle,kr+Z(0,0,.02),kr+Z(0,0,.09),4,.036,G['vb'],weit=.13)
    for x,z,gx,gy,m_,w_ in((-.10,-.08,.09,.10,0,8),(.12,-.20,.08,.09,2,-10)): flicken(bv,br+Z(x,-.45,z),(0,1,0),(gx,gy),G['F'][m_],G['naht'],w_)
    fransen(L,ma,1300,.03,G['faden']); fransen(L,ma,110,.10,G['faden']); fransen(L,ho,180,.03,G['faden']); return L
def klinge(): return hai(False)
def schuetze():
    neu(); P=form(0,34,.52,.24,.52,.52,extra={'head/head-oval':.5,'cheek/l-cheek-bones-incr':.7,'cheek/r-cheek-bones-incr':.7,'cheek/l-cheek-volume-decr':.7,'cheek/r-cheek-volume-decr':.7,'eyes/l-eye-bag-incr':.6,'eyes/r-eye-bag-incr':.6,'nose/nose-scale-vert-incr':.3,'neck/neck-scale-horiz-decr':.2})
    po={'spine03':(2,0,0),'spine02':(5,14,0),'spine01':(4,6,0),'neck01':(4,-10,0),'head':(0,-14,-4),'clavicle.L':(0,-8,0),'upperleg01.L':(-14,10,6),'upperleg01.R':(6,-8,-7),'lowerleg01.L':(20,0,0),'lowerleg01.R':(12,0,0)}
    X=Z(.56,-.81,-.15).normalized(); TO=Z(-.15,-.27,.38); tr=(X.cross(Z(0,0,1))).normalized(); auf=tr.cross(X).normalized(); gr_=(auf*.995-X*.10).normalized(); greif(P,po,'R',TO,gr_,.0150,pol=(-.8,.7,-.5)); LO=TO+X*.250+auf*.081; greif(P,po,'L',LO,X,.0220,pol=(.5,0,-1))
    L=rahmen(P,po); r=REG; ko=np.arange(len(r))<13380; G=zeug(); g=L.gel; br=g('spine02'); bo=float(L.B[:13380,2].min()); hu=(g('upperleg01.L')+g('upperleg01.R'))/2; kl,kr=g('lowerleg01.L'),g('lowerleg01.R'); k=L.J['head____head']
    ru=altblech('Rost','#4a443a',.95); me=altblech('Blech','#4c5a58',.5); st=altblech('Stahl','#7a7f7c',.45,.35); ge=altblech('Gelb','#a37a24',.45); rm=K.riemen('Riemen','#241a14'); gu=K.verfall(K.gummi('Gummi','#23241f',.8),0,schlamm=.8,boden=-.55); gs=K.gummi('Gs','#1b1c1b',.7)
    L.kleid('proxies/outfit_female_casualsuit02.pack',K.textil('Hemd','outfit_female_casualsuit02_solid.jpg',ton='#5e564a',menge=1)); fz=L.J['foot.L____head'][2]; knie=L.J['lowerleg01.L____head'][2]
    ho=L.schale('Hose',(np.isin(r,[7,8,3])|((r==2)&(L.A[:,2]<L.J['spine05____head'][2]+.04)))&ko&(L.A[:,2]>fz+.01),.007,K.verfall(K.plane('Neo',['#23292b','#30302c','#1d2022','#3a2b22'],gr=4,menge=.75,rau=.75),.7,[(kr+Z(0,-.07,.02),.075),(kl+Z(.02,-.07,-.05),.06)],kante='#6d6a5e',schlamm=.8,boden=bo+.4),.003,rauh=.008); rauh(ho,.016,.055)
    pl=K.verfall(K.plane('Insel',['#7a2b1b','#8a3a1f','#4c1b15','#3b342c'],gr=4.4,menge=.85,rau=.55),.85,[(br+Z(.12,-.12,-.05),.06),(br+Z(-.14,-.05,-.15),.07),(br+Z(.0,.14,-.05),.09)],kante='#a5866c',grau=.15,schlamm=.45,boden=bo+.55)
    ma=L.mantel('Umhang',pl,saum=.36,fall=.16,dick=.022,rest=.12,biege=.5,bilder=66,aermel={'L':.62,'R':.55},zack=.06,offen=.02,wand=.0035,risse=((25,.18),(60,.10),(100,.22),(140,.12),(180,.26),(225,.14),(265,.22),(310,.16),(345,.10)))
    grund(L,'shoes03',gu,True); L.schale('Handschuh',np.isin(r,[6])&(L.A[:,0]>0)&ko,.0025,K.oelzeug('Hand','#3a2c22','#1b1511',.8,.6),.002)
    # Kapuze
    h_=(((r==0)&((L.A[:,1]>k[1]-.035)|(L.A[:,2]>k[2]+.118)))|(r==1))&ko; kz=L.schale('Kapuze',h_,.030,pl,.004); kz.modifiers.clear(); randglatt(kz,14); mod(kz,'SMOOTH',iterations=8,factor=.6); rauh(kz,.030,.09); mod(kz,'SOLIDIFY',thickness=.004,offset=1); mod(kz,'SUBSURF',levels=1,render_levels=1)
    schal(L,K.verfall(K.textil('Schal',farbe='#4a4234',ton='#2f2a22',menge=.95,rau=.97,web=320),0,grau=.2),3,.021); m_=(r==0)&(L.A[:,1]<k[1]-.020)&(L.A[:,2]<k[2]+.024-.3*np.maximum(0,L.A[:,1]-k[1]+.10))&(L.A[:,2]>k[2]-.10)&ko; o=L.schale('Tuch',m_,.017,K.verfall(K.textil('Tuch',farbe='#6a2a20',ton='#401a15',menge=.9,web=300),.3,kante='#8d6a58'),.003); mm=mod(o,'SMOOTH',iterations=34,factor=.6); o.modifiers.move(len(o.modifiers)-1,0); rauh(o,.012,.035)
    # Zielauge rechts
    R=L.dreh('head'); kf=lambda x,y,z:g('head')+R@Z(x,y,z); q=R@Matrix.Rotation(math.pi/2,3,'X'); c=kf(-.034,-.118,.060); koerperform('Tubus','zyl',me,(.050,.050,.045),c,q,.004,26); koerperform('Tub2','zyl',st,(.040,.040,.040),c+R@Z(0,-.034,0),q,.003,24); koerperform('Linse','kugel',K.glas('Gl','#1a0705',.05),(.034,.034,.012),c+R@Z(0,-.054,0),q); koerperform('Pup','kugel',K.licht('Rot','#ff2a18',6),(.012,.012,.006),c+R@Z(0,-.061,0),q,seg=12); rohr('Dr',[Z(*x) for x in lauf([c+R@Z(-.018,.01,.01),kf(-.095,-.05,.075),kf(-.10,.04,.03)],14)],.004,gs)
    nah=stoffe(L); bv=baum(nah,L)
    # Nadler: Druckluftnagler mit langem Rohr
    q=Matrix((tr,auf,X)).transposed()
    if q.determinant()<0: q=Matrix((-tr,auf,X)).transposed()
    B=TO+auf*.085; pt=lambda l,h=0,s=0: B+X*l+auf*h+tr*s
    stab('Griff',TO-gr_*.060,TO+gr_*.055,.0145,rm); koerperform('Gehaeuse','wuerfel',ge,(.060,.085,.26),pt(.07,.012),q,.012); koerperform('Kappe','zyl',me,(.085,.085,.075),pt(-.085,.014),q,.010,26); stab('Lauf',pt(.18,.004),pt(.66,.004),.0170,me); stab('Lauf2',pt(.18,.040),pt(.50,.036),.0085,st); koerperform('Vorder','zyl',G['kb'] if False else gs,(.044,.044,.15),pt(.275,-.004),q,.004,20); koerperform('Muendung','zyl',ru,(.048,.048,.07),pt(.66,.004),q,.004,20)
    koerperform('Trommel','zyl',ru,(.115,.115,.060),pt(.115,-.075),q@Matrix.Rotation(math.pi/2,3,'Y'),.006,30)
    for i in range(14): w=i*.4488; koerperform('Nagel','zyl',st,(.006,.006,.070),pt(.115+.043*math.cos(w),-.075+.043*math.sin(w)),q@Matrix.Rotation(math.pi/2,3,'Y'),.0005,8)
    koerperform('Abzug','wuerfel',st,(.008,.030,.010),pt(.018,-.045),q,.002); koerperform('Visier','wuerfel',ru,(.014,.030,.10),pt(.06,.075),q,.003); koerperform('Glimm','kugel',K.licht('Amber','#ff9a2e',5),(.009,.009,.009),pt(-.02,.045,-.032 if q.col[0].dot(tr)>0 else .032),seg=8)
    lb=baum([x for x in bpy.data.objects if x.name.startswith('Lauf')]); achse(lb,pt(.46),pt(.52),4,.024,G['kb'],weit=.08,ab=.001)
    # Druckflasche auf dem Ruecken mit Schlauch
    Rb=L.dreh('spine02'); D=br+Rb@Z(.03,.20,.04); koerperform('Flasche','zyl',ge,(.135,.135,.40),D,Rb@Matrix.Rotation(.22,3,'Y'),.045,30); koerperform('Ventil','zyl',st,(.045,.045,.07),D+Rb@Matrix.Rotation(.22,3,'Y')@Z(0,0,.23),Rb,.004,18); rohr('Schlauch',[Z(*x) for x in lauf([D+Rb@Z(.05,0,.26),D+Rb@Z(-.18,-.02,.16),g('lowerarm01.R')+Z(-.09,.06,.05),pt(-.16,-.02),pt(-.11,.01)],34)],.0095,gs)
    for z in(-.09,.09): gurt('Flg',baum([x for x in bpy.data.objects if x.name.startswith('Flasche')]),D+Rb@Matrix.Rotation(.22,3,'Y')@Z(0,0,z),Rb@Matrix.Rotation(.22,3,'Y')@Z(0,0,1),.03,rm,.002,.003,2,40,.15)
    gurt('Quer',bv,br,(.62,0,.76),.045,rm,.005,.005,12); p=gurt('Guertel',bv,hu+Z(0,0,.085),(0,.05,1),.05,rm,.004,.006,8)
    for i in(9,28,48): tasche('Tasche',p[i],hu+Z(0,0,.085),(.085,.05,.10),G['F'][i%3],me)
    flosse(L,st,g('upperarm01.R')+Z(-.045,.0,.045),.13,.17,-.5)
    gesicht(L,'skin_middleage_caucasian_female.jpg','#d6beac',[((.05,-.07,.03),.03)],'eyes_brown.png',.5,True,.2)
    kj=k; du=K.strang('D','#1c1511',.85,grau=.05,streu=.5); filz(haare(L,'Strae',lambda p:p[2]>kj[2]+.098+.02*noise.noise(Vector(p)*30) and p[1]<kj[1]-.048,3600,lambda p:.075+.06*noise.noise(Vector(p)*40),du,lambda p,n:Z(1.1,-.15,-.55)+n*.35,.0002,.2,.5,1.4),26,.9)
    bv,alle=huelle(L); wl,el=g('wrist.L'),g('lowerarm01.L'); achse(alle,el.lerp(wl,.72),wl,5,.026,G['vb'],ab=.0015,weit=.09); achse(alle,kl+Z(0,0,-.10),kl+Z(0,0,-.16),3,.034,G['vb'],weit=.13)
    for x,z,gx,gy,m__,w_ in((-.12,.0,.09,.10,0,8),(.10,-.22,.08,.09,2,-10)): flicken(bv,br+Z(x,-.45,z),(0,1,0),(gx,gy),G['F'][m__],G['naht'],w_)
    fransen(L,ma,1500,.035,G['faden']); fransen(L,ma,120,.12,G['faden']); return L
if __name__=='__main__':
    for n in sys.argv[1:]:
        t=time.time(); L=globals()[n](); print(n,'gebaut',time.time()-t,flush=True); strippe2.bilder(L,n+'2'); print(n,time.time()-t,flush=True)
