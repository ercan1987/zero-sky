"""Alle Waffen der Spielfigur: erst die Hand dazu stellen (halten), dann den Gegenstand bauen (bauen)"""
from hand import *; from verfall import *; from monster import altblech,lauf,text; import itertools
Z=lambda *a:Vector(a)
def schulter(P,po,h='R'):
    M=posen(P,po); n=f'upperarm01.{h}'; return Vector(B2((M[BN.index(n)]@np.append(P[BM['joints'][next(b for b in BM['bones'] if b['name']==n)['head']]].mean(0),1))[None,:3])[0])
def zweihand(P,po,X,l,h,kn=-.1,r=.022):
    """sucht die bequemste Haltung fuer ein Gewehr: rechte Hand am Griff, linke unter dem Lauf"""
    X=X.normalized(); tr=X.cross(Z(0,0,1)).normalized(); auf=tr.cross(X).normalized(); sh=schulter(P,po); g=(auf*math.sqrt(1-kn*kn)+X*kn).normalized(); best=None
    for x,y,z in itertools.product((.0,.05),(-.20,-.26),(-.13,-.18,-.24)):
        TO=sh+Z(x,y,z); m=[]; q=dict(po); greif(P,q,'R',Vector(TO),g,.015,pol=(-.8,.7,-.5),still=True,mass=m); T=TO+X*l+auf*h; T0=Vector(T); greif(P,q,'L',T,X,r,pol=(.5,0,-1),still=True,mass=m); k=m[0]['knick']+m[-1]['knick']+max(0,abs(m[-1]['dreh'])-125)+(T-T0).length*3000
        if best is None or k<best[0]: best=(k,q,TO,round(m[0]['knick']),round(m[-1]['knick']),round((T-T0).length,3))
    print('Zweihand',best[3:],flush=True); po.update(best[1]); return dict(TO=best[2],X=X,tr=tr,auf=auf,g=g)
def halten(P,po,w):
    L_=(.30,-.10,.03)
    if w=='stange': 
        best=None
        for x,y,z in itertools.product((-.16,-.22),(-.36,-.44),(-.02,.04,-.10)):
            sh=schulter(P,po); T=sh+Z(x,y,z); m=[]; q=dict(po); TA=greif(P,q,'R',T,Z(-.03,.03,1).normalized(),.0165,pol=(-.6,.6,-.6),still=True,mass=m); k=m[-1]['knick']+max(0,abs(m[-1]['dreh'])-50)
            if best is None or k<best[0]: best=(k,q,T,TA)
        print('Stange',round(best[0])); po.update(best[1]); haengen(P,po,'L',L_); return dict(TO=best[2],TA=best[3])
    if w=='axt': TO=Z(-.31,-.25,.09); TA=greif(P,po,'R',TO,Z(-.06,-.88,-.46).normalized(),.0155,pol=(-.6,.7,-.4),kipp=28); haengen(P,po,'L',L_); return dict(TO=TO,TA=TA)
    if w=='messer': TO=Z(-.27,-.34,.18); TA=greif(P,po,'R',TO,Z(.10,-.96,.22).normalized(),.0135,pol=(-.6,.6,-.7),kipp=28); haengen(P,po,'L',L_); return dict(TO=TO,TA=TA)
    if w=='pistole': TO=Z(-.29,-.20,.05); g=greif(P,po,'R',TO,Z(.0,-.93,.36).normalized(),.0145,pol=(-.5,.75,-.4),kipp=28); haengen(P,po,'L',L_); return dict(TO=TO,g=g)
    return zweihand(P,po,Z(.56,-.81,-.15),.250 if w=='nadler' else .33,.081)
def bauen(L,w,h):
    G=dict(vb=K.verband(),kb=K.klebeband(),hanf=K.riemen('Hanf','#8a7550',.95)); ru=altblech('Rost','#4a443a',.95); me=altblech('Blech','#4c5a58',.5); st=altblech('Stahl','#7a7f7c',.45,.35); ge=altblech('Gelb','#a37a24',.45); gs=K.gummi('Gs','#1b1c1b',.7); rm=K.riemen('RiemenW','#241a14'); hz=K.oelzeug('Holz','#4a3422','#241911',.8,.6); ab={o.name for o in bpy.context.scene.objects}; bo=float(L.B[:13380,2].min()); TO=h['TO']; L.mund=[0,0,0]
    if w=='stange':
        TA=h['TA']; u=TO+TA*((bo-TO.z)/TA.z); o=TO+TA*((bo+1.98-TO.z)/TA.z); stab('Stange',u,o,.0155,st); sb=baum([bpy.data.objects[x.name] for x in bpy.data.objects if x.name.startswith('Stange')]); achse(sb,TO-TA*.09,TO+TA*.09,9,.026,G['kb'],weit=.05,ab=.0004,wirr=.08,dick=.0012); q=TA.to_track_quat('Z','Y').to_matrix()
        for t in range(4): koerperform('Isolator','zyl',K.oelzeug('Kera','#6a3f28','#3a2015',.6,.25),(.066-.004*t,.066-.004*t,.016),o-TA*(.17-.034*t),q,.004,24)
        for s in(-1,1): rohr('Zinke',[o-TA*.02,o+TA*.05+Z(s*.042,0,0),o+TA*.16+Z(s*.036,0,0)],.0065,st)
        koerperform('Funke','kugel',K.licht('Blitz','#6fe4ff',9),(.020,.014,.020),o+TA*.10,seg=12); koerperform('Akku','wuerfel',ge,(.055,.045,.11),TO-TA*.30+Z(0,.03,0),q,.006); rohr('Ltg',[Z(*x) for x in lauf([TO-TA*.25+Z(0,.03,0),TO+Z(.03,.05,.05),TO+TA*.35+Z(-.02,.03,0),o-TA*.18],30)],.005,gs); L.mund=list(o+TA*.10)
    elif w=='axt':
        TA=h['TA']; u=TO+TA*.46; o=TO-TA*.22; stab('Stiel',o,u,.0155,hz); sb=baum([x for x in bpy.data.objects if x.name.startswith('Stiel')]); achse(sb,TO-TA*.09,TO+TA*.09,10,.024,G['vb'],weit=.04,ab=.0004,wirr=.08,dick=.0012); ob=Z(1,0,0).cross(TA).normalized(); ob=ob if ob.z<0 else -ob; q=Matrix((ob,TA.cross(ob),TA)).transposed(); c=u-TA*.05
        platte('Blatt',[(-.05,-.05),(.05,-.05),(.11,-.10),(.18,-.11),(.20,.0),(.18,.11),(.11,.085),(.05,.045),(-.05,.045)],me,c,q,.012); koerperform('Motor','zyl',ru,(.068,.068,.10),c-ob*.065,q@Matrix.Rotation(math.pi/2,3,'Y'),.005,22); rohr('Glut',[Z(*x) for x in lauf([c+q@Z(.181,0,-.106),c+q@Z(.201,0,0),c+q@Z(.181,0,.106)],16)],.0045,K.licht('Glut','#ff5a1c',7)); rohr('Zul',[Z(*x) for x in lauf([c-ob*.05-TA*.03,TO+TA*.2-ob*.05,TO+TA*.1-ob*.03],12)],.005,gs); L.mund=list(c+ob*.18)
    elif w=='messer':
        TA=h['TA']; stab('Griff',TO-TA*.065,TO+TA*.065,.0135,hz); ob=Z(1,0,0).cross(TA).normalized(); ob=ob if ob.z>0 else -ob; q=Matrix((ob,TA.cross(ob),TA)).transposed(); platte('Hippe',[(-.014,0),(.016,0),(.022,.12),(.012,.20),(-.030,.27),(-.075,.29),(-.030,.235),(-.010,.17)],st,TO+TA*.065,q,.005); L.mund=list(TO+TA*.3)
    elif w=='pistole':
        g=h['g']; X=Z(1,0,0).cross(g).normalized(); X=X if X.z<0 else -X; X=(X*.97+g*.24).normalized(); tr=X.cross(g).normalized(); auf=tr.cross(X).normalized(); auf=auf if auf.dot(g)>0 else -auf; q=Matrix((X.cross(auf)*-1,auf,X)).transposed(); q=q if q.determinant()>0 else Matrix((X.cross(auf),auf,X)).transposed(); B=TO+auf*.068; pt=lambda l,a=0,s=0: B+X*l+auf*a+q.col[0]*s
        stab('Griff',TO-g*.060,TO+g*.055,.0150,hz); koerperform('Gehaeuse','wuerfel',me,(.044,.062,.17),pt(.045,.010),q,.008); stab('Lauf',pt(.11,.012),pt(.27,.012),.0160,ru)
        for i in range(5): koerperform('Rippe','zyl',st,(.050,.050,.008),pt(.135+.024*i,.012),q,.001,20)
        koerperform('Muendung','zyl',me,(.044,.044,.035),pt(.275,.012),q,.003,20); koerperform('Tank','zyl',ge,(.038,.038,.11),pt(.02,.058),q,.012,18); koerperform('Glimm','kugel',K.licht('Glut','#ff7a2c',6),(.014,.014,.014),pt(-.045,.012),seg=10); rohr('Schl',[Z(*x) for x in lauf([pt(.07,.060),pt(.13,.075),pt(.17,.030)],12)],.005,gs); L.mund=list(pt(.32,.012))
    else:
        X,tr,auf,g=h['X'],h['tr'],h['auf'],h['g']; q=Matrix((tr,auf,X)).transposed(); q=q if q.determinant()>0 else Matrix((-tr,auf,X)).transposed(); B=TO+auf*.085; pt=lambda l,a=0,s=0: B+X*l+auf*a+tr*s; stab('Griff',TO-g*.060,TO+g*.055,.0145,rm); koerperform('Abzug','wuerfel',st,(.008,.030,.010),pt(.018,-.045),q,.002)
        if w=='nadler':
            koerperform('Gehaeuse','wuerfel',ge,(.060,.085,.26),pt(.07,.012),q,.012); koerperform('Kappe','zyl',me,(.085,.085,.075),pt(-.085,.014),q,.010,26); stab('Lauf',pt(.18,.004),pt(.60,.004),.0170,me); stab('Lauf2',pt(.18,.040),pt(.46,.036),.0085,st); koerperform('Vorder','zyl',gs,(.044,.044,.15),pt(.275,-.004),q,.004,20); koerperform('Muendung','zyl',ru,(.048,.048,.07),pt(.60,.004),q,.004,20); koerperform('Trommel','zyl',ru,(.105,.105,.055),pt(.115,-.070),q@Matrix.Rotation(math.pi/2,3,'Y'),.006,30); koerperform('Flasche','zyl',me,(.060,.060,.17),pt(-.02,.085),q,.02,20); koerperform('Glimm','kugel',K.licht('Amber','#ff9a2e',5),(.010,.010,.010),pt(-.02,.045,.032),seg=8); lb=baum([x for x in bpy.data.objects if x.name.startswith('Lauf')]); achse(lb,pt(.42),pt(.48),4,.024,G['kb'],weit=.08,ab=.001); L.mund=list(pt(.66,.004))
        else: # Railharpune
            koerperform('Kolben','wuerfel',hz,(.034,.075,.20),pt(-.15,-.020),q,.012); koerperform('Gehaeuse','wuerfel',me,(.048,.065,.26),pt(.06,.004),q,.008); koerperform('Vorder','zyl',hz,(.044,.044,.20),pt(.33,-.004),q,.006,20)
            for s in(-1,1): stab('Schiene',pt(.17,.020,s*.021),pt(.86,.020,s*.021),.0075,st)
            stab('Lauf',pt(.18,-.004),pt(.80,-.004),.0120,ru); lb=[]
            for i in range(6): koerperform('Spule','zyl',K.blech('Kupfer','#7a4320',.4),(.070,.070,.022),pt(.45+.062*i,.010),q,.003,24)
            rohr('Speer',[pt(.0,.022),pt(1.02,.022)],.0050,st); koerperform('Spitze','kegel',st,(.020,.020,.075),pt(1.05,.022),q,.0006,8)
            for s in(-1,1): rohr('Haken',[pt(1.0,.022),pt(.95,.022,s*.028)],.0030,st)
            koerperform('Akku','wuerfel',ge,(.052,.050,.10),pt(.02,-.060),q,.006); koerperform('Glimm','kugel',K.licht('LichtC','#37d6cf',4),(.012,.012,.012),pt(-.05,.042),seg=10); rohr('Ltg',[Z(*x) for x in lauf([pt(.05,-.07),pt(.20,-.055),pt(.42,-.03)],14)],.005,gs); L.mund=list(pt(1.0,.022))
    for o in bpy.context.scene.objects:
        if o.name not in ab: o['k']='wrist.R'
