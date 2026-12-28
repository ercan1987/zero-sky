"""Bewegungstechnik: Eine fertig gebaute Figur wird einmal ausgewertet, jeder Punkt an die Knochen gehaengt und dann Bild fuer Bild bewegt.
Kamera und Licht drehen sich um die Figur, deshalb muss die Geometrie je Bild nur einmal aufgebaut werden (acht Blickrichtungen)."""
from ding import *; from szene import *; from hand import *; import time,cv2,json
from scipy.spatial import cKDTree
C4=np.array([[1,0,0],[0,0,-1],[0,1,0]],float); B0=[b['name'] for b in BM['bones']]; ELT={b['name']:b['parent'] for b in BM['bones']}
STOFF=('Mantel','Jacke','Kittel','Weste','Umhang','Uniform'); VOLL=('Koerper','Handschuh','Anzug'); N=[6,10,8,3,8]
def euler(d):
    x,y,z=[math.radians(a) for a in d]; R=np.array(Matrix.Rotation(y,3,'Y')@Matrix.Rotation(z,3,'Z')@Matrix.Rotation(x,3,'X')); return C4@R@C4.T
def feiner(sc):
    """Kaesten und Zylinder unterteilen, damit die eingebrannte Farbe nicht nur an den Kanten sitzt"""
    for o in sc.objects:
        if o.type=='MESH' and 4<=len(o.data.vertices)<=130 and not any(m.type=='SUBSURF' for m in o.modifiers):
            g=max(o.dimensions); 
            if g>.035: m=o.modifiers.new('fein','SUBSURF'); m.subdivision_type='SIMPLE'; m.levels=m.render_levels=3 if g>.12 and len(o.data.vertices)<=24 else 2
class Skelett:
    def __init__(s,L): s.L=L; s.G={b:np.array(L.gel(b)) for b in B0}; s.po=L.pose; s.boden=float(L.B[:13380,2].min()); s.becken=(s.G['upperleg01.L']+s.G['upperleg01.R'])/2
    def matrizen(s,D,wurzel=(0,0,0),weg=(0,0,0),kipp=(0,0,0)):
        """D: Knochen -> zusaetzliche Drehung (Grad, MakeHuman-Achsen) um sein Gelenk im Stand"""
        T={}
        def m(b):
            if b in T: return T[b]
            p=ELT[b]; M=m(p) if p else np.eye(4)
            if b in D or not p:
                q=np.eye(4); R=euler(D.get(b,(0,0,0)) if p else wurzel); g=s.G[b] if p else s.becken; q[:3,:3]=R; q[:3,3]=g-R@g+(np.array(weg) if not p else 0); M=M@q
            T[b]=M; return M
        A=np.stack([m(b) for b in B0])
        if any(kipp): K_=np.eye(4); R=euler(kipp); g=np.array([s.becken[0],s.becken[1],s.boden]); K_[:3,:3]=R; K_[:3,3]=g-R@g; A=np.einsum('ij,njk->nik',K_,A)
        return A
class Puppe:
    def __init__(s,L):
        s.S=Skelett(L); s.L=L; sc=bpy.context.scene; r=REG[:13380]; KB=L.B[:13380]; baum_=cKDTree(KB); W=W0[:13380]; g=s.S.G
        arm=np.isin(r,[4,5,6]); torso=np.where(np.isin(r,[0,1,2,3]))[0]; rumpf=np.where(~arm)[0]; bt=cKDTree(KB[rumpf]); brust=np.where(np.isin(r,[2,3]))[0]; bb=cKDTree(KB[brust]); hz=s.S.becken[2]; kopf=np.array(L.gel('head'))+[0,0,.06]; ruecken=g['spine02']
        def seg(p,a,b): d=b-a; t=np.clip((p-a)@d/(d@d),0,1); return np.linalg.norm(p-(a+t[:,None]*d),axis=1)
        def armnah(p): return np.min([np.minimum(seg(p,g[f'upperarm01.{h}'],g[f'lowerarm01.{h}']),seg(p,g[f'lowerarm01.{h}'],g[f'wrist.{h}'])) for h in 'LR'],0)
        def mittel(ti,di): w=1/(di+2e-3)**2; w/=w.sum(1,keepdims=True); return np.einsum('nk,nkj->nj',w,W[ti])
        def fest(b): w=np.zeros(len(B0),np.float32); w[B0.index(b)]=1; return w
        def naechst(p,name):
            di,ii=baum_.query(p,k=6); w=mittel(ii,di)
            if name.startswith(VOLL): return w
            na=armnah(p)>=.10; 
            if na.any(): d2,i2=bt.query(p[na],k=6); w[na]=mittel(rumpf[i2],d2)
            if name.startswith(STOFF):
                k=(p[:,2]<hz)&(armnah(p)>=.10); a=np.clip((hz-p[:,2])/.32,0,1)*.80; l=np.clip((p[:,0]-s.S.becken[0]+.10)/.20,0,1); l=l*l*(3-2*l); q=np.zeros_like(w); q[:,B0.index('root')]=1-a; q[:,B0.index('upperleg01.L')]=a*l; q[:,B0.index('upperleg01.R')]=a*(1-l); u=np.clip((hz+.06-p[:,2])/.12,0,1)[:,None]; w=np.where((armnah(p)>=.10)[:,None],w*(1-u)+q*u,w)
            return w
        feiner(sc)
        dg=bpy.context.evaluated_depsgraph_get(); alle={}; tuch=[]; s.haar=[]; weg=[]
        for o in sc.objects:
            if o.type=='MESH' and o.modifiers and o.modifiers[-1].type=='SUBSURF' and o.modifiers[-1].name!='fein' and not o.name.startswith(('Koerper',)): 
                if len(o.data.vertices)>9000 or (400<len(o.data.vertices) and o.name.startswith(('Schal','Seil','Tau'))): o.modifiers[-1].levels=0
        dg.update()
        for o in list(sc.objects):
            if o.type in('MESH','CURVE'):
                e=o.evaluated_get(dg); me=e.to_mesh()
                if me is None or not len(me.vertices): continue
                n=len(me.vertices); v=np.zeros(n*3,np.float32); me.vertices.foreach_get('co',v); v=v.reshape(-1,3); mw=np.array(o.matrix_world); w=v@mw[:3,:3].T+mw[:3,3]; nl=len(me.loops); fv=np.zeros(nl,np.int32); me.loops.foreach_get('vertex_index',fv); fs=np.zeros(len(me.polygons),np.int32); me.polygons.foreach_get('loop_total',fs); mi=np.zeros(len(fs),np.int32); me.polygons.foreach_get('material_index',mi); uv=np.zeros(nl*2,np.float32)
                if me.uv_layers: me.uv_layers[0].data.foreach_get('uv',uv)
                c=w.mean(0); gr=np.linalg.norm(np.ptp(w,axis=0)); st=o.name.split('.')[0]
                if 'k' in o and o['k'] in B0: ww=np.tile(fest(o['k']),(n,1))
                elif st.startswith(VOLL): ww=naechst(w,st)
                elif np.linalg.norm(c-kopf)<.17 and gr<.42 and not st.startswith(STOFF+('Schal','Kapuze','Halsring')) or st in('Auge','Braue'): ww=np.tile(fest('head'),(n,1))
                elif c[1]>ruecken[1]+.13 and g['root'][2]<c[2]<kopf[2] and gr<.75 and not st.startswith(STOFF): ww=np.tile(fest('spine02'),(n,1))
                elif gr<.24:
                    if armnah(c[None])[0]<.12: di,ii=baum_.query(c[None],k=12); ww=mittel(ii,di)
                    elif c[2]>hz-.16: di,ii=bb.query(c[None],k=12); ww=mittel(brust[ii],di)
                    else: di,ii=bt.query(c[None],k=12); ww=mittel(rumpf[ii],di)
                    ww=np.tile(ww,(n,1))
                else: ww=naechst(w,st)
                mt=o.data.materials[0] if len(o.data.materials) else None; key=mt.name if mt else ''
                alle.setdefault(key,dict(m=mt,t=[]))['t'].append((w,v.copy(),ww.astype(np.float32),fv,fs,uv.reshape(-1,2))); 
                if st.startswith(STOFF+('Hose','Anzug','Koerper')): tuch.append((w[::3],ww[::3]))
                e.to_mesh_clear(); weg.append(o)
        TV=np.concatenate([a for a,_ in tuch]); TW=np.concatenate([b for _,b in tuch]); tb=cKDTree(TV)
        for o in list(sc.objects):
            if o.type=='CURVES':
                a=o.data.attributes['position'].data; p=np.zeros(len(a)*3,np.float32); a.foreach_get('vector',p); p=p.reshape(-1,3); ns=len(o.data.curves); k=len(a)//ns; w0=p[::k]; c=p.mean(0)
                if 'k' in o and o['k'] in B0: ww=np.tile(fest(o['k']),(ns,1))
                elif not o.name.startswith('Fransen') and np.linalg.norm(c-kopf)<.25: ww=np.tile(fest('head'),(ns,1))
                else: ww=TW[tb.query(w0)[1]]
                s.haar.append((o,p.reshape(ns,k,3),ww.astype(np.float32)))
        for o in weg: bpy.data.objects.remove(o)
        s.sammeln(alle)
        s.brennen(max(s.S.boden,-9))
        s.punkte=sum(len(x[1]) for x in s.netze); print('Punkte',s.punkte,'Netze',len(s.netze),'Haare',sum(len(h[1]) for h in s.haar)); s.fuss=KB[np.isin(r,[7,8])|(r>8)]; s.fussW=W[np.isin(r,[7,8])|(r>8)]; s.leib=KB[::7]; s.leibW=W[::7]
    def sammeln(s,alle):
        sc=bpy.context.scene
        s.netze=[]
        for key,d in alle.items():
            t=d['t']; off=np.cumsum([0]+[len(x[0]) for x in t]); V=np.concatenate([x[0] for x in t]); R=np.concatenate([x[1] for x in t]); WW=np.concatenate([x[2] for x in t]); fv=np.concatenate([x[3]+k for x,k in zip(t,off)]); fs=np.concatenate([x[4] for x in t]); uv=np.concatenate([x[5] for x in t]); me=bpy.data.meshes.new('N'); me.vertices.add(len(V)); me.vertices.foreach_set('co',V.ravel()); me.loops.add(len(fv)); me.loops.foreach_set('vertex_index',fv.astype(np.int32)); me.polygons.add(len(fs)); me.polygons.foreach_set('loop_start',np.concatenate([[0],np.cumsum(fs)[:-1]]).astype(np.int32)); u=me.uv_layers.new(name='UV'); u.data.foreach_set('uv',uv.ravel()); me.update(calc_edges=True); me.polygons.foreach_set('use_smooth',[True]*len(fs)); a=me.attributes.new('ruhe','FLOAT_VECTOR','POINT'); a.data.foreach_set('vector',R.astype(np.float32).ravel())
            o=bpy.data.objects.new('N_'+key,me); sc.collection.objects.link(o)
            if d['m']: me.materials.append(d['m'])
            bi=np.where(WW.max(0)>1e-4)[0]; s.netze.append((o,V,WW[:,bi],bi))
    def brennen(s,_b):
        """Farbe, Rauheit, Metall und Loecher einmal je Punkt festhalten, danach reicht ein einfaches Material"""
        sc=bpy.context.scene; sc.render.engine='CYCLES'; sc.cycles.device='CPU'; sc.cycles.samples=2; sc.render.threads_mode='FIXED'; sc.render.threads=2; sc.render.bake.target='VERTEX_COLORS'; sc.cycles.use_denoising=False; t=time.time(); fertig=[]
        for q in s.haar: q[0].hide_render=True
        for o,V,W,bi in s.netze:
            m=o.data.materials[0] if len(o.data.materials) else None; b=next((n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED'),None) if m else None
            if b is None or b.inputs['Emission Strength'].default_value>.01: fertig.append((o,V,W,bi)); continue
            tr=m.node_tree; em=tr.nodes.new('ShaderNodeEmission'); aus=next(n for n in tr.nodes if n.type=='OUTPUT_MATERIAL'); tr.links.new(em.outputs[0],aus.inputs[0]); kb=tr.nodes.new('ShaderNodeCombineXYZ'); erg=[]
            def ein(k,ziel):
                i=b.inputs[k]
                if i.links: tr.links.new(i.links[0].from_socket,ziel)
                else:
                    for l in list(ziel.links): tr.links.remove(l)
                    v=i.default_value; ziel.default_value=tuple(v) if hasattr(v,'__len__') else v
            for lauf_ in(0,1):
                if lauf_==0: ein('Base Color',em.inputs[0])
                else: ein('Roughness',kb.inputs[0]); ein('Metallic',kb.inputs[1]); ein('Alpha',kb.inputs[2]); tr.links.new(kb.outputs[0],em.inputs[0])
                a=o.data.color_attributes.new(f'b{lauf_}','FLOAT_COLOR','POINT'); o.data.color_attributes.active_color=a; bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active=o; bpy.ops.object.bake(type='EMIT'); c=np.zeros(len(V)*4,np.float32); o.data.color_attributes[f'b{lauf_}'].data.foreach_get('color',c); erg.append(c)
            fertig.append((o,V,W,bi))
        g=bpy.data.materials.new('Gebrannt'); g.use_nodes=True; tr=g.node_tree; b=next(n for n in tr.nodes if n.type=='BSDF_PRINCIPLED'); a0=tr.nodes.new('ShaderNodeAttribute'); a0.attribute_name='b0'; a1=tr.nodes.new('ShaderNodeAttribute'); a1.attribute_name='b1'; x=tr.nodes.new('ShaderNodeSeparateXYZ'); tr.links.new(a0.outputs['Color'],b.inputs['Base Color']); tr.links.new(a1.outputs['Vector'],x.inputs[0]); tr.links.new(x.outputs[0],b.inputs['Roughness']); tr.links.new(x.outputs[1],b.inputs['Metallic']); mm=tr.nodes.new('ShaderNodeMath'); mm.operation='GREATER_THAN'; mm.inputs[1].default_value=.5; tr.links.new(x.outputs[2],mm.inputs[0]); tr.links.new(mm.outputs[0],b.inputs['Alpha'])
        for o,*_ in fertig:
            if 'b1' in o.data.color_attributes: o.data.materials.clear(); o.data.materials.append(g)
        for q in s.haar: q[0].hide_render=False
        s.netze=fertig; print('eingebrannt %.1fs'%(time.time()-t),flush=True)
    @staticmethod
    def lbs(V,W,T): M=np.tensordot(W,T,1); return np.einsum('nij,nj->ni',M[:,:3,:3],V)+M[:,:3,3]
    def sichern(s,datei):
        """Alles, was der schnelle Renderer braucht, in eine Datei"""
        P=[];W=[];F=[];T=[];o0=0
        for o,V,w,bi in s.netze:
            me=o.data; n=len(V); w_=np.zeros((n,len(B0)),np.float32); w_[:,bi]=w; f=np.zeros((n,7),np.float32); m=me.materials[0] if len(me.materials) else None
            if 'b1' in me.color_attributes:
                c=np.zeros(n*4,np.float32); me.color_attributes['b0'].data.foreach_get('color',c); f[:,:3]=c.reshape(-1,4)[:,:3]; me.color_attributes['b1'].data.foreach_get('color',c); c=c.reshape(-1,4); f[:,3]=c[:,0]; f[:,4]=c[:,1]; f[:,5]=c[:,2]
            elif m: b=next((x for x in m.node_tree.nodes if x.type=='BSDF_PRINCIPLED'),None); f[:,:3]=b.inputs['Emission Color'].default_value[:3]; f[:,3]=.5; f[:,5]=1; f[:,6]=min(b.inputs['Emission Strength'].default_value,3.5)
            me.calc_loop_triangles(); t=np.zeros(len(me.loop_triangles)*3,np.int32); me.loop_triangles.foreach_get('vertices',t); P.append(V); W.append(w_); F.append(f); T.append(t.reshape(-1,3)+o0); o0+=n
        HP=[];HW=[];HF=[]
        for o,p,w in s.haar:
            m=o.data.materials[0]; h=list(m.get('haar',(.05,.04,.03,.1,.35))); ns,k,_=p.shape; u=np.linspace(0,k-1,7); i0=np.floor(u).astype(int).clip(0,k-2); fr=(u-i0)[None,:,None]; q=p[:,i0]*(1-fr)+p[:,i0+1]*fr; ra=np.zeros(ns*k,np.float32); o.data.attributes['radius'].data.foreach_get('value',ra); rg=np.random.default_rng(5); c=np.array(h[:3])[None]*(1+h[4]*(1 if o.name.startswith('Fransen') else .45)*rg.uniform(-1,1,(ns,1))); g=rg.random(ns)<h[3]; c[g]=(.20,.185,.16); HP.append(q); HW.append(w); ra=ra*(.45 if o.name.startswith('Fransen') else 2.6); HF.append(np.concatenate([c,ra.reshape(ns,k).mean(1)[:,None]],1))
        z=lambda x,l: np.concatenate(x) if x else np.zeros(l,np.float32)
        np.savez(datei,P=np.concatenate(P).astype(np.float32),W=np.concatenate(W),F=np.concatenate(F),T=np.concatenate(T).astype(np.int32),HP=z(HP,(0,7,3)).astype(np.float32),HW=z(HW,(0,len(B0))).astype(np.float32),HF=z(HF,(0,4)).astype(np.float32),G=np.stack([s.S.G[b] for b in B0]),boden=s.S.boden,LB=s.leib,LW=s.leibW,mund=np.array(getattr(s.L,'mund',[0,0,0]),float),pose=json.dumps({k:[float(x) for x in np.ravel(v)] for k,v in s.S.po.items() if not isinstance(v,np.ndarray) and len(v)==3}))
    def stelle(s,D,boden=True,heb=0.,**k):
        T=s.S.matrizen(D,**k); dz=0
        if boden: dz=s.S.boden-s.lbs(s.leib,s.leibW,T)[:,2].min()+heb
        T=T.copy(); T[:,2,3]+=dz; T=T.astype(np.float32)
        for o,V,W,bi in s.netze: o.data.vertices.foreach_set('co',s.lbs(V,W,T[bi]).astype(np.float32).ravel()); o.data.update()
        for o,P,W in s.haar:
            M=np.tensordot(W,T,1); q=np.einsum('nij,nkj->nki',M[:,:3,:3],P)+M[:,None,:3,3]; o.data.attributes['position'].data.foreach_set('vector',q.astype(np.float32).ravel()); o.data.update_tag()
B_,H_,AX,AY=340,320,170,225
def studio(boden,ss=2):
    sc=bpy.context.scene; sc.render.use_persistent_data=True; e=bpy.data.objects.new('Dreh',None); sc.collection.objects.link(e); welt('#6f8794',.75); ls=[flaeche((-2.4,-2.2,3.4),(0,0,0),1.3,230,'#ffe2bd'),flaeche((2.6,1.2,1.6),(0,0,.1),1.2,70,'#5fd3dd'),flaeche((-1.6,2.6,1.4),(0,0,.2),1,34,'#ff7aa0')]
    m=Vector((0,0,boden)); auf=Vector((0,math.sin(math.pi/6),math.cos(math.pi/6))); m=m+auf*((AY-H_/2)/78); c=kamera(m+Vector((0,-8*math.cos(math.pi/6),8*math.sin(math.pi/6))),m,ortho=max(B_,H_)/78)
    for o in ls+[c]: o.parent=e
    me=bpy.data.meshes.new('b'); me.from_pydata([(-5,-5,boden),(5,-5,boden),(5,5,boden),(-5,5,boden)],[],[(0,1,2,3)]); b=obj('Boden',me); b.is_shadow_catcher=True; m_=bpy.data.materials.new('Bo'); m_.use_nodes=True; b.data.materials.append(m_)
    return e
def acht(e,ziel,n,ss=1.5,proben=20,richt=range(8)):
    r=[]
    for d in richt:
        e.rotation_euler=(0,0,-math.radians(45*(1-d))); f=f'/tmp/roh/{ziel}_{n:03}_{d}.png'; male(f,int(B_*ss),int(H_*ss),proben,True)

class MPuppe(Puppe):
    """Monster aus starren Gliedern: jedes Objekt traegt sein Glied in o['k']"""
    def __init__(s,blend,gelenke):
        global B0
        bpy.ops.wm.open_mainfile(filepath=blend); sc=bpy.context.scene; B0=sorted({o['k'] for o in sc.objects if 'k' in o}); print('Glieder',len(B0)); s.L=None
        class S: pass
        s.S=S(); s.S.G={b:np.array(gelenke.get(b,[0,0,0]),float) for b in B0}; s.S.boden=float(sc['boden']); s.S.po={}; feiner(sc); dg=bpy.context.evaluated_depsgraph_get(); alle={}; s.haar=[]; weg=[]; LB=[];LW=[]
        for o in list(sc.objects):
            if o.type=='MESH' and len(o.data.polygons)>3 and not o.name.startswith(('Schuessel','Panzer','Bauch','Feld','Fetzen','Text')): bearb(o,lambda b: bmesh.ops.recalc_face_normals(b,faces=b.faces))
        dg.update()
        for o in list(sc.objects):
            w1=np.zeros(len(B0),np.float32); w1[B0.index(o.get('k','leib'))]=1
            if o.type in('MESH','CURVE'):
                e=o.evaluated_get(dg); me=e.to_mesh()
                if me is None or not len(me.vertices): continue
                n=len(me.vertices); v=np.zeros(n*3,np.float32); me.vertices.foreach_get('co',v); v=v.reshape(-1,3); mw=np.array(o.matrix_world); w=v@mw[:3,:3].T+mw[:3,3]; nl=len(me.loops); fv=np.zeros(nl,np.int32); me.loops.foreach_get('vertex_index',fv); fs=np.zeros(len(me.polygons),np.int32); me.polygons.foreach_get('loop_total',fs); uv=np.zeros((nl,2),np.float32); mt=o.data.materials[0] if len(o.data.materials) else None; ww=np.tile(w1,(n,1)); alle.setdefault(mt.name if mt else '',dict(m=mt,t=[]))['t'].append((w,v.copy(),ww,fv,fs,uv)); LB.append(w[::9]); LW.append(ww[::9]); e.to_mesh_clear(); weg.append(o)
            elif o.type=='CURVES':
                a=o.data.attributes['position'].data; p=np.zeros(len(a)*3,np.float32); a.foreach_get('vector',p); ns=len(o.data.curves)
                if o.name.startswith('Alge') and p.reshape(-1,3)[:,2].mean()<.25 and 'drohne' in blend: weg.append(o); continue
                s.haar.append((o,p.reshape(ns,-1,3),np.tile(w1,(ns,1))))
        for o in weg: bpy.data.objects.remove(o)
        s.sammeln(alle); s.brennen(0); s.leib=np.concatenate(LB); s.leibW=np.concatenate(LW)
def monster_puppe(n):
    """krabbe oder drohne: Gelenke aus den Baumassen ableiten"""
    bpy.ops.wm.open_mainfile(filepath=f'/home/claude/figur/aus/{n}2.blend'); sc=bpy.context.scene; Hu={k:np.array(v) for k,v in sc['hueft'].items()}; Fu={k:np.array(v) for k,v in sc['fuss'].items()}; G={'leib':[0,0,.44 if n in('krabbe','grossmutter') else 1.52]}; bein={}
    for k,F in Fu.items():
        H=Hu[k]; d=F-H; d[2]=0; l=np.linalg.norm(d); d/=l
        if 'knie' in sc: K_=np.array(sc['knie'][k]); F=F.copy(); F[2]=0
        elif n in('krabbe','grossmutter'): K_=H+d*(l/.8*.40)+[0,0,.235-.02*(int(k[1])%2)]+d*.055; F=F.copy(); F[2]=0
        else: d=F.copy(); d[2]=0; d/=np.linalg.norm(d); K_=np.array([0,0,1.52])+d*.86+[0,0,.13]
        G[k+'m']=H; G[k+'p']=K_; bein[k]=dict(h=H.tolist(),k=K_.tolist(),f=F.tolist(),**({'pol':[float(x) for x in sc['pol'][k]]} if 'pol' in sc else {}))
    if n in('krabbe','grossmutter'):
        for s_,g,gr in((1,'SL',1.22),(-1,'SR',.96)): W_=np.array([s_*.30,-.57,.44]); d=np.array([-s_*.36,-1,-.16]); d/=np.linalg.norm(d); G[g+'a']=Hu[g]; G[g+'h']=W_; G[g+'d']=W_+d*.185*gr+[0,0,.02]
    if 'gelenk' in sc: G={**{k:[float(x) for x in v] for k,v in sc['gelenk'].items()},**{k:G[k] for k in G if k!='leib'}}
    ke=[list(x.split('>')) for x in sc.get('kette','').split()]
    p=MPuppe(f'/home/claude/figur/aus/{n}2.blend',G); d=f'/home/claude/figur/puppen/{n}.npz'; p.sichern(d); json.dump(dict(kette=ke,glieder=B0,G={k:[float(x) for x in v] for k,v in G.items()},bein=bein),open(d[:-4]+'.json','w')); print('PUPPE',n)
