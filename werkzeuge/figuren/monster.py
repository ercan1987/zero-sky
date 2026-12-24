from hand import *; from verfall import *; from szene import *; import time
Z=lambda *a:Vector(a)
def lauf(p,n=26):
    """Glatte Kurve durch die Punkte (Catmull-Rom)"""
    p=[np.array(q,float) for q in p]; p=[2*p[0]-p[1]]+p+[2*p[-1]-p[-2]]; r=[]; m=len(p)-3
    for i in range(n+1):
        t=i/n*m; k=min(int(t),m-1); t-=k; a,b,c,d=p[k:k+4]; r.append(.5*(2*b+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3))
    return np.array(r)
def wurst(name,punkte,rad,mat,seite=(0,0,1),n=26,m=18,beul=.0,sk=30,kante=0,seg=None,sub=1):
    """Glied mit wechselndem ovalem Querschnitt. rad: Liste (breit,hoch); seite: Richtung der Hoehe"""
    P=lauf(punkte,n); R=lauf([(a,b,0) for a,b in rad],n)[:,:2]; T=np.gradient(P,axis=0); T/=np.linalg.norm(T,axis=1,keepdims=True); s=np.array(seite,float); V=[];F=[]
    for i in range(n+1):
        h=s-T[i]*(s@T[i]); h/=np.linalg.norm(h)+1e-9; b=np.cross(T[i],h)
        for j in range(m):
            w=2*math.pi*j/m; ca,sa=math.cos(w),math.sin(w); q=(abs(ca)**(1+kante)*np.sign(ca),abs(sa)**(1+kante)*np.sign(sa)); p=P[i]+b*q[0]*max(R[i,0],.0004)+h*q[1]*max(R[i,1],.0004)
            if beul: p=p+(p-P[i])*(noise.noise(Vector(p)*sk)*beul+noise.noise(Vector(p)*sk*3.1)*beul*.45)
            V.append(p.tolist())
    for i in range(n):
        for j in range(m): a=i*m+j; b=i*m+(j+1)%m; F.append((a,b,b+m,a+m))
    F.append(tuple(reversed(range(m)))); F.append(tuple(range(n*m,n*m+m))); me=bpy.data.meshes.new(name); me.from_pydata(V,[],F); o=obj(name,me); bearb(o,lambda b: bmesh.ops.recalc_face_normals(b,faces=b.faces)); o.data.materials.append(mat); glatt(o); mod(o,'SUBSURF',levels=sub,render_levels=sub)
    if seg: o['k']=seg
    if name in('Merus','Prop','Carpus','Hand','Arm'): rauh(o,.005,.03); rauh(o,.0025,.010)
    return o
def marke(seg,ab):
    """Alle seit ab neuen Objekte gehoeren zum Glied seg"""
    for o in bpy.context.scene.objects:
        if o.name not in ab and 'k' not in o: o['k']=seg
def rauh(o,st,gr):
    t=bpy.data.textures.new('T','VORONOI' if gr<.03 else 'CLOUDS'); t.noise_scale=gr
    if gr>=.03: t.noise_depth=4
    m=mod(o,'DISPLACE',strength=st,mid_level=.5); m.texture=t; m.texture_coords='LOCAL'
    if any(x.type=='SOLIDIFY' for x in o.modifiers) and o.name.startswith('Hose'): o.modifiers.move(len(o.modifiers)-1,0)
def stand(): return {o.name for o in bpy.context.scene.objects}
def fell(o,n,laenge,mat,maske=None,richt=(0,0,-.5),dicke=.0004,streu=.35,seg=6,name='Fell'):
    me=o.data.copy(); me.transform(o.matrix_world); C=[(np.array(f.center),np.array(f.normal),f.area,[np.array(me.vertices[i].co) for i in f.vertices]) for f in me.polygons if len(f.vertices)==4]; C=[c for c in C if maske is None or maske(c[0],c[1])]
    if not C: return
    a=np.array([c[2] for c in C]); w=rng.choice(len(C),n,p=a/a.sum()); P=np.zeros((n,seg,3))
    for i,k in enumerate(w):
        c,no,_,q=C[k]; u,v=rng.random(2); p=(q[0]*(1-u)+q[1]*u)*(1-v)+(q[3]*(1-u)+q[2]*u)*v; d=no+np.array(richt)*.6+rng.normal(0,streu,3); l=laenge*rng.uniform(.5,1.3)/(seg-1); P[i,0]=p-no*.002
        for j in range(1,seg): d=d+np.array(richt)*.5; d/=np.linalg.norm(d); P[i,j]=P[i,j-1]+d*l
    h=bpy.data.hair_curves.new(name); h.add_curves([seg]*n); h.attributes['position'].data.foreach_set('vector',P.astype(np.float32).ravel()); ra=h.attributes.get('radius') or h.attributes.new('radius','FLOAT','POINT'); ra.data.foreach_set('value',np.tile(np.linspace(1,.3,seg)*dicke,n).astype(np.float32)); x=obj(name,h); h.materials.append(mat)
    if 'k' in o: x['k']=o['k']
    return x
def chitin(name,farbe,dunkel,hell,rau=.34,gruen=.35):
    """Panzer: fleckig, an den Kanten hell gescheuert, unten Schlick, Algenbelag"""
    s=K.Mat(name); c=s.misch(s.rampe(s.rausch(5,8,.7,1.2),.35,.68),farbe,dunkel); c=s.misch(s.rechne('MULTIPLY',s.rampe(s.rausch(42,5,.7),.55,.66),.55),c,hell); c=s.misch(s.rechne('MULTIPLY',s.kanten(.51,.56),.6),c,hell)
    al=s.rampe(s.rausch(8,9,.8,2),.52,.66); c=s.misch(s.rechne('MULTIPLY',al,gruen),c,'#3a4420'); ao=s.rechne('SUBTRACT',1,s.rampe(s.ecken(.03),.3,1)); c=s.misch(s.rechne('MULTIPLY',ao,.75),c,'#15100b')
    s.b.inputs['Coat Weight'].default_value=.25; s.b.inputs['Coat Roughness'].default_value=.25; r=s.rechne('ADD',rau,s.rechne('MULTIPLY',s.rausch(26,6),.35)); h=s.rechne('ADD',s.rechne('MULTIPLY',s.rausch(120,4,.7),.7),s.rechne('MULTIPLY',s.rausch(28,6),1.2)); return s.aus(c,r,0,h,.75,.004)
def altblech(name,lack,rost=.6,rau=.5):
    """Dunkles, altes Blech: Lackreste, Rostlaeufer, kaum blanke Kanten"""
    s=K.Mat(name); r1=s.rausch(7,9,.74,1.0); f=s.rampe(r1,.60-rost*.22,.64-rost*.20); ro_=s.misch(s.rampe(s.rausch(24,6),.3,.7),'#4a2412','#1d100b'); ro_=s.misch(s.rechne('MULTIPLY',s.rampe(s.rausch(60,4),.58,.66),.6),ro_,'#7a4420')
    c=s.misch(s.rechne('MULTIPLY',s.rampe(s.rausch(3,5),.35,.7),.5),lack,'#2a2620'); c=s.misch(f,c,ro_); c=s.misch(s.rechne('MULTIPLY',s.kanten(.56,.64),.35),c,'#7c776c'); ao=s.rechne('SUBTRACT',1,s.rampe(s.ecken(.05),.3,1)); c=s.misch(s.rechne('MULTIPLY',ao,.8),c,'#0f0b08')
    return s.aus(c,s.rechne('ADD',rau,s.rechne('MULTIPLY',f,.35)),s.rechne('SUBTRACT',.55,s.rechne('MULTIPLY',f,.5)),s.rechne('ADD',s.rechne('MULTIPLY',f,-.6),s.rechne('MULTIPLY',s.rausch(60,6),.7)),.6,.0025)
def platine(name):
    s=K.Mat(name); c=s.misch(s.rampe(s.rausch(6,5),.35,.7),'#20472f','#12281c'); v=s.add('ShaderNodeTexBrick'); v.inputs['Scale'].default_value=60; v.inputs['Mortar Size'].default_value=.012; s.link(s.koord(),v.inputs['Vector']); c=s.misch(s.rechne('MULTIPLY',v.outputs['Fac'],.6),c,'#8a7a3a'); return s.aus(s.dreck(c,.8,'#2a2118'),.5,0,s.rausch(80,3),.3,.001)
def text(t,gr,ort,dreh,mat):
    c=bpy.data.curves.new('Text','FONT'); c.body=t; c.size=gr; c.extrude=.0008; c.align_x='CENTER'; c.align_y='CENTER'; o=obj('Text',c); o.matrix_world=Matrix.LocRotScale(Vector(ort),dreh.to_quaternion() if hasattr(dreh,'to_quaternion') else dreh,None); c.materials.append(mat); bpy.context.view_layer.update(); bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active=o; bpy.ops.object.convert(target='MESH'); return bpy.context.object
def basis(vor,auf):
    y=-Vector(vor).normalized(); z=Vector(auf); z=(z-y*z.dot(y)).normalized(); return Matrix((y.cross(z),y,z)).transposed()
def ende(n,boden,kopf,mitte,weit,wk=(-.45,-1,.42),nah=None,b=1000,h=860):
    sc=bpy.context.scene; sc['kopf']=list(kopf); sc['boden']=boden; bpy.ops.wm.save_as_mainfile(filepath=f'/home/claude/figur/aus/{n}.blend')
    welt(); flaeche((-1.6,-3,2),(0,0,.1),1.8,230,'#ffe9d0'); flaeche((2.4,1.6,1.4),(0,0,.2),1.2,90,'#8fd6de'); flaeche((-2.0,1.8,1.2),(0,0,.2),1.2,55,'#ffb08a')
    me=bpy.data.meshes.new('b'); me.from_pydata([(-6,-6,boden),(6,-6,boden),(6,6,boden),(-6,6,boden)],[],[(0,1,2,3)]); o=obj('Boden',me); m=K.Mat('Bo'); o.data.materials.append(m.aus('#2c373f',.55))
    w=Vector(wk).normalized(); kamera(Vector(mitte)+w*weit,mitte,60); male(f'/home/claude/figur/aus/{n}_1.png',b,h,36)
    if nah: kamera(Vector(nah[0])+Vector(nah[1]).normalized()*nah[2],nah[0],70); male(f'/home/claude/figur/aus/{n}_k.png',800,688,32)
def krabbe():
    neu(); ch=chitin('Panzer','#3d3526','#1d1912','#8b7c60',.5,.6); cb=chitin('Bein','#4a3f2b','#241d14','#9a8a68',.5,.4); ba=chitin('Bauch','#7d7053','#4a402d','#b3a582',.55,.25); ho=chitin('Schere','#5e4d33','#2c2217','#cbbd98',.5,.2); sp=K.oelzeug('Spitze','#2a1c12','#120c08',.3,.3); fe=K.strang('Fell','#3a2a18',.9,grau=.05,streu=.5); al=K.strang('Alge','#26300f',.8,streu=.5)
    ru=altblech('Rost','#5a4a3a',.9); me=altblech('Blech','#4c5a58',.55); pl=platine('Platine'); pla=K.verfall(K.textil('Plaste',farbe='#7d7355',ton='#5d553f',menge=.95,rau=.6,web=60),0,schlamm=.6,boden=.42,grau=.1); fo=K.verfall(K.textil('Netz',farbe='#59502f',ton='#3c3a26',menge=.95,web=300),1.1,kante='#8a7a55'); kab=K.gummi('Kabel','#70401f',.7); kab2=K.gummi('Kabel2','#25292b',.6); hf=K.riemen('Tau','#8a7550',.95); gu=K.gummi('Gu','#191a19',.6)
    zm=.44; boden=0.
    # Rueckenpanzer: Wollhandkrabbe, eckig, vier Zaehne je Seite
    NU,NV=120,34; V=[];F=[]
    def umriss(w):
        c,s=math.cos(w),math.sin(w); r=1/(abs(c)**3.1+abs(s)**3.1)**(1/3.1); g=math.degrees(w)%360; z=0
        for a in(-6,-19,-31,-43): 
            for q in((270+90+a)%360,(180-a)%360): z=max(z,math.exp(-((((g-q+180)%360-180))/3.2)**2))
        if 246<g<294: z=-.05+.05*abs(math.sin(math.radians((g-270)*7.5)))*1.6
        return r*(1+.115*z if z>0 else 1+z)
    umriss_=lambda w: 1/(abs(math.cos(w))**3.1+abs(math.sin(w))**3.1)**(1/3.1)
    for i in range(NV+1):
        ro=(i/NV)**.8
        for j in range(NU):
            w=2*math.pi*j/NU; u=umriss(w) if ro>.72 else 1/(abs(math.cos(w))**3.1+abs(math.sin(w))**3.1)**(1/3.1); q=min(1,(ro-.72)/.28) if ro>.72 else 0; r0=1/(abs(math.cos(w))**3.1+abs(math.sin(w))**3.1)**(1/3.1); u=r0*(1-q)+umriss(w)*q; x=.40*u*ro*math.cos(w); y=.345*u*ro*math.sin(w); z=.165*(1-ro**2.7)**.62
            for bx,by,br,bh in((0,-.06,.13,.035),(.17,-.08,.10,.026),(-.17,-.08,.10,.026),(0,.14,.13,.022),(.22,.10,.13,.02),(-.22,.10,.13,.02),(.08,-.21,.05,.02),(-.08,-.21,.05,.02)): z+=bh*math.exp(-((x-bx)**2+(y-by)**2)/br**2)*(1-ro**6)
            z+=(noise.noise(Vector((x*9,y*9,1)))*.016+noise.noise(Vector((x*30,y*30,2)))*.006)*(1-ro**8); V.append((x,y+.0,zm+z))
    for i in range(NV):
        for j in range(NU): a=i*NU+j; b=i*NU+(j+1)%NU; F.append((a,b,b+NU,a+NU))
    m=bpy.data.meshes.new('P'); m.from_pydata(V,[],F); o=obj('Panzer',m); o.data.materials.append(ch); mod(o,'WELD',merge_threshold=.0005); mod(o,'SOLIDIFY',thickness=.012,offset=-1); mod(o,'SUBSURF',levels=2,render_levels=2); rauh(o,.011,.045); rauh(o,.0045,.014); glatt(o); panzer=o
    for s in(-1,1):
        for w,l_ in((-46,.085),(-32,.075),(-18,.062),(-5,.048)):
            a=math.radians(w); q=Z(s*.385*umriss_(a)*math.cos(a),.33*umriss_(a)*math.sin(a),zm+.012); d=Z(s*math.cos(a+.25*0)*.8,math.sin(a)-.75,.10).normalized(); wurst('Zacke',[q-d*.035,q+d*l_*.45+Z(0,0,.004),q+d*l_+Z(0,0,.016)],[(.030,.020),(.020,.014),(.0015,.0015)],ch,(0,0,1),10,12,.12,40)
        for x_ in(.032,.092): wurst('Stirn',[(s*x_,-.300,zm+.030),(s*x_,-.352,zm+.026),(s*x_*1.02,-.380,zm+.018)],[(.026,.018),(.018,.012),(.002,.002)],ch,(0,0,1),8,12,.12,40)
    # Bauchseite
    V2=[(x*.93,y*.93,zm-.012-(z-zm)*.62) for x,y,z in V]; m=bpy.data.meshes.new('B'); m.from_pydata(V2,[],[tuple(reversed(f)) for f in F]); o=obj('Bauch',m); o.data.materials.append(ba); mod(o,'WELD',merge_threshold=.0005); mod(o,'SUBSURF',levels=1,render_levels=1); glatt(o)
    # Mundwerkzeuge, Fuehler, Augen (rechts eine alte Kameralinse)
    for s in(-1,1):
        o=wurst('Mund',[(s*.036,-.318,zm+.0),(s*.040,-.338,zm-.055),(s*.034,-.322,zm-.115)],[(.030,.010),(.034,.013),(.020,.008)],cb,(0,-1,0),12,12,.12,35,.35); fell(o,500,.022,fe,None,(0,-.2,-.6),.0005); wurst('Taster',[(s*.075,-.325,zm-.03),(s*.085,-.35,zm-.07),(s*.055,-.352,zm-.12),(s*.03,-.350,zm-.10)],[(.012,.010),(.011,.010),(.008,.007),(.004,.004)],cb,(0,-1,0),14,10,.1)
        wurst('Fuehler',[(s*.055,-.33,zm+.02),(s*.10,-.42,zm+.09),(s*.19,-.52,zm+.08),(s*.27,-.58,zm+.01)],[(.007,.007),(.004,.004),(.0022,.0022),(.001,.001)],cb,(0,0,1),24,8)
        wurst('Stiel',[(s*.125,-.300,zm+.045),(s*.140,-.335,zm+.075),(s*.148,-.352,zm+.110)],[(.020,.020),(.015,.015),(.018,.018)],cb,(0,1,0),10,12,.1)
        if s>0: koerperform('Auge','kugel',K.glas('Auge','#050606',.05),(.046,.046,.054),(s*.150,-.358,zm+.128),seg=20)
        else:
            q=basis((-.15,-1,.1),(0,0,1))@Matrix.Rotation(math.pi/2,3,'X'); c_=Z(s*.150,-.362,zm+.128); koerperform('Linse','zyl',me,(.062,.062,.060),c_,q,.004); koerperform('Ring','zyl',ru,(.070,.070,.016),c_+Z(-.004,-.026,.003),q,.003); koerperform('Glas','kugel',K.licht('Rot','#ff2a18',4.5),(.030,.030,.012),c_+Z(-.005,-.034,.003),q); rohr('Dr',[c_+Z(0,.03,0),c_+Z(-.01,.08,.02),c_+Z(.02,.14,.0),c_+Z(.05,.2,.05)],.004,kab)
    # Laufbeine: vier Paare
    fuss={}; hueft={}
    for s in(-1,1):
        for i,(w,l,yh) in enumerate(((-28,.86,-.17),(-4,.98,-.06),(20,.98,.06),(47,.82,.17))):
            ab=stand(); a=math.radians(w); d=Z(s*math.cos(a),math.sin(a),0); H=Z(s*.30,yh,zm-.045); fuss_=Z(H.x,H.y,0)+d*(l*.80); Kn=H+d*(l*.40)+Z(0,0,.235-.02*(i%2)); g=f'{"L" if s>0 else "R"}{i}'; hueft[g]=H; fuss[g]=fuss_
            koerperform('Hueft','kugel',ba,(.085,.085,.08),H,seg=14); auf=Z(0,0,1)
            m1=wurst('Merus',[H,H.lerp(Kn,.45)+Z(0,0,.012),Kn-d*.05-Z(0,0,.02)],[(.022,.034),(.030,.052),(.024,.034)],cb,auf,18,16,.10,26,.12); c2=Kn+d*.055+Z(0,0,.0); wurst('Carpus',[Kn-d*.055-Z(0,0,.022),Kn+Z(0,0,.012),c2],[(.021,.028),(.028,.036),(.022,.030)],cb,auf,12,16,.12,30)
            for t in(.35,.6,.85): q=H.lerp(Kn,t)+Z(0,0,.05); wurst('Dorn',[q-Z(0,0,.018),q+d*.012+Z(0,0,.012)],[(.007,.007),(.001,.001)],sp,(0,1,0),5,8)
            marke(g+'m',ab); ab=stand(); mi=c2.lerp(fuss_,.55); aus=(d+Z(0,0,.25)).normalized()
            p1=wurst('Prop',[c2-d*.012,c2.lerp(mi,.5)+aus*.012,mi],[(.020,.026),(.021,.034),(.014,.020)],cb,auf,16,14,.10,28,.1); wurst('Dakt',[mi-(fuss_-mi)*.03,mi.lerp(fuss_,.5)+aus*.022,fuss_],[(.014,.018),(.010,.013),(.0015,.0015)],sp,auf,16,12,.06,40)
            if g=='R1': # verlorenes Glied, durch Bewehrungsstahl ersetzt
                for o in list(bpy.context.scene.objects):
                    if o.name not in ab: bpy.data.objects.remove(o)
                ks=lauf([tuple(c2-d*.05),tuple(c2+d*.02),tuple(c2.lerp(fuss_,.5)+aus*.010),tuple(fuss_)],60)
                rohr('Stahl',[Z(*x) for x in ks],.0125,ru)
                for k in range(17): q=Z(*ks[20+k*2+k//2]); koerperform('Rippe','zyl',ru,(.031,.031,.005),q,(fuss_-c2).to_track_quat('Z','Y').to_matrix()@Matrix.Rotation(.35,3,'X'),.001,12)
                for k in range(3): koerperform('Schelle','zyl',me,(.074-.006*k,.074-.006*k,.013),c2-d*(.035-.022*k),d.to_track_quat('Z','Y').to_matrix(),.002,20)
                rohr('Draht',ring(c2-d*.01,.036,.036,d.to_track_quat('Z','Y').to_matrix(),30,.006,1),.003,kab,True); marke(g+'p',ab); continue
            koerperform('Gel','kugel',ba,(.040,.040,.040),c2,seg=12); marke(g+'p',ab); p1['k']=g+'p'; fell(p1,1300,.036,fe,None,(d.x*.2,d.y*.2,-.7),.0005); m1['k']=g+'m'; fell(m1,500,.026,fe,lambda c,n:n[2]<.2,(0,0,-.6),.0005)
    # Scheren, links die grosse, mit Pelzmanschette
    for s,gr in((1,1.22),(-1,.96)):
        ab=stand(); g='SL' if s>0 else 'SR'; H=Z(s*.235,-.235,zm-.055); E=Z(s*.40,-.40,zm+.045); W_=Z(s*.30,-.57,zm+.0); hueft[g]=H; koerperform('Hueft','kugel',ba,(.10,.10,.09),H,seg=14)
        wurst('Arm',[H,H.lerp(E,.5)+Z(0,0,.02),E],[(.032,.036),(.044*gr,.052*gr),(.036,.044)],cb,(0,0,1),16,16,.12,26); wurst('Carpus',[E+(H-E)*.12,E+Z(s*.02,-.05,.015),W_+Z(0,-.01,0)],[(.030,.034),(.050*gr,.054*gr),(.036*gr,.044*gr)],cb,(0,0,1),14,16,.14,26); koerperform('Gelenk','kugel',ba,(.075*gr,.075*gr,.085*gr),W_,seg=16)
        wurst('Dorn',[E+Z(-s*.02,-.06,.05),E+Z(-s*.05,-.10,.06)],[(.013,.013),(.001,.001)],sp,(0,0,1),6,8); marke(g+'a',ab); ab=stand()
        d=Z(-s*.36,-1,-.16).normalized(); q=W_; hd=wurst('Hand',[q,q+d*.07*gr+Z(s*.012,0,.004),q+d*.17*gr,q+d*.24*gr-Z(s*.022,0,.012)],[(.030,.036),(.060*gr,.082*gr),(.056*gr,.074*gr),(.034*gr,.036*gr)],ho,(0,0,1),20,20,.10,20); u=q+d*.225*gr
        wurst('Fix',[u-Z(0,0,.030*gr)-d*.05,u+d*.08*gr-Z(0,0,.052*gr),u+d*.175*gr-Z(0,0,.018*gr)],[(.030*gr,.030*gr),(.020*gr,.021*gr),(.004,.004)],ho,(0,0,1),16,14,.07,40); marke(g+'h',ab); ab=stand()
        wurst('Daum',[u+Z(0,0,.040*gr)-d*.045,u+d*.075*gr+Z(0,0,.082*gr),u+d*.155*gr+Z(0,0,.050*gr),u+d*.182*gr+Z(0,0,.012*gr)],[(.027*gr,.028*gr),(.021*gr,.023*gr),(.012*gr,.014*gr),(.003,.003)],ho,(0,0,1),18,14,.07,40)
        for t in range(6): koerperform('Zahn','kugel',ho,(.017*gr,.021*gr,.022*gr),u+d*(.012+.026*t)*gr+Z(0,0,(.052-.0045*abs(t-2))*gr),seg=9)
        marke(g+'d',ab); ab=stand()
        for t in range(6): koerperform('Zahn','kugel',ho,(.017*gr,.021*gr,.022*gr),u+d*(.015+.026*t)*gr-Z(0,0,(.036-.003*t)*gr),seg=9)
        hd['k']=g+'h'; fell(hd,7500,.050,fe,lambda c,n,q=q,d=d,gr=gr:.02*gr<(Vector(c)-q).dot(d)<.175*gr,(d.x*.3,d.y*.3,-.55),.0006,.4); marke(g+'h',ab)
    # Beute auf dem Ruecken: Bildroehre, Tastatur, Platinen, Akku, Nummernschild
    bv=baum([panzer]); auf_=lambda x,y,h=0:(lambda r:(r[0]+r[1]*h if r[1].z>0 else r[0]-r[1]*h, r[1] if r[1].z>0 else -r[1]))(bv.ray_cast(Z(x,y,2),Z(0,0,-1))[:2]); 
    def drauf(name,art,mat,gr,x,y,h,dreh,kipp=(0,0),fase=.004): p,n=auf_(x,y,h); q=n.to_track_quat('Z','Y').to_matrix()@Matrix.Rotation(math.radians(dreh),3,'Z')@Matrix.Rotation(math.radians(kipp[0]),3,'X')@Matrix.Rotation(math.radians(kipp[1]),3,'Y'); return koerperform(name,art,mat,gr,p,q,fase),p,q
    ab=stand(); g_,p,q=drauf('Roehre','wuerfel',pla,(.30,.24,.20),.045,.10,.085,194,(12,-8),.018); 
    def hohl(b):
        weg=[f for f in b.faces if f.normal.y<-.95]; bmesh.ops.delete(b,geom=weg,context='FACES_ONLY')
    bearb(g_,hohl); mod(g_,'SOLIDIFY',thickness=.009); rauh(g_,.006,.05); koerperform('Kolben','kugel',K.glas('Schirm','#141c1c',.12),(.25,.06,.155),p+q@Z(0,-.095,0),q,seg=28); koerperform('Riss','kugel',gu,(.09,.05,.07),p+q@Z(.05,-.108,-.02),q,seg=7)
    for i in range(4): koerperform('Schlitz','wuerfel',gu,(.18,.006,.006),p+q@Z(0,.03+.022*i,.101),q)
    t_,p,q=drauf('Tasten','wuerfel',pla,(.30,.115,.018),-.17,-.07,.014,-32,(4,-6),.004)
    for i in range(12):
        for j in range(4):
            if rng.random()<.74: koerperform('Taste','wuerfel',pla if (i+j)%5 else ru,(.018,.018,.011),p+q@Z(-.13+.0235*i,-.036+.0235*j,.013),q@Matrix.Rotation(rng.normal(0,.10),3,'Z'),.002)
    for x,y,h,w,a,b_ in((.22,-.10,.012,30,.15,.11),(-.05,-.20,.010,-8,.17,.09),(-.24,.13,.016,62,.17,.12),(.27,.14,.02,-40,.13,.10)):
        _,p,q=drauf('Platine','wuerfel',pl,(a,b_,.004),x,y,h,w,(rng.uniform(-9,9),rng.uniform(-9,9)),.0005)
        for k in range(9): koerperform('Chip','wuerfel',gu,(rng.uniform(.012,.032),rng.uniform(.010,.026),.007),p+q@Z(rng.uniform(-.4,.4)*a,rng.uniform(-.4,.4)*b_,.005),q,.0008)
        for k in range(4): koerperform('Elko','zyl',kab if k%2 else me,(.011,.011,.020),p+q@Z(rng.uniform(-.4,.4)*a,rng.uniform(-.4,.4)*b_,.011),q,.001,12)
    _,p,q=drauf('Akku','wuerfel',ru,(.13,.08,.075),-.20,.06,.045,18,(0,-10),.006); koerperform('Lampe','kugel',K.licht('Amber','#ff9a2e',5),(.012,.012,.012),p+q@Z(.045,-.041,.02),q,seg=10); pk=p
    _,p,q=drauf('Tuer','wuerfel',ru,(.26,.20,.008),-.10,.19,.020,24,(-14,8),.002)
    for k in range(4): koerperform('Niet','kugel',me,(.012,.012,.008),p+q@Z((.11 if k%2 else -.11),(.08 if k>1 else -.08),.006),q,seg=8)
    _,p,q=drauf('Fon','wuerfel',gu,(.075,.145,.010),.02,-.13,.018,38,(8,-10),.006); koerperform('FonS','wuerfel',K.glas('Fg','#0e1514',.15),(.066,.120,.002),p+q@Z(0,0,.006),q,.0005)
    _,p,q=drauf('Luefter','wuerfel',gu,(.105,.105,.028),.25,.03,.030,15,(10,20),.004); koerperform('Rad','zyl',me,(.088,.088,.020),p+q@Z(0,0,.006),q,.001,30); koerperform('Nabe','zyl',gu,(.034,.034,.026),p+q@Z(0,0,.006),q,.002,16)
    for k in range(7): koerperform('Fluegel','wuerfel',gu,(.012,.034,.003),p+q@Matrix.Rotation(k*.897,3,'Z')@Z(0,.028,.016),q@Matrix.Rotation(k*.897,3,'Z')@Matrix.Rotation(.5,3,'Y'),.0004)
    _,p,q=drauf('Dose','zyl',ru,(.062,.062,.10),-.29,-.04,.030,70,(84,0),.003); _,p,q=drauf('Dose','zyl',me,(.055,.055,.09),.16,.24,.030,-20,(80,20),.003)
    flick=[auf_(x,y,.012)[0] for x,y in((-.31,.02),(-.20,-.02),(-.22,.20))]
    _,p,q=drauf('Schild','wuerfel',altblech('Weiss','#b3ad98',.25),(.235,.052,.003),.12,-.225,.018,6,(38,0),.001); text('B  ZS 048',.040,p+q@Z(0,0,.0022),q,gu)
    for a,b_,c in((Z(-.33,-.08,0),Z(-.05,.0,0),Z(.30,-.02,0)),(Z(-.30,.20,0),Z(.02,.25,0),Z(.32,.10,0)),(Z(-.10,-.27,0),Z(-.02,.02,0),Z(-.12,.30,0))):
        r=[auf_(*((a*(1-t)**2+b_*2*t*(1-t)+c*t*t).xy),.018+.05*math.sin(math.pi*t)**2)[0] for t in np.linspace(.02,.98,22)]; seil([Z(*x) for x in lauf([tuple(k) for k in r],60)],.0075,hf)
    for i in range(16):
        a=Z(rng.uniform(-.25,.25),rng.uniform(-.15,.2),0); b_=a+Z(rng.normal(0,.16),rng.normal(0,.13),0); b_.x=max(-.33,min(.33,b_.x)); b_.y=max(-.27,min(.29,b_.y)); r=[auf_(*(a.lerp(b_,t).xy),.02+.09*math.sin(math.pi*t)*rng.uniform(.6,1.2))[0] for t in np.linspace(0,1,7)]; rohr('Kabel',[Z(*x) for x in lauf([tuple(k) for k in r],24)],rng.uniform(.003,.006),(kab,kab2,ru)[i%3])
    p,_=auf_(.17,.22,.0); rohr('Antenne',[p,p+Z(.03,.05,.20),p+Z(.10,.10,.42)],.0028,me); koerperform('Kn','kugel',ru,(.014,.014,.014),p+Z(.10,.10,.42),seg=8)
    # Seepocken, Algen
    kalk=chitin('Kalk','#a49c86','#6f6753','#d8d1bb',.7,.2)
    for i in range(120):
        w=rng.uniform(0,6.28); ro=rng.uniform(.55,.93); x,y=.38*ro*math.cos(w),.325*ro*math.sin(w); h=bv.ray_cast(Z(x,y,2),Z(0,0,-1))
        if h[0]: gr=rng.uniform(.012,.030); q=h[1].to_track_quat('Z','Y').to_matrix(); koerperform('Pocke','kegel',kalk,(gr,gr,gr*.75),h[0]+h[1]*gr*.28,q,.001,9); koerperform('Loch','zyl',gu,(gr*.30,gr*.30,.002),h[0]+h[1]*gr*.60,q,0,8)
    fell(panzer,2600,.10,al,lambda c,n:c[1]>.05 and abs(c[0])>.12 and noise.noise(Vector(c)*9)>-.12,(0,.1,-1.0),.0011,.3,7,'Alge'); marke('leib',set())
    sc=bpy.context.scene; sc['hueft']={k:list(v) for k,v in hueft.items()}; sc['fuss']={k:list(v) for k,v in fuss.items()}
    ende('krabbe2',boden,(0,-.33,zm),(0,-.12,.33),3.9,(-.5,-1,.62),(Z(0,-.38,.44),(-.45,-1,.45),1.65))
def mast(name,a,b,w0,w1,mat,felder=5,r=.0075):
    """Gittermast von a nach b"""
    a,b=Vector(a),Vector(b); q=(b-a).to_track_quat('Z','Y').to_matrix(); E=[]
    for i in range(felder+1): t=i/felder; w=w0*(1-t)+w1*t; E.append([a.lerp(b,t)+q@Z(x*w/2,y*w/2,0) for x,y in((-1,-1),(1,-1),(1,1),(-1,1))])
    for k in range(4): rohr(name,[E[i][k] for i in range(felder+1)],r,mat)
    for i in range(felder+1):
        for k in range(4):
            if i in(0,felder) or (i+k)%2: rohr(name,[E[i][k],E[i][(k+1)%4]],r*.6,mat)
            if i<felder and rng.random()<.88: rohr(name,[E[i][k],E[i+1][(k+1)%4]] if (i+k)%2 else [E[i][(k+1)%4],E[i+1][k]],r*.55,mat)
def dreieck(name,p,dick,mat,klein=.94):
    m=sum(p,Vector())/3; n=(p[1]-p[0]).cross(p[2]-p[0]).normalized(); N=7; V=[];F=[];I={}
    q=[m+(x-m)*klein for x in p]
    for i in range(N+1):
        for j in range(N+1-i): u,v=i/N,j/N; x=q[0]*(1-u-v)+q[1]*u+q[2]*v; I[i,j]=len(V); V.append(x+n*(noise.noise(x*7)*.010+noise.noise(x*23)*.004))
    for i in range(N):
        for j in range(N-i):
            F.append((I[i,j],I[i+1,j],I[i,j+1])); 
            if i+j<N-1: F.append((I[i+1,j],I[i+1,j+1],I[i,j+1]))
    me=bpy.data.meshes.new(name); me.from_pydata(V,[],F); o=obj(name,me); o.data.materials.append(mat); mod(o,'SOLIDIFY',thickness=dick,offset=0); glatt(o,40); return o
def drohne():
    neu(); ru=altblech('Rost','#4a443a',.95); me=altblech('Blech','#4c5a58',.55); ge=altblech('Gelb','#a37a24',.5); st=altblech('Stahl','#5c605e',.45,.38); ka=altblech('Kast','#5a5f52',.35); gu=K.gummi('Gu','#1b1c1b',.7); kab=K.gummi('Kabel','#70401f',.7); kab2=K.gummi('Kabel2','#25292b',.6); pl=platine('Platine'); hf=K.riemen('Tau','#8a7550',.95); kb=K.klebeband(); al=K.strang('Alge','#2a3214',.8,streu=.5)
    C=Z(0,0,1.52); R=.47
    wei=K.verfall(K.textil('Haube',farbe='#a59b80',ton='#7c7159',menge=.95,rau=.7,web=260,boden=1.2),.9,[(C+Z(-.25,-.3,.3),.10),(C+Z(.3,-.1,.3),.12),(C+Z(.05,.3,.38),.12)],kante='#5e5540',schlamm=.55,boden=1.45,grau=.1)
    # Unterschale: verbeulter Rumpf aus Kesselblech
    o=koerperform('Schale','kugel',ru,(2*R*.93,2*R*.93,2*R*.86),C,seg=48)
    def halb(b): bmesh.ops.bisect_plane(b,geom=b.verts[:]+b.edges[:]+b.faces[:],plane_co=(0,0,.01),plane_no=(0,0,1),clear_outer=True)
    bearb(o,halb); rauh(o,.035,.22); rauh(o,.006,.03); mod(o,'SOLIDIFY',thickness=.010); glatt(o)
    rohr('Kranz',ring(C+Z(0,0,.005),R*.955,R*.955,Matrix.Identity(3),64),.020,me,True)
    for i in range(28): w=i*2*math.pi/28; koerperform('Bolz','zyl',st,(.022,.022,.016),C+Z(math.cos(w)*R*.955,math.sin(w)*R*.955,.028),None,.002,6)
    for z in(-.16,-.27): r_=math.sqrt(max(0,1-(z/(R*.86))**2))*R*.93; rohr('Naht',ring(C+Z(0,0,z),r_+.004,r_+.004,Matrix.Identity(3),60),.007,ru,True)
    # Innenleben, durch die geborstene Haube sichtbar
    koerperform('Deck','zyl',me,(R*1.8,R*1.8,.02),C+Z(0,0,.01),None,.002,40); koerperform('Saeule','zyl',st,(.09,.09,.30),C+Z(0,.02,.15),None,.004,20)
    for i in range(9): w=i*.698+.2; q=Matrix.Rotation(w,3,'Z'); koerperform('Kasten','wuerfel',(pl,ka,me)[i%3],(.012 if i%3==0 else .07,.13,rng.uniform(.12,.25)),C+q@Z(.24,0,.10),q,.002)
    for i in range(14): w=rng.uniform(0,6.28); a=C+Z(.30*math.cos(w),.30*math.sin(w),.03); b=C+Z(.10*math.cos(w+1.5),.10*math.sin(w+1.5),rng.uniform(.12,.30)); rohr('Innen',[Z(*x) for x in lauf([a,a.lerp(b,.5)+Z(0,0,.12),b],14)],rng.uniform(.004,.008),(kab,kab2)[i%2])
    # drehende Schuessel
    q=basis((-.35,-1,.35),(0,0,1))@Matrix.Rotation(math.pi/2,3,'X'); V=[];F=[]
    for i in range(9):
        r_=.165*i/8
        for j in range(32): w=j*math.pi/16; V.append(C+Z(0,0,.36)+q@Z(r_*math.cos(w),r_*math.sin(w),1.5*r_*r_-.04+(.02*noise.noise(Vector((w*2,r_*9,0))) if i>5 else 0)))
    for i in range(8):
        for j in range(32): F.append((i*32+j,i*32+(j+1)%32,(i+1)*32+(j+1)%32,(i+1)*32+j))
    m=bpy.data.meshes.new('Schuessel'); m.from_pydata(V,[],F); o=obj('Schuessel',m); o.data.materials.append(st); mod(o,'WELD',merge_threshold=.0004); mod(o,'SOLIDIFY',thickness=.004); glatt(o)
    f_=C+Z(0,0,.36)+q@Z(0,0,.13)
    for j in range(3): w=j*2.094; rohr('Strebe',[C+Z(0,0,.36)+q@Z(.15*math.cos(w),.15*math.sin(w),-.005),f_],.0035,ru)
    koerperform('Kopf','kugel',ge,(.045,.045,.045),f_,seg=14); koerperform('Glimm','kugel',K.licht('Amber','#ff9a2e',6),(.018,.018,.018),f_+q@Z(0,0,.024),seg=10)
    # geodaetische Haube: Gestaenge und Rest der Bespannung
    b=bmesh.new(); bmesh.ops.create_icosphere(b,subdivisions=2,radius=R); bmesh.ops.rotate(b,verts=b.verts,matrix=Matrix.Rotation(.3,3,'Z')); bmesh.ops.delete(b,geom=[v for v in b.verts if v.co.z<-.02],context='VERTS'); bmesh.ops.scale(b,verts=b.verts,vec=(1,1,1.12)); E=[(e_.verts[0].co.copy(),e_.verts[1].co.copy()) for e_ in b.edges]; T=[[v.co.copy() for v in f.verts] for f in b.faces]; KN_=[v.co.copy() for v in b.verts]; b.free()
    for a,c in E:
        m_=(a+c)/2
        if m_.z>.33 and m_.y<.05 and rng.random()<.45: d=(c-a); rohr('Stab',[C+a,C+a+d*.35+Z(0,0,.03),C+a+d*.5+Z(rng.normal(0,.05),-.02,.02)],.008,ru); continue
        rohr('Stab',[C+a,C+c],.0085,ru if rng.random()<.7 else st)
    for k in KN_: koerperform('Knoten','kugel',st,(.030,.030,.030),C+k,seg=10)
    for t in T:
        m_=sum(t,Vector())/3; offen=m_.normalized().dot(Vector((-.45,-.62,.62)).normalized())
        if offen<.86 and rng.random()<.90: dreieck('Feld',[C+x*1.012 for x in t],.004,wei)
        elif rng.random()<.5: a=C+t[0]; p_=[a,C+t[1].lerp(t[0],.4),C+t[2].lerp(t[0],.5)+Z(0,-.02,-.09)]; dreieck('Fetzen',p_,.003,wei,1)
    # Augen: drei Objektive in einem Kasten
    A_=C+Z(0,-R*.90,-.12); koerperform('Augkasten','wuerfel',me,(.30,.16,.17),A_,None,.010); koerperform('Blende','wuerfel',ru,(.33,.10,.012),A_+Z(0,-.07,.092),(.18,0,0),.003)
    for x,z,r_ in((-.065,-.005,.060),(.070,.030,.036),(.075,-.045,.028)):
        q=Matrix.Rotation(math.pi/2,3,'X'); koerperform('Tub','zyl',st,(2*r_,2*r_,.09),A_+Z(x,-.09,z),q,.004,28); koerperform('Glas','kugel',K.glas('Gl','#070a0b',.05),(1.7*r_,1.7*r_,.03),A_+Z(x,-.130,z),q,seg=24)
    koerperform('Pup','kugel',K.licht('Rot','#ff2a18',7),(.040,.040,.012),A_+Z(-.065,-.146,-.005),Matrix.Rotation(math.pi/2,3,'X'),seg=16)
    # Nadelgeschuetze mit Druckflaschen
    for s in(-1,1):
        G_=C+Z(s*.27,-.30,-.30); rohr('Halter',[C+Z(s*.25,-.18,-.24),G_],.018,st); koerperform('Gelenk','kugel',me,(.07,.07,.07),G_,seg=16); koerperform('Kammer','wuerfel',me,(.075,.24,.085),G_+Z(0,-.09,-.03),None,.008); rohr('Lauf',[G_+Z(0,-.20,-.025),G_+Z(0,-.52,-.045)],.014,st); koerperform('Mund','zyl',ru,(.045,.045,.06),G_+Z(0,-.50,-.044),(math.pi/2,0,0),.003,18); koerperform('Flasche','zyl',ge,(.07,.07,.22),G_+Z(s*.075,-.05,-.03),(math.pi/2,0,0),.02,22); rohr('Schl',[Z(*x) for x in lauf([G_+Z(s*.075,.07,-.03),G_+Z(s*.10,.14,.04),C+Z(s*.30,-.05,-.12)],14)],.007,gu)
        rohr('Gurtband',[Z(*x) for x in lauf([G_+Z(-s*.04,-.08,-.05),G_+Z(-s*.10,-.07,-.17),C+Z(s*.06,-.18,-.42)],20)],.007,gu)
        for i in range(19): t=i/18; p_=Z(*lauf([G_+Z(-s*.04,-.08,-.05),G_+Z(-s*.10,-.07,-.17),C+Z(s*.06,-.18,-.42)],20)[int(t*20)]); koerperform('Nadel','zyl',st,(.009,.009,.075),p_,(math.pi/2,0,0),.001,8)
    # Neun, aufgeschweisst
    q=basis((-.10,-1,.10),(.06,0,1))@Matrix.Rotation(math.pi/2,3,'X'); wm=altblech('Weiss','#b3ad98',.25); koerperform('Schild9','wuerfel',wm,(.17,.21,.006),C+Z(-.10,-.49,.125),q,.002); text('9',.20,C+Z(-.10,-.49,.125)+q@Z(.0,.0,.0045),q,gu)
    # Bauch: Kabelbuendel, Netz, Algen
    for i in range(22): w=rng.uniform(0,6.28); r_=rng.uniform(.05,.28); a=C+Z(r_*math.cos(w),r_*math.sin(w),-.34); l=rng.uniform(.15,.62); rohr('Haengt',[Z(*x) for x in lauf([a,a+Z(rng.normal(0,.05),rng.normal(0,.05),-l*.5),a+Z(rng.normal(0,.09),rng.normal(0,.09),-l)],14)],rng.uniform(.004,.011),(kab,kab2,gu)[i%3])
    marke('leib',set()); hueft={};fuss={}
    # drei Beine: Gittermast, Hydraulik, Rohr, Reifenfuss
    for i,w in enumerate((-38,-142,90)):
        a=math.radians(w); d=Z(math.cos(a),math.sin(a),0); s_=Z(-d.y,d.x,0); H=C+d*.42+Z(0,0,-.10); Kn=C+d*.86+Z(0,0,.13); Fu=d*1.02+Z(0,0,.0); g='L%d'%i; hueft[g]=H; fuss[g]=Fu; ab=stand(); Q=basis(-s_,(0,0,1))
        koerperform('Huefte','zyl',me,(.15,.15,.17),H,s_.to_track_quat('Z','Y').to_matrix(),.006,24); mast('Mast',H+d*.05,Kn-d*.03,.13,.10,ru if i!=1 else ge,4,.010); koerperform('Knie','zyl',st,(.14,.14,.16),Kn,s_.to_track_quat('Z','Y').to_matrix(),.006,24); koerperform('Kbolz','zyl',ru,(.05,.05,.20),Kn,s_.to_track_quat('Z','Y').to_matrix(),.003,6)
        rohr('Hyd',[H+Z(0,0,-.09)+d*.04,H.lerp(Kn,.55)+Z(0,0,-.10)],.024,ge); rohr('Kolben',[H.lerp(Kn,.5)+Z(0,0,-.10),Kn+Z(0,0,-.07)],.012,st)
        rohr('Leit',[Z(*x) for x in lauf([H+s_*.09,H.lerp(Kn,.5)+s_*.10+Z(0,0,-.06),Kn+s_*.10],16)],.008,gu); marke(g+'m',ab); ab=stand()
        v=(Fu-Kn).normalized(); mi=Kn.lerp(Fu,.52); rohr('Rohr',[Kn,mi],.042,ru); koerperform('Muffe','zyl',me,(.115,.115,.07),mi,v.to_track_quat('Z','Y').to_matrix(),.005,24); rohr('Rohr2',[mi,Fu+Z(0,0,.07)],.028,st); bz_=baum([x for x in bpy.data.objects if x.name.startswith('Rohr') and x.name not in ab]); achse(bz_,Kn.lerp(Fu,.22),Kn.lerp(Fu,.30),4,.045,kb,weit=.09,ab=.001)
        koerperform('Fuss','kugel',me,(.12,.12,.09),Fu+Z(0,0,.075),seg=20)
        for k in range(3): w2=a+k*2.094; e_=Z(math.cos(w2),math.sin(w2),0); wurst('Klaue',[Fu+Z(0,0,.08),Fu+e_*.11+Z(0,0,.075),Fu+e_*.19+Z(0,0,.0)],[(.030,.026),(.028,.022),(.012,.006)],ru,(0,0,1),10,12)
        rohr('Reifen',ring(Fu+Z(0,0,.032),.125,.125,Matrix.Identity(3),40),.030,gu,True); seil(ring(Fu+Z(0,0,.36+.05*i),.036,.036,Matrix.Identity(3),20),.008,hf,True); marke(g+'p',ab)
    o=bpy.data.objects['Schale']; fell(o,700,.16,al,lambda c,n:c[2]<-.22 and noise.noise(Vector(c)*6)>.0,(0,0,-1),.0012,.25,7,'Alge')
    marke('leib',set()); sc=bpy.context.scene; sc['hueft']={k:list(v) for k,v in hueft.items()}; sc['fuss']={k:list(v) for k,v in fuss.items()}
    ende('drohne2',0.,(0,-.4,1.5),(0,-.05,.98),6.2,(-.5,-1,.30),(C+Z(0,-.15,.02),(-.45,-1,.28),3.0),900,1000)
if __name__=='__main__':
    for n in sys.argv[1:]: t=time.time(); globals()[n](); print(n,time.time()-t,flush=True)
