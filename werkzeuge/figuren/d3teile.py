"""Schritt 2: Auswahl fuer den Figuren-Builder an die Grundfigur bauen. python3 d3teile.py m|w -> d3/<g>2.blend
Jedes Objekt bekommt o['teil']; Teile mit gleichem Namen werden zusammen ein- und ausgeblendet."""
import sys,pickle; from bewegung import *; from verfall import *; from monster import altblech; import strippe2
Z=lambda *a:Vector(a)
def laden(g,datei=None):
    bpy.ops.wm.open_mainfile(filepath=datei or f'/home/claude/figur/d3/{g}.blend'); d=pickle.load(open(f'/home/claude/figur/d3/{g}.pkl','rb'))
    L=Leib(d['P'],{k:(np.array(v) if isinstance(v,list) and len(v)==3 and isinstance(v[0],list) else v) for k,v in d['pose'].items()}); assert np.allclose(L.M,d['M'],atol=1e-6); L.weg=set(d['weg']); return L
GRUND={'male_worksuit01':'hose','Mantel':'mantel','Fransen':'mantel','shoes03':'schuhe','Schaft':'schuhe','Handschuh':'handschuh','Koerper':'haut','Auge':'auge','Braue':'braue','Flicken':'flicken','Stich':'flicken','Schal':'schal','Brille':'brille','Glas':'brille','Steg':'brille','Haken':'haken','HakenS':'haken','HakenE':'haken','Kurz':'kurz','Oben':'frisur2','Nacken':'frisur2','Bart':'weg','Narbe':'weg'}
def einteilen(L):
    er,wr=L.gel('lowerarm01.R'),L.gel('wrist.R')
    for o in bpy.context.scene.objects:
        if o.type not in('MESH','CURVE','CURVES'): continue
        n=o.name.split('.')[0]; t=GRUND.get(n)
        if n=='Wickel':
            if o.get('k')=='wrist.R': t='haken'
            elif o.type=='CURVE': t='zeug'
            else:
                c=sum((o.matrix_world@Vector(b) for b in o.bound_box),Vector())/8; t='verbandarm' if min((c-er.lerp(wr,x)).length for x in(.6,.8,1,1.2,1.35))<.10 else 'schuhe' if c.z<-.45 else 'zeug'
        o['teil']=t or 'zeug'
def neu_als(teil,vor):
    for o in bpy.context.scene.objects:
        if o.name not in vor and 'teil' not in o: o['teil']=teil
class teil:
    def __init__(s,n): s.n=n
    def __enter__(s): s.vor={o.name for o in bpy.context.scene.objects}
    def __exit__(s,*a): neu_als(s.n,s.vor)
def auswahl(L,frau):
    sc=bpy.context.scene; g=L.gel; kj=L.J['head____head']; R=L.dreh('head'); k=g('head'); h=lambda x,y,z:k+R@Z(x,y,z); rd=lambda x,y,z:(R@Z(x,y,z)).normalized()
    ob=lambda n:[o for o in sc.objects if o.name.startswith(n)]; bk=baum(ob('Koerper')); ru=altblech('RostT','#4a443a',.95); me=altblech('BlechT','#4c5a58',.5); st=altblech('StahlT','#7a7f7c',.45,.35); ms=altblech('MessingT','#8a6a2c',.35,.35); gs=K.gummi('GsT','#1b1c1b',.7); kab=K.gummi('KabelT','#70401f',.7); rm=K.riemen('RiemenT','#2b2018'); li=K.licht('LichtT','#37d6cf',1.6); lr=K.licht('LichtR','#ff5a3c',2.2); vb=K.verband('VerbandT')
    ew=[R.transposed()@(g(f'eye.{q}')-k) for q in'LR']; ex,ez=(ew[0].x-ew[1].x)/2,(ew[0].z+ew[1].z)/2; print('Auge',ex,ez,ew)
    auf=lambda x,z,von=-1:bk.ray_cast(h(x,.3*von,z),rd(0,-von,0))
    seit=lambda s,y,z:bk.ray_cast(h(.3*s,y,z),rd(-s,0,0))
    def kappe(p,t=.10,f=.45,u=-.03): return p[2]>kj[2]+t+.012*noise.noise(Vector(p)*45)-f*max(0,p[1]-kj[1]+.03) and p[2]>kj[2]+u and not (abs(p[0])>.062 and p[1]<kj[1]+.028 and p[2]<kj[2]+.085)
    hm=lambda n,gr=.08,streu=.42:K.strang(n,'#6a6a6a',.85,grau=gr,streu=streu)   # neutral, Farbe kommt im Spiel
    # --- Frisuren
    with teil('frisur3'): filz(haare(L,'Strubbel',lambda p:kappe(p,.098),6500,lambda p:.055+.045*noise.noise(Vector(p)*38),hm('H3'),lambda p,n:Z(p.x*5+.25,.35,-.2)+n*.55,.00025,.22,.75,.9),150,.6)
    with teil('frisur4'): filz(haare(L,'Zottel',lambda p:kappe(p,.084),6500,lambda p:.155+.06*noise.noise(Vector(p)*30),hm('H4'),lambda p,n:Z(p.x*8,.45,-.35)+n*.25,.00025,.20,.5,1.7,norm=.4),70,.85)
    with teil('frisur5'):
        haare(L,'Glatt',lambda p:kappe(p,.098),7000,lambda p:.085,hm('H5'),lambda p,n:Z(-p.x*1.2,1.1,.12)+n*.05,.00026,.05,.35,.25,norm=.05)
        kn=h(0,.103,.095); q=K.strang('H5b','#6a6a6a',.85,grau=.08,streu=.42); n=1500; P=np.zeros((n,7,3)); 
        for i in range(n):
            w=rng.random()*6.28; r_=.012*math.sqrt(rng.random()); p=kn+R@Z(r_*math.cos(w),0,r_*math.sin(w)); d=R@Z(.25*math.cos(w),.9,.25*math.sin(w)-.1); l=.15*(1+rng.normal(0,.15))
            for j in range(7): P[i,j]=p; d=(d+Z(rng.normal(0,.1),rng.normal(0,.05)-.05,-.42)).normalized(); p=p+d*l/6
        hc=bpy.data.hair_curves.new('Schwanz'); hc.add_curves([7]*n); hc.attributes['position'].data.foreach_set('vector',P.astype(np.float32).ravel()); ra=hc.attributes.get('radius') or hc.attributes.new('radius','FLOAT','POINT'); ra.data.foreach_set('value',np.full(n*7,.00026,np.float32)); o=obj('Schwanz',hc); hc.materials.append(q); filz(o,26,.6)
        o=koerperform('Band','zyl',rm,(.030,.030,.022),kn+rd(0,1,0)*.006,rd(0,1,0).to_track_quat('Z','Y').to_matrix(),.004,14); o['k']='head'
    with teil('frisur6'): haare(L,'Krause',lambda p:kappe(p,.070,.45,-.02),9000,lambda p:.050+.018*noise.noise(Vector(p)*24),hm('H6',.05,.3),lambda p,n:n+Z(0,.1,0),.00030,.95,.8,.12)
    with teil('frisur7'):
        o=haare(L,'Dreads',lambda p:kappe(p,.098),7000,lambda p:.17+.05*noise.noise(Vector(p)*20),hm('H7',.05,.35),lambda p,n:Z(p.x*7,.5,-.2)+n*.5,.00032,.10,.35,1.6,norm=.55); filz(o,58,.93)
        for i in range(9): # Metallringe und Kabelreste in den Straehnen
            p=o.data.attributes['position'].data; ns=len(p)//7; j=int(rng.integers(ns)); a=Vector(p[j*7+3].vector); b=Vector(p[j*7+4].vector); d=(b-a).normalized(); x=koerperform('Hring','zyl',(ms,st,ru)[i%3],(.013,.013,.012),a.lerp(b,.5),d.to_track_quat('Z','Y').to_matrix(),.002,12); x['k']='head'
    # --- Baerte
    if not frau:
        bz=lambda p:p[1]<kj[1] and p[2]<kj[2]-.004+.55*max(0,p[1]-kj[1]+.055) and p[2]>kj[2]-.085 and not(abs(p[0])<.027 and kj[2]-.049<p[2]<kj[2]-.027) and not(abs(p[0])<.024 and p[2]>kj[2]-.020); schn=lambda p:p[1]<kj[1]-.05 and abs(p[0])<.036 and (kj[2]-.029 if abs(p[0])<.024 else kj[2]-.042)<p[2]<(kj[2]-.019 if abs(p[0])<.020 else kj[2]-.017)
        with teil('bart1'): haare(L,'Stoppel',lambda p:(bz(p) or schn(p)) and noise.noise(Vector(p)*30)>-.35,7000,.0045,hm('B1',.2),lambda p,n:n*.8+Z(0,-.1,-.5),.00016,.05,.8)
        with teil('bart2'): haare(L,'Bart',lambda p:bz(p) or schn(p),9500,lambda p:.013+.012*noise.noise(Vector(p)*40),hm('B2',.18),lambda p,n:n*.7+Z(0,-.1,-.8),.00016,.15,.8)
        with teil('bart3'): haare(L,'Schnauzer',schn,2600,lambda p:.016+.006*noise.noise(Vector(p)*40),hm('B3',.15),lambda p,n:Z(p.x*22,-.25,-.75)+n*.35,.00020,.12,.6)
        with teil('bart4'): filz(haare(L,'Kinnbart',lambda p:p[1]<kj[1]-.05 and abs(p[0])<.030 and kj[2]-.092<p[2]<kj[2]-.054,2800,lambda p:.045+.02*noise.noise(Vector(p)*40),hm('B4',.15),lambda p,n:n*.4+Z(-p.x*5,-.25,-.9),.00022,.12,.6,1.0),22,.75); haare(L,'Schnauzer4',schn,1800,.010,hm('B4b',.15),lambda p,n:Z(p.x*18,-.25,-.75)+n*.35,.00018,.1,.6)
        with teil('bart5'): filz(haare(L,'Rauschebart',lambda p:bz(p),7500,lambda p:.095+.05*noise.noise(Vector(p)*30)-.35*abs(p[0]),hm('B5',.2),lambda p,n:n*.45+Z(-p.x*2.5,-.30,-.8),.00024,.18,.6,1.2),70,.7); haare(L,'Schnauzer5',schn,2600,.022,hm('B5b',.2),lambda p,n:Z(p.x*20,-.3,-.7)+n*.35,.00020,.12,.6)
    # --- Kopfbedeckung
    def drauf(o,ab=.005):   # nirgends schaut der Schaedel durch den Stoff
        bpy.context.view_layer.update(); m=o.matrix_world.copy(); mi=m.inverted(); c=h(0,.012,.055); nn=0
        for v in o.data.vertices:
            p=m@v.co; d=p-c; l=d.length; d=d/l; t=bk.ray_cast(c+d*.3,-d)[0]
            if t is not None and (t-c).length+ab>l and (t-c).length<l+.045: v.co=mi@(c+d*((t-c).length+ab)); nn+=1
        print('Drauf',o.name,nn)
    with teil('muetze'): # Wollmuetze, verfilzt, umgeschlagen
        wo=K.verfall(K.textil('Wolle',farbe='#7a7a78',ton='#4a4a48',menge=.8,rau=.98,web=170),.25,grau=0)
        o=koerperform('Muetze','kugel',wo,(.178,.218,.19),h(0,.004,.078),R@Matrix.Rotation(math.radians(-14),3,'X'),seg=40)
        def unten(b): bmesh.ops.delete(b,geom=[v for v in b.verts if v.co.z<.000],context='VERTS')
        bearb(o,unten)
        for v in o.data.vertices: q=v.co.z/.095; v.co.y+=.030*max(0,q-.4); v.co+=v.normal*(noise.noise(v.co*26)*.007+.0016*math.sin(math.atan2(v.co.y,v.co.x)*46))
        drauf(o)
        o2=[]
        for i in range(3): p=ring(h(0,.004,.078)+R@Matrix.Rotation(math.radians(-14),3,'X')@Z(0,0,.002+.012*i),.0900,.1100,R@Matrix.Rotation(math.radians(-14),3,'X'),60,.002,i); x=rohr('Muetzrand',p,.0075,wo,True); o2.append(x)
    with teil('kapitaen'):
        ab_=monster.stand() if 'monster' in globals() else None; muetze(L,K.verfall(K.textil('Tuch',farbe='#5c5e5e',ton='#3a3c3c',menge=.9),.1,grau=0),K.oelzeug('Bd','#2a2420','#15110e'),K.oelzeug('Sch','#1c1a18','#0d0c0b'),abz=ms,ab=-.014)
    with teil('kopftuch'): # Tuch, hinten geknotet
        tu=K.verfall(K.textil('Tuch2',farbe='#8a8478',ton='#5a564e',menge=.8,web=300),.3,grau=0); o=koerperform('Kopftuch','kugel',tu,(.172,.214,.185),h(0,.004,.076),R@Matrix.Rotation(math.radians(-5),3,'X'),seg=40); bearb(o,lambda b:bmesh.ops.delete(b,geom=[v for v in b.verts if v.co.z<-.006],context='VERTS'))
        for v in o.data.vertices: v.co+=v.normal*((noise.noise(Vector((v.co.x*14,v.co.y*34,v.co.z*46)))*.010+noise.noise(Vector((v.co.x*30,v.co.y*90,v.co.z*110)))*.005))
        drauf(o); kk=h(0,.118,.050); x=koerperform('TKnoten','kugel',tu,(.034,.028,.028),kk,seg=12)
        for s in(-1,1):
            b=bmesh.new(); vs=[]
            for i in range(9): t=i/8; m=kk+R@Z(s*(.006+.028*t),.012+.018*math.sin(t*3),-.10*t); w=.010+.014*t; vs.append((b.verts.new(m-R@Z(w*.8,.3*w,0)),b.verts.new(m+R@Z(w*.8,.3*w,0))))
            for a,c in zip(vs,vs[1:]): b.faces.new((a[0],a[1],c[1],c[0]))
            me_=bpy.data.meshes.new('Zipfel'); b.to_mesh(me_); b.free(); x=obj('Zipfel',me_); me_.materials.append(tu); glatt(x)
    # --- Verbaende
    with teil('verbandkopf'): # schraeg um die Stirn
        for i in range(6): gurt('Kverband',bk,h(0,.0,.098+.007*(i%3)),(R@Z(.10*(i-2.5)*.6,-.16+.05*(i%2),1)).normalized(),.026,vb,.0026+.0011*(i%3),.0022,3,56,.16)
    ko=np.isin(REG,[0]); 
    with teil('augenklappe'):
        pl=K.gummi('Klappe','#32261c',.62); b=bmesh.new(); vorn=min(ew[0].y,ew[1].y)-.0225; mv=b.verts.new(h(ex,vorn-.003,ez)); rv=[]
        for ri_ in(.5,.8,1.08):   # gewoelbt ueber dem Augapfel, der Rand liegt auf der Haut
            z_=[]
            for i in range(24):
                w=i/24*6.283; x_=ex+.025*ri_*math.cos(w); zz=ez+.022*ri_*math.sin(w)*(1.15 if math.sin(w)<0 else .95); p=auf(x_,zz)[0]; q=h(x_,vorn-.002+.0045*ri_**2+.004*max(0,math.cos(w))*ri_,zz)
                if p is not None: t_=(p-q).dot(rd(0,1,0)); q=q+rd(0,1,0)*(t_-.0028 if ri_>1 else min(0,t_-.0035))
                z_.append(b.verts.new(q))
            rv.append(z_)
        for i in range(24):
            j=(i+1)%24; b.faces.new((mv,rv[0][i],rv[0][j]))
            for A_,B_ in zip(rv,rv[1:]): b.faces.new((A_[i],B_[i],B_[j],A_[j]))
        me_=bpy.data.meshes.new('Klappe'); b.to_mesh(me_); b.free(); x=obj('Klappe',me_); me_.materials.append(pl); glatt(x); mod(x,'SOLIDIFY',thickness=.002,offset=0); gurt('Klappband',bk,h(0,0,ez+.0042),(R@Z(.62,.18,1)).normalized(),.007,pl,.0022,.0016,6,60,.16)
    er,wr=g('lowerarm01.R'),g('wrist.R')
    # --- Implantate
    with teil('impl_windleser'):
        a=auf(-ex,ez)[0]+rd(0,-1,0)*.006; q=rd(0,-1,0).to_track_quat('Z','Y').to_matrix(); koerperform('IRing','zyl',ms,(.040,.040,.016),a,q,.003,28); koerperform('IRohr','zyl',ru,(.030,.030,.028),a+rd(0,-1,0)*.012,q,.002,24); koerperform('ILinse','kugel',li,(.022,.022,.008),a+rd(0,-1,0)*.027,q,seg=18)
        s1=seit(-1,-.045,.070)[0]; koerperform('IBlech','wuerfel',me,(.012,.040,.022),(s1 or h(-.07,-.045,.07))+rd(-1,0,0)*.003,R,.003); rohr('IArm',[a+rd(-.8,0,.3)*.018,a+rd(-1,.1,.25)*.030,(s1 or h(-.07,-.045,.07))+rd(-1,0,0)*.008],.0035,st)
        for i in range(3): rohr('IKabel',[(s1 or h(-.07,-.045,.07))+rd(-1,.6,.1*i)*.012,h(-.088,-.005,.085-.012*i),h(-.082,.035,.05-.01*i),h(-.05,.060,-.02)],.0022,(kab,gs,kab)[i])
        for i in range(3): w=i*2.1+.5; koerperform('ISchr','kugel',st,(.005,.005,.004),a+R@Z(.0185*math.cos(w),-.008,.0185*math.sin(w)),q,seg=8)
    with teil('impl_salzhaut'): # Panzerplatten unter der Haut: Wange, Stirn, Hals, Handruecken
        def schuppe(p,n,gr,w=0):
            q=Vector(n).to_track_quat('Z','Y').to_matrix()@Matrix.Rotation(w,3,'Z'); x=koerperform('Platte','zyl',me,(gr,gr*.8,.0050),Vector(p)+Vector(n)*.0004,q,.0018,6); return x
        for x_,z_,gr in((.052,.028,.024),(.060,.010,.022),(.046,.006,.020),(.053,-.012,.021),(.036,-.012,.018),(.064,.044,.018),(-.040,.108,.022),(-.020,.114,.022),(-.030,.128,.018)):
            t=auf(x_,z_)
            if t[0]: schuppe(t[0],t[1],gr,x_*30)
        for y,z,gr in((-.02,-.045,.024),(.0,-.052,.024),(-.035,-.055,.020)):
            t=seit(1,y,z)
            if t[0]: schuppe(t[0],t[1],gr,y*30)
        for i,(a_,b_) in enumerate(((.35,.0),(.55,.012),(.62,-.012))):
            c=er.lerp(wr,a_); d=(wr-er).normalized(); o_=(Z(-1,.2,.5)-d*Z(-1,.2,.5).dot(d)).normalized(); t=bk.ray_cast(c+o_*.2+Z(0,0,b_),-o_)
            if t[0]: schuppe(t[0],t[1],.030,i)
    with teil('impl_seebeine'):
        bo=float(L.B[:13380,2].min())
        for s_ in'LR':
            f=L.B[:13380][np.isin(REG[:13380],[8])&((L.A[:13380,0]>0)==(s_=='L'))] if (REG==8).any() else L.B[:13380][(L.B[:13380,2]<bo+.05)&((L.A[:13380,0]>0)==(s_=='L'))]
            f=f[f[:,2]<f[:,2].min()+.06]; c=Vector(((f[:,0].min()+f[:,0].max())/2,(f[:,1].min()+f[:,1].max())/2,f[:,2].min())); lx,ly=np.ptp(f[:,0]),np.ptp(f[:,1])
            for y0,ly_ in((-.24,.50),(.33,.28)): x=koerperform('Sohle','wuerfel',ru,(lx*1.22,ly*ly_,.040),c+Z(0,y0*ly,.010),(0,0,0),.006); x['k']=f'foot.{s_}'
            for i in range(3): x=koerperform('Spule','zyl',ms,(.022,.022,lx*1.2),c+Z(0,(-.40+.20*i)*ly,.016),(0,math.pi/2,0),.002,14); x['k']=f'foot.{s_}'
            x=koerperform('SLicht','wuerfel',li,(.006,.05,.010),c+Z((1 if s_=='L' else -1)*lx*.62,.33*ly,.020),(0,0,0),.001); x['k']=f'foot.{s_}'
    with teil('impl_taktgefuehl'): # Sprechgitter am Kehlkopf
        t=bk.ray_cast(h(0,-.3,-.072),rd(0,1,0)); p=t[0] or h(0,-.06,-.072); q=(rd(0,-1,-.1)).to_track_quat('Z','Y').to_matrix(); koerperform('Takt','zyl',me,(.044,.038,.014),p+rd(0,-1,0)*.004,q,.004,8); koerperform('TaktG','zyl',gs,(.028,.024,.004),p+rd(0,-1,0)*.0115,q,.001,20)
        for i in range(4): koerperform('TaktS','wuerfel',ms,(.026,.0025,.004),p+rd(0,-1,0)*.0125+rd(0,0,1)*(-.0085+.0057*i),q,.0004)
        koerperform('TaktL','kugel',lr,(.005,.005,.005),p+R@Z(.017,-.012,.010),seg=8)
        for s in(-1,1): rohr('TaktK',[p+R@Z(s*.020,-.004,0),p+R@Z(s*.042,.012,.008),h(s*.062,.0,-.030),h(s*.070,.018,.005)],.0024,kab if s>0 else gs)
    with teil('impl_zaeh'): # Zweitherz: Pumpe vor der Brust
        br=g('spine02'); alle=baum([o for o in sc.objects if o.type=='MESH' and o.get('teil') in('mantel','hose','haut','schal')]); t=alle.ray_cast(br+Z(.075,-.6,.03),Z(0,1,0)); p=(t[0] or br+Z(.075,-.17,.03))+Z(0,-.012,0); q=Z(0,-1,.12).normalized().to_track_quat('Z','Y').to_matrix(); koerperform('HKorb','zyl',ru,(.088,.088,.026),p,q,.005,20); koerperform('HGlas','kugel',K.licht('LichtH','#ff4a2a',1.3),(.052,.052,.022),p+Z(0,-.014,.002),q,seg=20)
        for i in range(6): w=i*math.pi/3; koerperform('HSteg','wuerfel',ms,(.006,.046,.006),p+Z(.021*math.cos(w),-.021,.021*math.sin(w)+.002),(0,-w+math.pi/2,0) if False else (0,-w,0),.001); koerperform('HSchr','kugel',st,(.009,.009,.007),p+Z(.037*math.cos(w+.5),-.013,.037*math.sin(w+.5)),seg=8)
        for i,(a_,b_) in enumerate((((.05,.02,.04),(.02,.0,.12)),((-.05,.01,.02),(-.13,.02,.07)),((.02,.02,-.06),(.06,.03,-.13)),((-.03,.01,-.05),(-.08,.02,-.12)))): rohr('HSchlauch',[p+Z(a_[0]*.7,0,a_[2]*.7),p+Z(a_[0],-.022,a_[2]),p+Z(b_[0],b_[1]*.3,b_[2]*.75),p+Z(b_[0],b_[1]+.03,b_[2])],.0055,(gs,kab)[i%2])
        for o in sc.objects:
            if o.name.startswith(('HKorb','HGlas','HSteg','HSchr','HSchlauch')): o['k']='spine02'
    with teil('impl_wache'): # Reflexbooster: Rueckgrat bis in den Nacken
        bh=baum(ob('Koerper')); 
        for i in range(5):
            z_=-.115+.030*i; t=bh.ray_cast(h(0,.3,z_),rd(0,-1,0)); p=(t[0] or h(0,.07,z_))+rd(0,1,0)*.006; koerperform('Wirbel','wuerfel',(ru,me)[i%2],(.036-.003*abs(i-2),.020,.020),p,R,.005); koerperform('WNiet','zyl',ms,(.010,.010,.050),p+rd(0,1,0)*.004,R@Matrix.Rotation(math.pi/2,3,'Y'),.001,10)
            koerperform('WLicht','kugel',li,(.007,.005,.007),p+rd(0,1,0)*.0115,seg=8)
        for s in(-1,1): rohr('WKabel',[h(s*.014,.085,-.10),h(s*.026,.092,-.05),h(s*.022,.094,.0),h(s*.034,.085,.045)],.0030,(kab,gs)[s>0])
    with teil('impl_kielholer'): # Schockknoechel beide Haende
        for s_ in'RL':
            w_=g(f'wrist.{s_}'); kn=[g(f'finger{f}-1.{s_}') for f in(2,3,4,5)]; Hn=(L.dreh(f'wrist.{s_}')); m=sum(kn,Vector())/4; d=(m-w_).normalized(); qr=(kn[0]-kn[3]).normalized(); n=d.cross(qr).normalized(); pa=(g(f'finger3-3.{s_}')-m); n=-n if n.dot(pa)>0 else n
            hb=baum(ob('Koerper')+ob('Handschuh')); 
            for i,p in enumerate(kn):
                t=hb.ray_cast(p+n*.08,-n); q=(t[0] or p+n*.012)+n*.002; o=koerperform('Kontakt','zyl',ms,(.013,.013,.010),q,n.to_track_quat('Z','Y').to_matrix(),.002,12); o['k']=f'finger{i+2}-1.{s_}'; o=koerperform('KLicht','kugel',li,(.006,.006,.005),q+n*.005,seg=8); o['k']=f'finger{i+2}-1.{s_}'
            t=hb.ray_cast(w_.lerp(m,.45)+n*.08,-n); q=(t[0] or w_.lerp(m,.45)+n*.014)+n*.004; o=koerperform('KBlock','wuerfel',me,(.034,.040,.010),q,Matrix((qr,d,n)).transposed(),.003); o['k']=f'wrist.{s_}'
            for i in(0,3): o=rohr('KKabel',[q+qr*(.012 if i==0 else -.012)+d*.018,q.lerp(kn[i]+n*.02,.6),kn[i]+n*.017],.0018,kab); o['k']=f'wrist.{s_}'
    with teil('impl_feinmech'): # Cortexbuchse hinter dem linken Ohr
        t=seit(1,.052,.075); p=(t[0] or h(.07,.052,.075)); n=(t[1] if t[0] else rd(1,0,0)); q=n.to_track_quat('Z','Y').to_matrix(); koerperform('Buchse','zyl',st,(.040,.040,.010),p+n*.002,q,.003,24); koerperform('BLoch','zyl',gs,(.022,.022,.004),p+n*.0075,q,.001,20)
        for i in range(5): w=i*1.257; koerperform('BPin','zyl',ms,(.0035,.0035,.008),p+n*.009+q@Z(.006*math.cos(w),.006*math.sin(w),0),q,.0005,8)
        koerperform('Stecker','zyl',ru,(.018,.018,.030),p+n*.022,q,.003,16); koerperform('BLicht','kugel',li,(.006,.006,.006),p+q@Z(.015,.0,.008),seg=8); rohr('BKabel',[p+n*.036,p+n*.050+rd(0,.3,-1)*.030,h(.075,.085,-.02),h(.045,.095,-.075),h(.0,.105,-.12)],.0042,gs)
        for i in range(4): w=i*1.6; p1=seit(1,.052+.030*math.cos(w),.075+.030*math.sin(w)); 
if __name__=='__main__':
    g=sys.argv[1]; L=laden(g); einteilen(L); import ding; auswahl(L,g=='w')
    for o in list(bpy.context.scene.objects):
        if o.get('teil')=='weg': bpy.data.objects.remove(o)
    bpy.ops.wm.save_as_mainfile(filepath=f'/home/claude/figur/d3/{g}2.blend'); z={}
    for o in bpy.context.scene.objects:
        if 'teil' in o: z[o['teil']]=z.get(o['teil'],0)+1
    print('TEILE',z)
