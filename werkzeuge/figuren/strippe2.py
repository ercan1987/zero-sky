from hand import *; from verfall import *; from szene import *; import time
Z=lambda *a:Vector(a)
def bau(frau=False,waffe='haken'):
    neu(); P=form(0,41,.45,.13,.60,.5,extra={'nose/nose-hump-incr':.4,'nose/nose-scale-horiz-decr':.3,'nose/nose-trans-in':.35,'head/head-oval':.45,'torso/measure-shoulder-dist-decr':.5,'torso/measure-hips-circ-incr':.4,'torso/measure-waist-circ-decr':.4,'chin/chin-width-decr':.35,'chin/chin-height-decr':.3,'eyes/l-eye-scale-incr':.25,'eyes/r-eye-scale-incr':.25,'head/head-age-incr':.35,'cheek/l-cheek-volume-decr':1,'cheek/r-cheek-volume-decr':.9,'cheek/l-cheek-bones-incr':.8,'cheek/r-cheek-bones-incr':.8,'chin/chin-prominent-incr':.15,'eyes/l-eye-bag-incr':.8,'eyes/r-eye-bag-incr':.7,'eyes/l-eye-height2-decr':.3,'mouth/mouth-angles-down':.4,'mouth/mouth-upperlip-volume-decr':.2,'forehead/forehead-temple-decr':.5,'neck/neck-scale-horiz-decr':.3}) if frau else form(1,41,.42,.16,.55,.5,extra={'nose/nose-hump-incr':.9,'nose/nose-scale-vert-incr':.3,'nose/nose-trans-in':.35,'head/head-rectangular':.5,'head/head-age-incr':.6,'cheek/l-cheek-volume-decr':1,'cheek/r-cheek-volume-decr':.9,'cheek/l-cheek-bones-incr':.5,'cheek/r-cheek-bones-incr':.5,'chin/chin-prominent-incr':.3,'eyes/l-eye-bag-incr':.9,'eyes/r-eye-bag-incr':.8,'eyes/l-eye-height2-decr':.3,'mouth/mouth-angles-down':.4,'forehead/forehead-temple-decr':.6,'neck/neck-scale-horiz-decr':.3})
    po={'spine03':(5,0,0),'spine02':(7,3,2),'neck01':(8,-5,0),'head':(-9,-9,-5),'clavicle.L':(0,0,-7),'clavicle.R':(0,0,4),'upperarm01.L':(6,0,-36),'upperarm01.R':(-2,0,33),'lowerarm01.R':(-46,8,6),'lowerarm01.L':(-20,0,-3),'upperleg01.L':(-8,0,0),'upperleg01.R':(6,0,2),'lowerleg01.L':(13,0,0),'lowerleg01.R':(4,0,0)}
    for q in list(po):
        if q[:5] in('upper','lower') and 'arm' in q: del po[q]
    if waffe=='haken': TO=Vector((-.285,-.235,.055)); TA=Vector((.02,-.90,-.44)).normalized(); TA=greif(P,po,'R',TO,TA,.0125,pol=(-.5,.75,-.4),kipp=28); haengen(P,po,'L',(.30,-.10,.03))
    else: import waffen; hw=waffen.halten(P,po,waffe)
    L=Leib(P,po); r=REG; g=L.gel
    naht=K.riemen('Naht','#9c8a66',.9); vb=K.verband(); kb=K.klebeband(); me=K.blech('Blech','#4b5552',.75); ru=K.blech('Rost','#5b5a50',.98); gu=K.gummi('Gummi','#1d1e1c',.75); kab=K.gummi('Kabel','#70401f',.7); kab2=K.gummi('Kabel2','#25292b',.7); rm=K.riemen('Riemen','#2d231b'); faden=K.strang('Faden','#75664c',.8,streu=.5); hanf=K.riemen('Hanf','#8a7550',.95)
    kl,kr=g('lowerleg01.L'),g('lowerleg01.R'); el,er=g('lowerarm01.L'),g('lowerarm01.R'); br=g('spine02'); hu=(g('upperleg01.L')+g('upperleg01.R'))/2; bo=float(L.B[:13380,2].min())
    # Arbeitshose mit durchgescheuerten Knien
    hose=K.textil('Latz','outfit_male_worksuit01_solid.jpg',normal='outfit_male_worksuit01_normal.jpg',ton='#6a5c4a',menge=.95)
    K.verfall(hose,.55,[(kr+Z(0,-.07,.02),.085),(kl+Z(.02,-.07,-.05),.06),(hu+Z(.10,-.10,-.16),.05),(br+Z(-.03,-.14,-.06),.05)],blut=[(hu+Z(-.12,-.06,-.12),.10)],schlamm=.9,boden=bo+.35)
    ho=L.kleid('proxies/outfit_male_worksuit01.pack',hose)
    # Mantel: rechter Aermel am Ellbogen abgerissen, Saum in Streifen
    pl=K.plane('Plane',['#744326','#5b3a28','#55524a','#38474b','#6a6456'],gr=6.5,menge=.8,rau=.6)
    K.verfall(pl,.75,[(g('upperarm01.L')+Z(.05,-.06,-.02),.055),(el+Z(.02,.04,0),.05),(br+Z(.14,-.09,-.10),.05),(br+Z(-.15,-.04,-.22),.06),(hu+Z(.16,-.02,-.20),.07),(hu+Z(-.12,.12,-.22),.08),(br+Z(.02,.13,.02),.06)],kante='#a5947a',blut=[(br+Z(.13,-.10,-.02),.09)],schlamm=.75,boden=bo+.42,grau=.18)
    ma=L.mantel('Mantel',pl,saum=.25,fall=.17,dick=.013,rest=.10,biege=.5,bilder=74,aermel={'L':.90,'R':.43},zack=.05,risse=((22,.34),(48,.16),(75,.42),(104,.22),(133,.5),(160,.18),(188,.36),(214,.24),(243,.46),(270,.15),(300,.30),(334,.40)),wand=.0035)
    knie=L.J['lowerleg01.L____head'][2]; fuss=L.J['foot.L____head'][2]
    # links Stiefel, rechts Halbschuh mit Klebeband
    L.kleid('proxies/shoes_shoes03.pack',gu); st=np.isin(r,[7,8])&(L.A[:,2]<knie-.06)&(L.A[:,2]>fuss-.02)&(L.A[:,0]>0); L.schale('Schaft',st,.024,gu,.004,rauh=.022)
    hl=(np.isin(r,[6])|(np.isin(r,[5])&(((L.A-L.J['wrist.L____head'])**2).sum(1)<.055**2)))&(L.A[:,0]>0)&(np.arange(len(r))<13380); ml=K.verfall(K.oelzeug('Leder','#3d2c20','#241b14',.8),.5); L.schale('Handschuh',hl,.0025,ml,.002)
    # Haut
    k=g('head'); R=L.dreh('head'); h=lambda x,y,z:k+R@Z(x,y,z)
    hm=K.wunden(K.haut('Haut','skin_old_caucasian_female.jpg' if frau else 'skin_old_caucasian_male.jpg','#e6d2c2',schmutz=1),brand=[(h(-.062,-.05,.03),.052),(g('lowerarm01.R').lerp(g('wrist.R'),.45),.07)],schorf=.9,russ=[(h(.0,-.10,.085),.05),(h(.033,-.095,.058),.026),(h(-.033,-.095,.058),.026)],blass=.28,blut=[(h(.02,-.12,.032),.013)])
    L.koerper(hm,drunter=.006); L.augen('eyes_ice.png'); L.brauen(4,'#4a3a2d',True) if frau else L.brauen(12,'#4a3a2d')
    nah=[o for o in L.teile if o.type=='MESH' and not o.name.startswith(('Koerper','Auge','Braue'))]; bv=baum(nah,L); alle=baum(nah+[o for o in L.teile if o.name.startswith('Koerper')])
    # Strick statt Guertel
    c=hu+Z(0,0,.075); 
    for i in range(2): q,_=umlauf(bv,c+Z(0,0,.016*i),(.05-.1*i,.06,1),.008,90,glaett=6); seil(q,.0085,hanf,True)
    kn=min(q,key=lambda a:a.y); koerperform('Knoten','kugel',hanf,(.035,.03,.03),kn,seg=12); 
    for s in(-1,1): seil([kn+Z(0,0,0),kn+Z(.015*s,-.012,-.04),kn+Z(.028*s,-.008,-.11-.03*s),kn+Z(.02*s,0,-.16-.05*s)][:4] and [kn.lerp(kn+Z(.03*s,-.01,-.17-.04*s),t)+Z(.01*s*math.sin(t*5),-.012*math.sin(t*3),0) for t in np.linspace(0,1,16)],.007,hanf)
    p,_=umlauf(bv,c,(0,.06,1),.004,72,glaett=6)
    tm=K.verfall(K.textil('Beutel',farbe='#5a4c38',ton='#3c3325',menge=.9),.0,schlamm=0); tasche('Tasche',p[6],c,(.095,.055,.14),tm); tasche('Tasche',p[33],c,(.12,.06,.16),tm,me); koerperform('Dose','zyl',ru,(.05,.05,.11),Vector(p[15])+Z(.0,-.025,-.07),(.1,.05,0),.003); seil([Vector(p[15])+Z(0,-.01,t) for t in np.linspace(0,-.03,5)],.004,hanf)
    # Flicken
    stoffe=[K.textil('F1',farbe='#59402c',ton='#46331f',menge=.8),K.textil('F2',farbe='#4b5550',ton='#3a423f',menge=.8),K.textil('F3',farbe='#7d7360',ton='#5f5747',menge=.8)]
    for m_ in stoffe: K.verfall(m_,0,grau=.1)
    for x,y,z,gx,gy,m_,w in((-.10,-.4,.02,.11,.13,1,8),(.13,-.4,-.17,.09,.12,0,-10),(-.13,-.4,-.32,.10,.10,2,5),(.0,-.4,-.10,.07,.06,2,20)): flicken(bv,br+Z(x,y+.2,z),(0,1,0),(gx,gy),stoffe[m_],naht,w)
    for a_,m_,w in((kl+Z(0,-.25,.16),1,-6),(kr+Z(-.01,-.25,-.16),0,9)): flicken(alle,a_,(0,1,0),(.085,.10),stoffe[m_],naht,w)
    for x,z,m_ in((.10,-.12,2),(-.09,-.28,0),(.03,-.42,1)): flicken(bv,br+Z(x,.35,z),(0,-1,0),(.12,.13),stoffe[m_],naht,x*90)
    # Verbaende und Klebeband
    achse(alle,er.lerp(g('wrist.R'),.62),er.lerp(g('wrist.R'),1.02),9,.032,vb,ab=.0015,weit=.10); achse(alle,g('finger3-1.R').lerp(g('wrist.R'),.85),g('finger3-1.R').lerp(g('wrist.R'),.35),4,.024,vb,ab=.0015,weit=.055,wirr=.15)
    achse(alle,kr.lerp(g('foot.R'),.22),kr.lerp(g('foot.R'),.40),5,.04,vb,ab=.007,weit=.115); achse(alle,g('foot.L')+Z(0,.0,.13),g('foot.L')+Z(0,.0,.22),4,.035,kb,ab=.002,weit=.13)
    # Kabel, Trommel mit fehlendem Stueck, Riemen
    bv2=baum(nah,L)
    for i in range(5):
        q,_=umlauf(bv2,br+Z(0,0,-.02+.006*i),(.62+.02*(i%3),0,.72),.014+.011*(i%2)+.003*i,80,glaett=14); q=[a+Z(noise.noise(a*9+Z(i,0,0))*.02,0,noise.noise(a*7+Z(0,i,0))*.024) for a in q]; rohr('Kabel',q,.0085 if i%3 else .0065,kab if i%2 else kab2,True)
    Rb=L.dreh('spine02'); m=br+Rb@Z(0,.255,.05); q=Rb@Matrix.Rotation(math.radians(90),3,'Y')
    for s in(-1,1):
        o=koerperform('Scheibe','zyl',ru,(.36,.36,.012),m+Rb@Z(s*.115,0,0),q@Matrix.Rotation(math.radians(4*s),3,'X'),0,56)
        def beul(b,s=s):
            weg=[f for f in b.faces if len(f.verts)>4]; 
            bmesh.ops.delete(b,geom=weg,context='FACES_ONLY'); top=[v for v in b.verts if v.co.z>0]; bot=[v for v in b.verts if v.co.z<0]
            for T in(top,bot):
                T.sort(key=lambda v:math.atan2(v.co.y,v.co.x)); ri=[T]
                for ra in(.8,.6,.4,.2): ri.append([b.verts.new((v.co.x*ra,v.co.y*ra,v.co.z)) for v in T])
                for a,c_ in zip(ri,ri[1:]):
                    for i in range(len(a)): b.faces.new((a[i-1],a[i],c_[i],c_[i-1]))
            for v in b.verts:
                n=noise.noise(Vector((v.co.x*9,v.co.y*9,s*4))); v.co.z+=n*.022; ra=v.co.xy.length; w=math.degrees(math.atan2(v.co.y,v.co.x))
                if ra>.14 and abs((w-(50 if s>0 else 200)+180)%360-180)<26: v.co.x*=.80+.05*noise.noise(v.co*60); v.co.y*=.80
            bmesh.ops.recalc_face_normals(b,faces=b.faces)
        bearb(o,beul); glatt(o,40)
        for a_ in range(6):
            if (a_+s)%4: w=a_*math.pi/3; koerperform('Bo','kugel',me,(.02,.02,.02),m+Rb@Z(s*.126,.13*math.cos(w),.13*math.sin(w)),q,seg=10)
        koerperform('Nabe','zyl',ru,(.08,.08,.05),m+Rb@Z(s*.13,0,0),q,.004)
    for j in range(3):
        for i in range(11-j):
            if j==2 and i in(2,3,6): continue
            pt=ring(m+Rb@Z(-.092+.0092*j+i*.0185,0,0),.10+j*.017,.10+j*.017,q,44,.006,i); pt=[a+Z(*[noise.noise(a*22+Z(i,j,c_))*.007 for c_ in range(3)]) for a in pt]; rohr('Wickel',pt,.0092,kab if j<2 or i%4 else kab2,True)
    for t0 in range(3): a=m+Rb@Z(-.05+.05*t0,.10,-.06); rohr('Lose',[a,a+Z(.03*t0-.03,.05,-.10),a+Z(.05-.04*t0,.03,-.22-.05*t0),a+Z(.02,.05,-.30-.06*t0)],.008,kab if t0%2 else kab2)
    koerperform('Trag','wuerfel',ru,(.2,.03,.30),br+Rb@Z(0,.13,.04),Rb,.006); gurt('Trage',bv2,br+Z(.105,0,.05),(1,0,0),.034,rm,.004,.004,10)
    q,_=umlauf(bv2,br+Z(-.105,0,.05),(1,0,0),.016,90,glaett=12); seil(q,.008,hanf,True)
    # Pruefgeraet, mit Klebeband befestigt
    a,e=el,g('wrist.L'); d=(e-a).normalized(); bvm=baum([ma]); zw=waffe in('nadler','harpune')
    if not zw: achse(alle,a.lerp(e,.44),a.lerp(e,.52),2,.03,kb,weit=.078); achse(alle,a.lerp(e,.72),a.lerp(e,.80),3,.03,kb,weit=.072)
    au=(Z(1,-.55,.1)-d*Z(1,-.55,.1).dot(d)).normalized(); hh=bvm.ray_cast(a.lerp(e,.63)+au*.3,-au)[0] or a.lerp(e,.63)+au*.05; Rm=Matrix((d.cross(au),d,au)).transposed(); koerperform('Dose','wuerfel',ru,(.062,.10,.03),hh+au*.012,Rm,.005); koerperform('Schirm','wuerfel',K.licht('LichtC','#37d6cf',1.6),(.032,.03,.004),hh+au*.028+d*-.016,Rm,.001)
    for i in range(3): rohr('Draht',[hh+au*.03+d*.03+d.cross(au)*(-.016+.016*i),hh+au*.055+d*(.05+.01*i),hh+au*.02+d*.075+d.cross(au)*(.02*i-.02)],.0022,kab if i%2 else kab2)
    sch=g('upperarm01.L'); rohr('Leitung',[hh+d*-.05+au*.01,a+au*.08+Z(0,0,.02),sch+Z(.055,-.06,-.05),sch+Z(-.05,-.085,.03),g('neck01')+Z(.05,-.03,.03)],.005,kab2)
    sm=K.textil('Schal',farbe='#5a4a3a',ton='#3b3027',menge=.9,rau=.97,web=420); K.verfall(sm,0,blut=[(g('neck01')+Z(.04,-.09,.0),.04)],grau=.2); schal(L,sm,3,.018)
    # Brille: ein Glas fehlt, Rahmen geklebt
    gb=K.glas('Glas','#20302f',.35); e0=brille(L,ru,gb); gl=[o for o in bpy.data.objects if o.name.startswith('Glas')]; sorted(gl,key=lambda o:o.location.x)[-1].data.materials[0]=K.gummi('Leer','#070706',.95)
    if waffe=='haken':
        # Haken: Brechstange, vorn umgebogen, Griff umwickelt
        rohr('Haken',[TO-TA*.13,TO,TO+TA*.20,TO+TA*.40],.0105,ru); q=TO+TA*.40; o_=Vector((0,.44,-.90)).normalized(); rohr('HakenS',[TO+TA*.36,q,q+TA*.05+o_*.02,q+TA*.055+o_*.07,q+TA*.02+o_*.105],.0105,ru); koerperform('HakenE','kugel',ru,(.03,.03,.03),TO-TA*.135,seg=12); st_=baum([x for x in bpy.data.objects if x.name.startswith('Haken')]); achse(st_,TO-TA*.10,TO+TA*.10,12,.022,kb,weit=.04,ab=.0004,wirr=.08,dick=.0012)
        for x in bpy.context.scene.objects:
            if x.name.startswith('Haken') or (x.name.startswith('Wickel') and x.data.users and abs((sum((Vector(v.co) for v in x.data.vertices),Vector())/len(x.data.vertices)-TO).cross(TA).length)<.03 if x.type=='MESH' and len(x.data.vertices) else False): x['k']='wrist.R'
    else: waffen.bauen(L,waffe,hw)
    # Haare lueckig, Kopfverband ueber dem Ohr
    kj=L.J['head____head']; ob=lambda p:p[2]>kj[2]+.125-.25*max(0,p[1]-kj[1]+.03) and p[2]>kj[2]+.015 and noise.noise(Vector(p)*22)>-.10
    haare(L,'Kurz',ob,9500,.008,K.strang('Haar','#1c1713',.8,grau=.10),lambda p,n:n*.8+Z(0,.3,-.4),.00017,.05,.7)
    if frau:
        # Kamm laenger, verfilzt, nach links gekippt; im Nacken einzelne Straehnen
        gr_=K.strang('Haar2','#16241f',.85,grau=.05,streu=.55)
        filz(haare(L,'Oben',lambda p:p[2]>kj[2]+.105 and abs(p[0])<.036 and p[1]>kj[1]-.075 and noise.noise(Vector(p)*30)>-.18,4200,lambda p:.075+.085*noise.noise(Vector(p)*38),gr_,lambda p,n:Z(.55,.55,-.1)+n*.35,.00022,.22,.8,1.9),60,.9)
        filz(haare(L,'Nacken',lambda p:p[1]>kj[1]+.055 and kj[2]+.0<p[2]<kj[2]+.10 and noise.noise(Vector(p)*26)>-.05,2400,lambda p:.10+.07*noise.noise(Vector(p)*40),gr_,lambda p,n:Z(p.x*2,.35,-1)+n*.2,.00022,.2,.6,1.2),40,.85)
        bk=baum([o for o in L.teile if o.name.startswith('Koerper')]); nm=K.haut('N','skin_middleage_caucasian_female.jpg','#8a4a3e',schmutz=.3)
        q=[bk.ray_cast(h(-.012-.016*t,-.3,.012-.062*t),R@Z(0,1,0))[0] for t in np.linspace(0,1,14)]; rohr('Narbe',[x+Z(0,.0011,0) for x in q if x],.0017,nm)
    else: haare(L,'Oben',lambda p:p[2]>kj[2]+.138 and abs(p[0])<.045 and noise.noise(Vector(p)*30)>-.2,2600,lambda p:.055+.04*noise.noise(Vector(p)*50),K.strang('Haar2','#1f3431',.8,grau=.06),lambda p,n:Z(.4,.45,-.1)+n*.5,.00022,.32,.9,1.2)
    ba=lambda p:p[1]<kj[1] and p[2]<kj[2]-.004+.55*max(0,p[1]-kj[1]+.055) and p[2]>kj[2]-.085 and not(abs(p[0])<.028 and kj[2]-.018<p[2]<kj[2]+.004) and noise.noise(Vector(p)*34)>-.22 and not(p[0]<-.03 and p[2]>kj[2]-.03)
    if not frau: haare(L,'Bart',ba,9000,lambda p:.012+.012*noise.noise(Vector(p)*40),K.strang('Bart','#241c15',.8,grau=.18),lambda p,n:n*.7+Z(0,-.1,-.8),.00016,.15,.8)
    # Fransen
    fransen(L,ma,1500,.035,faden); fransen(L,ma,130,.11,faden)
    return L
def bilder(L,n,quer=0,kurz=False):
    bpy.context.scene['kopf']=list(L.gel('head')); bpy.context.scene['boden']=float(L.B[:13380,2].min()); bpy.ops.wm.save_as_mainfile(filepath=f'/home/claude/figur/aus/{n}.blend')
    welt(); flaeche((-1.6,-3,2),(0,0,.1),1.8,200,'#ffe9d0'); flaeche((2.4,1.6,1.4),(0,0,.2),1.2,70,'#8fd6de'); flaeche((-2.0,1.8,1.2),(0,0,.2),1.2,40,'#ffb08a')
    kamera((.9,-4,.5),(0,0,.04),58); male(f'/home/claude/figur/aus/{n}_1.png',700,1000,40)
    k=L.gel('head')+Vector((0,0,.05)); kamera(k+Vector((.18,-1.3,.03)),k+Vector((0,0,-.03)),80); male(f'/home/claude/figur/aus/{n}_k.png',800,800,32)
    for h in '' if kurz else 'RL':
        c=(L.gel(f'finger3-1.{h}')+L.gel(f'wrist.{h}'))/2; w=Vector((-.55 if h=='R' else .55,-1,.25)).normalized(); kamera(c+w*.75,c,55); male(f'/home/claude/figur/aus/{n}_h{h}.png',500,500,16)
if __name__=='__main__':
    t=time.time(); w=len(sys.argv)>1; L=bau(w); print('gebaut',time.time()-t,flush=True); bilder(L,'strippew2' if w else 'strippe2'); print(time.time()-t)
