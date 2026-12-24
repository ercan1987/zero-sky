"""Kleidung mit Stoffsimulation, Schalen vom Koerper, Haare und Ausruestung"""
from mensch import *; import stoff as K
from mathutils import noise
rng=np.random.default_rng(7)
def obj(name,me): o=bpy.data.objects.new(name,me); bpy.context.scene.collection.objects.link(o); return o
def mod(o,typ,**k):
    m=o.modifiers.new(typ,typ)
    for a,v in k.items(): setattr(m,a,v)
    return m
def anwenden(o):
    d=bpy.context.evaluated_depsgraph_get(); me=bpy.data.meshes.new_from_object(o.evaluated_get(d)); o.modifiers.clear(); a=o.data; o.shape_key_clear() if a.shape_keys else None; o.data=me; return o
def glatt(o,winkel=None):
    o.data.polygons.foreach_set('use_smooth',[True]*len(o.data.polygons)); 
    if winkel: o.data.set_sharp_from_angle(angle=math.radians(winkel))
    return o
def bearb(o,f):
    b=bmesh.new(); b.from_mesh(o.data); f(b); b.to_mesh(o.data); b.free(); o.data.update(); return o
def aussen(b):
    bmesh.ops.recalc_face_normals(b,faces=b.faces)
    if b.calc_volume(signed=True)<0: bmesh.ops.reverse_faces(b,faces=b.faces)
def randglatt(o,n=18):
    """Zackige Raender weich ziehen"""
    b=bmesh.new(); b.from_mesh(o.data); R=[v for v in b.verts if v.is_boundary]; nb={v:[e.other_vert(v) for e in v.link_edges if e.is_boundary] for v in R}
    for _ in range(n):
        q={v:(v.co*.4+sum((w.co for w in nb[v]),Vector())*.6/len(nb[v])) for v in R if nb[v]}
        for v,c in q.items(): v.co=c
        for v in b.verts:
            if not v.is_boundary and any(e.other_vert(v).is_boundary for e in v.link_edges): v.co=v.co*.6+sum((e.other_vert(v).co for e in v.link_edges),Vector())/len(v.link_edges)*.4
    b.to_mesh(o.data); b.free(); o.data.update()
class Leib:
    def __init__(s,P,pose):
        s.P=P; s.pose=dict(pose); s.M=posen(P,pose); s.V=haut(P,W0,s.M); s.A=B2(P); s.B=B2(s.V); s.weg=set(); s.teile=[]
        s.J={k:B2(P[v].mean(0)[None])[0] for k,v in BM['joints'].items()}
    def gel(s,knochen,ende='head'):
        """Gelenk in der Pose (Blender-Meter)"""
        b=next(b for b in BM['bones'] if b['name']==knochen); p=np.append(s.P[BM['joints'][b[ende]]].mean(0),1); return Vector(B2((s.M[BN.index(knochen)]@p)[None,:3])[0])
    def dreh(s,knochen):
        R=s.M[BN.index(knochen)][:3,:3]; C=np.array([[1,0,0],[0,0,-1],[0,1,0]]); return Matrix((C@R@C.T).tolist())
    def kleid(s,datei,mat,ab=0):
        t=Teil(datei,s.P); s.weg|=set(t.weg.tolist()); V=haut(t.P,t.W,s.M); o=netz(t.m['id'],B2(V),t.fs,t.fv,t.fu,t.uv); o.data.materials.append(mat); mod(o,'SUBSURF',levels=1,render_levels=1); s.teile.append(o); return o
    def koerper(s,mat,weg=(),drunter=0):
        V=s.V
        if drunter:
            me=bpy.data.meshes.new('t'); me.from_pydata(s.B[:13380].tolist(),[],[list(map(int,dict.fromkeys(q))) for q in FV if (q<13380).all()]); me.update(); n=np.zeros(13380*3); me.vertex_normals.foreach_get('vector',n); n=n.reshape(-1,3); V=s.V.copy(); w=np.array(sorted(s.weg),int); w=w[w<13380]; V[w]-=np.stack([n[w,0],n[w,2],-n[w,1]],1)*drunter*10
        o=koerpernetz(V,(set() if drunter else s.weg)|set(weg)); o.data.materials.append(mat); mod(o,'SUBSURF',levels=1,render_levels=1); s.teile.append(o); return o
    def augen(s,bild):
        t=Teil('proxies/eyes_high-poly.pack',s.P); o=netz('Auge',B2(haut(t.P,t.W,s.M)),t.fs,t.fv,t.fu,t.uv); o.data.materials.append(K.auge('Auge',bild)); s.teile.append(o)
    def panzer(s,name,maske,ab,mat,dicke=.006,sub=2,glaettung=8):
        """Blechteil, das der Koerperform folgt"""
        o=s.schale(name,maske,ab,mat,dicke,sub=1); so=o.modifiers; so.clear(); randglatt(o); mod(o,'SMOOTH',iterations=glaettung,factor=.6); mod(o,'SOLIDIFY',thickness=dicke,offset=1); mod(o,'BEVEL',width=.0018,segments=1); mod(o,'SUBSURF',levels=1,render_levels=1); return o
    def brauen(s,nr,ton,fest=False):
        x=next(q for q in CAT['eyebrows'] if q['id']==f'eyebrow{nr:03}'); t=Teil(x['file'],s.P); o=netz('Braue',B2(haut(t.P,t.W,s.M)),t.fs,t.fv,t.fu,t.uv); o.data.materials.append(K.kartenhaar('Braue',x['material']['diffuse'],ton,fest=fest)); s.teile.append(o)
    def schale(s,name,maske,dicke,mat,wand=.004,rauh=0,sub=1):
        """Eng anliegendes Teil aus der Koerperoberflaeche: Handschuh, Stiefelschaft, Panzer"""
        me=bpy.data.meshes.new('t'); k=np.where(maske)[0]; idx=-np.ones(len(s.P),int); idx[k]=range(len(k)); f=FV[maske[FV].all(1)]; f=f[(f<13380).all(1)]
        me.from_pydata(s.B[k].tolist(),[],[[int(idx[a]) for a in dict.fromkeys(q)] for q in f]); me.update(); o=obj(name,me)
        n=np.zeros(len(me.vertices)*3); me.vertex_normals.foreach_get('vector',n); c=s.B[k]+n.reshape(-1,3)*dicke
        if rauh: c+=n.reshape(-1,3)*np.array([[noise.noise(Vector(p)*28)] for p in c])*rauh
        me.vertices.foreach_set('co',c.ravel()); glatt(o); mod(o,'SOLIDIFY',thickness=wand,offset=1); mod(o,'SUBSURF',levels=sub,render_levels=sub); o.data.materials.append(mat); s.teile.append(o); return o
    def mantel(s,name,mat,saum=.45,weite=1.0,aermel=.92,schlitz=True,kragen=.0,dick=.022,fall=.10,bilder=64,voxel=.0125,offen=.02,wand=.005,biege=1.2,kinder=(),rest=.05,seite=0,hals=0,ohne_arm=(),risse=(),zack=0,abst=.008,achsel=0):
        """Schale um Rumpf und Arme, darunter ein Rock bis zum Saum, dann echte Stoffsimulation"""
        import hashlib
        sl='/tmp/tuch_'+hashlib.md5(repr((name,s.B.round(4).tobytes(),saum,weite,aermel,schlitz,dick,fall,bilder,voxel,offen,biege,rest,seite,hals,ohne_arm)+((tuple(risse),zack) if risse or zack else ())+((abst,'arm') if abst!=.008 else ())+((achsel,) if achsel else ())).encode()).hexdigest()+'.npz'
        def fertig(o):
            o.data.materials.clear(); o.data.materials.append(mat); glatt(o); mod(o,'SMOOTH',iterations=2,factor=.4); mod(o,'SOLIDIFY',thickness=wand,offset=1); mod(o,'SUBSURF',levels=1,render_levels=1); s.teile.append(o); return o
        if os.path.exists(sl):
            z=np.load(sl); o=netz(name,z['v'],z['fs'],z['fv']); randglatt(o,2 if zack else 8); return fertig(o)
        reg=REG; A_=s.A; ko=A_[:13380]; boden=ko[:,2].min(); gr=ko[:,2].max()-boden; hem=boden+saum*gr
        m=np.isin(reg,[2,4,5,3]); 
        for h in ohne_arm: m&=~(np.isin(reg,[4,5])&((A_[:,0]>0)==(h=='L')))
        ae=aermel if isinstance(aermel,dict) else {'L':aermel,'R':aermel}
        for sd,h in((1,'L'),(-1,'R')):
            a=s.J[f'upperarm01.{h}____head']; e=s.J[f'wrist.{h}____head']; d=e-a; t=((A_-a)@d)/(d@d); m&=~((t>ae[h])&(A_[:,0]*sd>.12)&np.isin(reg,[4,5]))
        k=np.where(m)[0]; idx=-np.ones(len(A_),int); idx[k]=range(len(k)); f=FV[m[FV].all(1)]; f=f[(f<13380).all(1)]
        me=bpy.data.meshes.new(name); me.from_pydata(A_[k].tolist(),[],[[int(idx[a]) for a in dict.fromkeys(q)] for q in f]); me.update(); o=obj(name,me)
        n=np.zeros(len(me.vertices)*3); me.vertex_normals.foreach_get('vector',n); c=A_[k]+n.reshape(-1,3)*dick; me.vertices.foreach_set('co',c.ravel())
        def zu(b):
            bmesh.ops.holes_fill(b,edges=[e for e in b.edges if e.is_boundary],sides=0); 
            for _ in range(4):
                r_=[e for e in b.edges if e.is_boundary]
                if not r_: break
                bmesh.ops.collapse(b,edges=r_,uvs=False); bmesh.ops.dissolve_degenerate(b,dist=1e-5,edges=b.edges[:]); bmesh.ops.holes_fill(b,edges=[e for e in b.edges if e.is_boundary],sides=0)
            bmesh.ops.triangulate(b,faces=[f for f in b.faces if len(f.verts)>4]); aussen(b); print('offene Kanten',sum(e.is_boundary for e in b.edges),'Volumen',b.calc_volume())
        bearb(o,zu)
        # Rock: Ringe vom Bauch bis zum Saum
        T=A_[np.isin(reg,[2,3])&(np.arange(len(A_))<13380)]; tail=s.J['spine03____head'][2]; hu=s.J['upperleg01.L____head'][2]; ring=[]; hoe=np.linspace(tail,hem-.03,14); NN=40; bl=bpy.data.meshes.new('r'); vs=[]; fs=[]
        for i,z in enumerate(hoe):
            q=T[abs(T[:,2]-max(z,hu-.03))<.03]; cx,cy=q[:,0].mean(),(q[:,1].max()+q[:,1].min())/2; rx=(np.ptp(q[:,0])/2+dick+.006)*weite; ry=(np.ptp(q[:,1])/2+dick+.006)*weite; u=max(0,hu-z); rx+=u*fall*1.0; ry+=u*fall*1.5
            for j in range(NN): w=2*math.pi*j/NN; vs.append((cx*0+rx*math.cos(w),cy+ry*math.sin(w),z))
        for i in range(len(hoe)-1):
            for j in range(NN): a=i*NN+j; b=i*NN+(j+1)%NN; fs.append((a,b,b+NN,a+NN))
        fs.append(tuple(range(NN))); fs.append(tuple(reversed(range((len(hoe)-1)*NN,len(hoe)*NN)))); bl.from_pydata(vs,[],fs); r=obj('r',bl); bearb(r,aussen)
        bpy.ops.object.select_all(action='DESELECT'); r.select_set(True); o.select_set(True); bpy.context.view_layer.objects.active=o; bpy.ops.object.join()
        mod(o,'REMESH',mode='VOXEL',voxel_size=voxel); mod(o,'SMOOTH',iterations=6,factor=.5); anwenden(o)
        nk=s.J['neck01____head']; halsz=nk[2]-.005+hals; handg={h:(s.J[f'upperarm01.{h}____head'],s.J[f'wrist.{h}____head']) for h in 'LR'}
        def schnitt(b):
            weg=[]
            for v in b.verts:
                p=np.array(v.co); wi=math.degrees(math.atan2(p[0],-(p[1]-nk[1]))); hz=hem+zack*(noise.noise(Vector((p[0]*14,p[1]*14,3.3)))+.6*noise.noise(Vector((p[0]*40,p[1]*40,7.1))))*1.3; am=any(p[0]*sd_>.17 and np.linalg.norm(np.cross(p-handg[h_][0],handg[h_][1]-handg[h_][0]))/np.linalg.norm(handg[h_][1]-handg[h_][0])<.115 and ((p-handg[h_][0])@(handg[h_][1]-handg[h_][0]))>0 for sd_,h_ in((1,'L'),(-1,'R'))); raus=(not am and (p[2]<hz or any(abs((wi-w0+180)%360-180)*math.pi/180*math.hypot(p[0],p[1]-nk[1])<.010 and p[2]<hem+hh for w0,hh in risse))) or (p[2]>halsz-.03+.9*max(0,p[1]-nk[1]) and abs(p[0])<.085)
                for sd,h in((1,'L'),(-1,'R')):
                    a,e=handg[h]; d=e-a; t=((p-a)@d)/(d@d)
                    if p[0]*sd>.2 and t>ae[h]-.03+zack*.9*noise.noise(Vector(p)*30): raus=True
                if h and any((p[0]*(1 if q=='L' else -1)>achsel and ((p-handg[q][0])@(handg[q][1]-handg[q][0]))/((handg[q][1]-handg[q][0])@(handg[q][1]-handg[q][0]))>.06 and p[2]>s.J['spine03____head'][2]) for q in ohne_arm): raus=True
                if schlitz and p[1]<nk[1]-.02 and p[2]<halsz and abs(p[0]-seite)<offen*(1+max(0,(hu-p[2])*1.2)): raus=True
                if raus: weg.append(v)
            bmesh.ops.delete(b,geom=weg,context='VERTS'); bmesh.ops.triangulate(b,faces=[]); 
        print('vor Schnitt',len(o.data.vertices),np.ptp([v.co.z for v in o.data.vertices]) if o.data.vertices else 0); bearb(o,schnitt); print('nach',len(o.data.vertices)); me=o.data; co=np.zeros(len(me.vertices)*3); me.vertices.foreach_get('co',co); co=co.reshape(-1,3)
        # Gewichte vom naechsten Koerperpunkt, damit die gehaltenen Stellen der Pose folgen
        from scipy.spatial import cKDTree
        kk=np.where(m)[0]; di,ii=cKDTree(A_[kk]).query(co,k=4); w=1/(di+1e-3); w/=w.sum(1,keepdims=True); W=np.einsum('nk,nkj->nj',w,W0[kk[ii]])
        Mb=[]; C=np.array([[1,0,0,0],[0,0,-1,0],[0,1,0,0],[0,0,0,1.]]); Sk=np.diag([.1,.1,.1,1]); G=C@Sk; Gi=np.linalg.inv(G); MB=np.stack([G@x@Gi for x in s.M]); T4=np.tensordot(W,MB,1); zl=np.einsum('nij,nj->ni',T4[:,:3,:3],co)+T4[:,:3,3]
        o.shape_key_add(name='Basis'); sk=o.shape_key_add(name='Pose'); sk.data.foreach_set('co',zl.astype(np.float32).ravel())
        for fr,vv in((1,0),(26,1)): sk.value=vv; sk.keyframe_insert('value',frame=fr)
        g=o.vertex_groups.new(name='halt'); sh=max(s.J['upperarm01.L____head'][2],0)
        for i,p in enumerate(co):
            h=np.clip((p[2]-(sh+.025))/.05,0,1)*np.clip((.2-abs(p[0]))/.06,0,1)
            if h>0: g.add([i],float(h),'REPLACE')
        # Koerper als Hindernis
        kb=np.arange(len(A_))<13380; hin=netz('hin',s.A[:13380],np.full(len(FV),4),FV.ravel()) if False else None
        me2=bpy.data.meshes.new('hin'); me2.from_pydata(s.A[:13380].tolist(),[],[list(map(int,dict.fromkeys(q))) for q in FV if (q<13380).all()]); hin=obj('hin',me2); hin.shape_key_add(name='B'); s2=hin.shape_key_add(name='P'); s2.data.foreach_set('co',s.B[:13380].astype(np.float32).ravel())
        for fr,vv in((1,0),(26,1)): s2.value=vv; s2.keyframe_insert('value',frame=fr)
        hin.modifiers.new('c','COLLISION'); hin.collision.thickness_outer=abst; hin.collision.thickness_inner=.05; hin.collision.cloth_friction=12
        cl=o.modifiers.new('cloth','CLOTH'); q=cl.settings; q.quality=7; q.mass=.35; q.tension_stiffness=q.compression_stiffness=22; q.shear_stiffness=8; q.bending_stiffness=biege; q.air_damping=1.5; q.vertex_group_mass='halt'; q.shrink_min=-rest
        cl.collision_settings.distance_min=.005; cl.collision_settings.collision_quality=4; cl.point_cache.frame_end=bilder; sc=bpy.context.scene; sc.frame_end=bilder
        for fr in range(1,bilder+1): sc.frame_set(fr)
        d=bpy.context.evaluated_depsgraph_get(); neu_=bpy.data.meshes.new_from_object(o.evaluated_get(d)); o.modifiers.clear(); o.shape_key_clear(); o.data=neu_; bpy.data.objects.remove(hin); sc.frame_set(1)
        me=o.data; v=np.zeros(len(me.vertices)*3,np.float32); me.vertices.foreach_get('co',v); fv=np.zeros(len(me.loops),np.int32); me.loops.foreach_get('vertex_index',fv); fs=np.array([p.loop_total for p in me.polygons]); np.savez(sl,v=v.reshape(-1,3),fv=fv,fs=fs); return fertig(o)
def rohr(name,punkte,r,mat,cyc=False,auf=8):
    c=bpy.data.curves.new(name,'CURVE'); c.dimensions='3D'; c.bevel_depth=r; c.bevel_resolution=2; c.resolution_u=auf; sp=c.splines.new('BEZIER' if len(punkte)<40 else 'POLY'); 
    if sp.type=='BEZIER':
        sp.bezier_points.add(len(punkte)-1)
        for b,p in zip(sp.bezier_points,punkte): b.co=p; b.handle_left_type=b.handle_right_type='AUTO'
    else:
        sp.points.add(len(punkte)-1)
        for b,p in zip(sp.points,punkte): b.co=(*p,1)
    sp.use_cyclic_u=cyc; o=obj(name,c); c.materials.append(mat); return o
def koerperform(name,art,mat,gr=(1,1,1),ort=(0,0,0),dreh=None,fase=.0,seg=24):
    b=bmesh.new()
    if art=='wuerfel': bmesh.ops.create_cube(b,size=1)
    elif art=='zyl': bmesh.ops.create_cone(b,cap_ends=True,segments=seg,radius1=.5,radius2=.5,depth=1)
    elif art=='kegel': bmesh.ops.create_cone(b,cap_ends=True,segments=seg,radius1=.5,radius2=.3,depth=1)
    elif art=='kugel': bmesh.ops.create_uvsphere(b,u_segments=seg,v_segments=seg//2,radius=.5)
    for v in b.verts: v.co=Vector(a*g for a,g in zip(v.co,gr))
    me=bpy.data.meshes.new(name); b.to_mesh(me); b.free(); o=obj(name,me); o.data.materials.append(mat); o.location=ort
    if dreh is not None: o.rotation_euler=(dreh.to_euler() if hasattr(dreh,'to_euler') else dreh)
    if fase: mod(o,'BEVEL',width=fase,segments=2)
    glatt(o,35); return o
def ring(mitte,rx,ry,dreh=Matrix.Identity(3),n=48,wackel=0,ph=0):
    return [Vector(mitte)+dreh@Vector((rx*math.cos(2*math.pi*i/n),ry*math.sin(2*math.pi*i/n),wackel*math.sin(3*2*math.pi*i/n+ph))) for i in range(n)]
def haare(L,name,maske,n,laenge,mat,richtung,dicke=.0002,kraus=0.,streu=.25,fall=.5,seg=7,knochen='head',norm=.9):
    """Straehnen aus der Kopfhaut: maske(p) in Ruhelage, richtung(p,n)->Vector"""
    f=[q for q in FV if (q<13380).all() and maske(L.A[q].mean(0))]; f=np.array(f)
    if len(f)==0: print('keine Haarflaeche',name); return
    a,b,c=[L.B[f[:,i]] for i in range(3)]; d=L.B[f[:,3]]; fl=np.linalg.norm(np.cross(b-a,c-a),axis=1)+1e-12; w=rng.choice(len(f),n,p=fl/fl.sum()); u,v=rng.random((2,n,1)); 
    p=(a[w]*(1-u)+b[w]*u)*(1-v)+(d[w]*(1-u)+c[w]*u)*v; no=np.cross(b-a,d-a)[w]; no/=np.linalg.norm(no,axis=1,keepdims=True)+1e-9
    ruhe=(L.A[f[w,0]]+L.A[f[w,2]])/2; Dm=np.array(L.dreh(knochen)); P=np.zeros((n,seg,3)); P[:,0]=p-no*.001
    ln=np.array([laenge(q) if callable(laenge) else laenge for q in ruhe])*(1+rng.normal(0,.18,n)); r=np.array([list(richtung(Vector(q),Vector(Dm.T@m))) for q,m in zip(ruhe,no)]); r=r@Dm.T; r+=rng.normal(0,streu,r.shape)*.35; r/=np.linalg.norm(r,axis=1,keepdims=True)+1e-9; ph=rng.random((n,3))*6.3
    for i in range(1,seg):
        t=i/(seg-1); q=no*max(0,.5-t)*norm+r+np.array([0,0,-1])*fall*t; q/=np.linalg.norm(q,axis=1,keepdims=True); P[:,i]=P[:,i-1]+q*(ln/(seg-1))[:,None]+kraus*np.sin(ph+t*14)*(ln/(seg-1))[:,None]
        if kraus==0 or True: # nicht in den Kopf hinein
            if i==1: ko_=L.A[(REG==0)]-L.J['head____head']; ko_=ko_[ko_[:,2]>.055]; lo_,hi_=ko_.min(0),ko_.max(0); mz=hi_[2]-(hi_[2]-.0)*.52; mm_=np.array([(lo_[0]+hi_[0])/2,(lo_[1]+hi_[1])/2,mz]); rr_=np.array([(hi_[0]-lo_[0])/2*.99,(hi_[1]-lo_[1])/2*.99,hi_[2]-mz]); m0=np.array(L.gel(knochen))
            dv=(P[:,i]-m0)@Dm-mm_; dd=np.linalg.norm(dv/rr_,axis=1); k=(dd<1.02)&(dv[:,2]>-.03); P[k,i]=m0+(mm_+dv[k]/dd[k,None]*1.03)@Dm.T
    h=bpy.data.hair_curves.new(name); h.add_curves([seg]*n); h.attributes['position'].data.foreach_set('vector',P.astype(np.float32).ravel()); ra=h.attributes.get('radius') or h.attributes.new('radius','FLOAT','POINT'); ra.data.foreach_set('value',np.tile(np.linspace(1,.35,seg)*dicke,n).astype(np.float32)); o=obj(name,h); h.materials.append(mat); L.teile.append(o); return o

from mathutils.bvhtree import BVHTree
def baum(objs,L=None):
    """Mit L: nur Rumpf und Beine, damit Riemen nicht ueber die Arme laufen"""
    if L is not None:
        from scipy.spatial import cKDTree
        kt=cKDTree(L.B[:13380]); arm=np.isin(REG[:13380],[4,5,6])
    d=bpy.context.evaluated_depsgraph_get(); vs=[];fs=[]
    for o in objs:
        e=o.evaluated_get(d); me=e.to_mesh(); n=len(vs); q=[o.matrix_world@v.co for v in me.vertices]; vs+=q; ok=~arm[kt.query(np.array(q))[1]] if L is not None and q else np.ones(len(q),bool); fs+=[[n+i for i in p.vertices] for p in me.polygons if all(ok[i] for i in p.vertices)]; e.to_mesh_clear()
    return BVHTree.FromPolygons(vs,fs)
def umlauf(bv,mitte,normale,ab=.006,n=72,weit=.6,glaett=3):
    """Linie rund um die Figur in einer Ebene, liegt auf der Oberflaeche auf"""
    z=Vector(normale).normalized(); x=z.cross(Vector((0,1,0))).normalized(); y=z.cross(x); rs=[]
    for i in range(n):
        w=2*math.pi*i/n; d=x*math.cos(w)+y*math.sin(w); h=bv.ray_cast(Vector(mitte)+d*weit,-d,weit)
        if weit<.2: # Gliedmasse: von innen nach aussen, damit nichts anderes getroffen wird
            h=bv.ray_cast(Vector(mitte),d,weit); 
            for _ in range(4):
                h2=bv.ray_cast(h[0]+d*.0006,d,.011) if h[0] else (None,)
                if h2[0] is None: break
                h=h2
        rs.append((h[0]-Vector(mitte)).length if h[0] else np.nan)
    rs=np.array(rs); g=~np.isnan(rs); ii=np.arange(n); rs=np.interp(ii,np.concatenate([ii[g]-n,ii[g],ii[g]+n]),np.tile(rs[g],3)) if g.any() else np.full(n,.16)
    if weit<.2: md=np.percentile(rs,25); rs=np.clip(rs,md*.7,md*1.35)
    for _ in range(glaett): # Huelle: Einbuchtungen ueberspannen
        rs=np.maximum(rs,(np.roll(rs,1)+np.roll(rs,-1))/2*.997)
    return [Vector(mitte)+(x*math.cos(2*math.pi*i/n)+y*math.sin(2*math.pi*i/n))*(rs[i]+ab) for i in range(n)],z
def gurt(name,bv,mitte,normale,breite,mat,ab=.004,dick=.004,glaett=3,n=72,weit=.6):
    p,z=umlauf(bv,mitte,normale,ab,n,weit,glaett); vs=[];fs=[]
    for q in p: vs+=[q-z*breite/2,q+z*breite/2]
    for i in range(n): a=2*i; b=2*((i+1)%n); fs.append((a,b,b+1,a+1))
    me=bpy.data.meshes.new(name); me.from_pydata(vs,[],fs); o=obj(name,me); mod(o,'SOLIDIFY',thickness=dick,offset=0); mod(o,'BEVEL',width=.0012,segments=1); glatt(o,40); o.data.materials.append(mat); return p
def tasche(name,p,mitte,gr,mat,schnalle=None):
    """Guerteltasche am Punkt p, zeigt nach aussen"""
    v=Vector(p)-Vector(mitte); v.z=0; v.normalize(); q=v.to_track_quat('Y','Z').to_matrix(); o=koerperform(name,'wuerfel',mat,gr,Vector(p)+v*gr[1]*.5-Vector((0,0,gr[2]*.35)),q,.008); k=koerperform(name+'k','wuerfel',mat,(gr[0]*1.05,gr[1]*1.08,gr[2]*.42),Vector(p)+v*gr[1]*.53-Vector((0,0,gr[2]*.05)),q,.006)
    if schnalle: koerperform(name+'s','wuerfel',schnalle,(.014,.006,.02),Vector(p)+v*(gr[1]*1.1)-Vector((0,0,gr[2]*.24)),q,.002)
def schal(L,mat,lagen=3,r=.02,mitte=None,rx=.085,ry=.085,hoch=0):
    m=mitte or L.gel('neck01')+Vector((0,-.005,.0+hoch))
    for i in range(lagen):
        p=ring(m+Vector((0,-.008*i,.02*i-.012)),rx-.006*i,ry-.004*i,L.dreh('neck01'),40,.008,i*2.1); o=rohr('Schal',p,r,mat,True); o.data.bevel_resolution=5
        bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active=o; bpy.ops.object.convert(target='MESH'); o=bpy.context.object
        for v in o.data.vertices: n=noise.noise(v.co*30+Vector((i*5,0,0)))*.010+noise.noise(Vector((v.co.x*18,v.co.y*18,v.co.z*120)))*.007; v.co+=v.normal*n
        glatt(o)
def brille(L,mat_r,mat_g,stirn=True,gurtmat=None,r=.027):
    Rm=L.dreh('head'); k=L.gel('head'); au=[(Vector(B2(L.V[REG==0])[0]))]; e=(L.gel('eye.L')+L.gel('eye.R'))/2; e+=Rm@Vector((0,-.022,.052 if stirn else .001)); kipp=Matrix.Rotation(math.radians(-24 if stirn else 0),3,'X')
    for sx in(-1,1):
        c=e+Rm@Vector((sx*.034,.0,0)); q=Rm@kipp@Matrix.Rotation(math.radians(90),3,'X')@Matrix.Rotation(math.radians(-sx*10),3,'Y'); koerperform('Brille','zyl',mat_r,(r*2.15,r*2.15,.026),c,q,.003); koerperform('Glas','kugel',mat_g,(r*1.75,r*1.75,.012),c+q@Vector((0,0,.0125)),q)
    koerperform('Steg','wuerfel',mat_r,(.02,.012,.01),e,Rm)
    return e
def bolzen(o,punkte,r,mat):
    for p,d in punkte: koerperform('Bolzen','kugel',mat,(r,r,r*.6),p,d,seg=10)
def alles_ausser(): return [o for o in bpy.context.scene.objects if o.type in('MESH','CURVE')]

def grund(L,schuh,smat,schaft=None,handmat=None,ab=-.03,seite=None):
    r=REG; knie=L.J['lowerleg01.L____head'][2]; fuss=L.J['foot.L____head'][2]; L.kleid(f'proxies/shoes_{schuh}.pack',smat)
    if schaft: L.schale('Schaft',np.isin(r,[7,8])&(L.A[:,2]<knie+ab)&(L.A[:,2]>fuss-.02),.026,smat if schaft is True else schaft,.004,rauh=.01)
    if handmat:
        hand=np.isin(r,[6])
        for h in 'LR': hand|=np.isin(r,[5])&(((L.A-L.J[f'wrist.{h}____head'])**2).sum(1)<.055**2)
        hand&=(np.ones(len(r),bool) if seite is None else (L.A[:,0]>0)==(seite=='L')); L.schale('Handschuh',hand&(np.arange(len(r))<13380),.0025,handmat,.002)
def muetze(L,mat,band,schirm,ab=0,kipp=-6,breit=1.25,abz=None):
    R=L.dreh('head')@Matrix.Rotation(math.radians(kipp),3,'X'); k=L.gel('head')+L.dreh('head')@Vector((0,-.004,.108+ab))
    koerperform('Band','zyl',band,(.176,.222,.045),k,R,.004,40); o=koerperform('Teller','kugel',mat,(.176*breit,.222*breit,.075),k+R@Vector((0,.004,.040)),R,seg=40)
    for v in o.data.vertices: v.co+=v.normal*noise.noise(v.co*22)*.006
    b=bmesh.new(); n=20; ob=[];un=[]
    for i in range(n+1):
        w=math.pi*(1.08+.84*i/n); d=Vector((math.cos(w)*.088,math.sin(w)*.111,0)); ob.append(b.verts.new(d)); e=Vector((math.cos(w)*.10,math.sin(w)*.111-.058*math.sin(math.pi*i/n),-.022*math.sin(math.pi*i/n))); un.append(b.verts.new(e))
    for i in range(n): b.faces.new((ob[i],ob[i+1],un[i+1],un[i]))
    me=bpy.data.meshes.new('Schirm'); b.to_mesh(me); b.free(); s=obj('Schirm',me); s.location=k+R@Vector((0,0,-.016)); s.rotation_euler=R.to_euler(); s.data.materials.append(schirm); mod(s,'SOLIDIFY',thickness=.004); mod(s,'SUBSURF',levels=1,render_levels=1); glatt(s)
    if abz: koerperform('Abz','zyl',abz,(.034,.034,.008),k+R@Vector((0,-.113,.012)),R@Matrix.Rotation(math.pi/2,3,'X'),.002)
def greife(L,h='R'):
    """Mitte der Faust"""
    return (L.gel(f'finger3-2.{h}')+L.gel(f'finger1-3.{h}'))/2
def stab(name,a,b,r,mat): return rohr(name,[Vector(a),Vector(a).lerp(Vector(b),.5),Vector(b)],r,mat)
def platte(name,umriss,mat,ort,dreh,dick=.006,woelb=0,fase=.002):
    """Blech aus einem Umriss (x,z), zur Koerperseite gewoelbt"""
    b=bmesh.new(); vs=[b.verts.new((x,0,z)) for x,z in umriss]; f=b.faces.new(vs); bmesh.ops.triangulate(b,faces=[f]); 
    for _ in range(3): bmesh.ops.subdivide_edges(b,edges=b.edges[:],cuts=1,use_grid_fill=True)
    for v in b.verts: v.co.y=woelb*(v.co.x**2+.5*v.co.z**2)*8+noise.noise(v.co*14)*.004
    bmesh.ops.recalc_face_normals(b,faces=b.faces); me=bpy.data.meshes.new(name); b.to_mesh(me); b.free(); o=obj(name,me); o.location=ort; o.rotation_euler=dreh.to_euler(); mod(o,'SOLIDIFY',thickness=dick,offset=0); mod(o,'BEVEL',width=fase,segments=1); glatt(o,40); o.data.materials.append(mat); return o

def filz(o,n=90,st=.8,seg=7):
    """Straehnen zu verfilzten Buescheln zusammenziehen"""
    from scipy.spatial import cKDTree
    a=o.data.attributes['position'].data; P=np.zeros(len(a)*3,np.float32); a.foreach_get('vector',P); P=P.reshape(-1,seg,3); g=rng.choice(len(P),min(n,len(P)),replace=False); i=cKDTree(P[g,0]).query(P[:,0])[1]; F=P[g][i]; z=st*rng.uniform(.65,1.1,len(P)).clip(0,1)
    for k in range(1,seg): w=(z*(k/(seg-1))**.7)[:,None]; P[:,k]=P[:,k]*(1-w)+F[:,k]*w
    a.foreach_set('vector',P.ravel()); return o

def traeger(name,bv,mitte,normale,breite,mat,unten,ab=.004,dick=.005):
    """Schulterriemen: laeuft vorn und hinten nur bis zur Hoehe unten"""
    p,z=umlauf(bv,mitte,normale,ab,96,.6,10); n=len(p); ok=[q.z>unten for q in p]; st=next((i for i in range(n) if ok[i] and not ok[i-1]),0); vs=[];fs=[];k=0
    while k<n and ok[(st+k)%n]: q=p[(st+k)%n]; vs+=[q-z*breite/2,q+z*breite/2]; k+=1
    for i in range(k-1): a=2*i; fs.append((a,a+2,a+3,a+1))
    me=bpy.data.meshes.new(name); me.from_pydata([tuple(v) for v in vs],[],fs); o=obj(name,me); mod(o,'SOLIDIFY',thickness=dick,offset=0); mod(o,'BEVEL',width=.0012,segments=1); glatt(o,40); o.data.materials.append(mat); return o
