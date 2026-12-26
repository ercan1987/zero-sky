"""Schritt 3: Figur in neutrale Haltung zurueckrechnen, Farben einbrennen, alles als Rohdaten fuer Godot ablegen. python3 d3aus.py m|w"""
import sys,json,os,time; from d3teile import *; import waffen; from scipy.spatial import cKDTree
GG=np.array([[.1,0,0,0],[0,0,-.1,0],[0,.1,0,0],[0,0,0,1.]]); GI=np.linalg.inv(GG); NAMEN=[b['name'] for b in BM['bones']]; I_=NAMEN.index
KOPF=('frisur','bart','kurz','brille','muetze','kapitaen','kopftuch','verbandkopf','augenklappe','impl_windleser','impl_feinmech','impl_taktgefuehl','impl_wache','impl_salzhaut'); ATLAS={'hose','mantel','schuhe','handschuh','schal','flicken','muetze','kapitaen','kopftuch'}; TASCHEN=('Tasche','Taschek')
GRUNDTEILE={'mars','hose','mantel','schuhe','handschuh','haut','zeug','flicken'}
def MB(M): return np.stack([GG@x@GI for x in M])
def lbs(V,ix,w,T): M=np.einsum('nk,nkij->nij',w,T[ix]); return np.einsum('nij,nj->ni',M[:,:3,:3],V)+M[:,:3,3]
def zurueck(V,ix,w,T): M=np.linalg.inv(np.einsum('nk,nkij->nij',w,T[ix])); return np.einsum('nij,nj->ni',M[:,:3,:3],V)+M[:,:3,3],M[:,:3,:3]
def vier(W):
    ix=np.argsort(-W,1)[:,:4]; w=np.take_along_axis(W,ix,1); w=np.round(w/w.sum(1,keepdims=True)*255)/255; w[:,0]+=1-w.sum(1); return ix,w
def cc(V,F,U):
    """Catmull-Clark einmal. F: Liste Ecken, U: Liste UV je Ecke. Gibt Punkte, Vierecke, UV, Anker (3 Grundpunkte, 2 Gewichte)"""
    n=len(V); fp=np.array([V[f].mean(0) for f in F]); ed={}; vf=[[] for _ in range(n)]
    for i,f in enumerate(F):
        for a,b in zip(f,np.roll(f,-1)): ed.setdefault((min(a,b),max(a,b)),[]).append(i)
        for a in f: vf[a].append(i)
    ek={k:j for j,k in enumerate(ed)}; ep=np.zeros((len(ed),3)); ve=[[] for _ in range(n)]; vr=[[] for _ in range(n)]
    for (a,b),fs in ed.items():
        m=(V[a]+V[b])/2; j=ek[a,b]; ep[j]=(V[a]+V[b]+fp[fs[0]]+fp[fs[1]])/4 if len(fs)==2 else m; ve[a].append(m); ve[b].append(m)
        if len(fs)==1: vr[a].append(V[b]); vr[b].append(V[a])
    vp=V.copy()
    for i in range(n):
        if vr[i]: vp[i]=(6*V[i]+vr[i][0]+vr[i][1])/8 if len(vr[i])==2 else V[i]
        elif vf[i]: k=len(vf[i]); vp[i]=(fp[vf[i]].mean(0)+2*np.mean(ve[i],0)+(k-3)*V[i])/k
    P=np.concatenate([vp,ep,fp]); an=np.zeros((len(P),3),int); aw=np.zeros((len(P),2)); an[:n]=np.arange(n)[:,None]
    for (a,b),j in ek.items(): an[n+j]=(a,b,b); aw[n+j]=(.5,0)
    e0=n+len(ed); Q=[];QU=[]
    for i,f in enumerate(F):
        k=len(f); u=np.array(U[i]); an[e0+i]=(f[0],f[k//2],f[k//2]) ; aw[e0+i]=(.5,0); um=u.mean(0)
        for j in range(k): a,b,c=f[j-1],f[j],f[(j+1)%k]; Q.append((b,n+ek[min(b,c),max(b,c)],e0+i,n+ek[min(a,b),max(a,b)])); QU.append((u[j],(u[j]+u[(j+1)%k])/2,um,(u[j]+u[j-1])/2))
    return P,np.array(Q),np.array(QU),an,aw
def polys(maske):
    F=[];U=[]
    for q,u in zip(FV,FU):
        if (q<13380).all() and maske[q].all(): i=[0]+[j for j in(1,2,3) if q[j]!=q[j-1]]; F.append(q[i]); U.append(UV[u[i]])
    return F,U
def hautnetz(L):
    """Kopf, Hals, Haende fein, der Rest grob; verdeckte Haut etwas nach innen"""
    B=L.A[:13380].copy(); me=bpy.data.meshes.new('t'); me.from_pydata(B.tolist(),[],[list(map(int,dict.fromkeys(q))) for q in FV if (q<13380).all()]); me.update(); no=np.zeros(13380*3); me.vertex_normals.foreach_get('vector',no); no=no.reshape(-1,3); w=np.array(sorted(L.weg),int); w=w[w<13380]; B[w]-=no[w]*.006
    r=REG[:13380]; ar=L.A[:13380]; wr=[L.J[f'wrist.{h}____head'] for h in'LR']; el=[L.J[f'lowerarm01.{h}____head'] for h in'LR']; fein=np.isin(r,[0,1])|((ar[:,2]>L.J['neck01____head'][2]-.03)&(abs(ar[:,0])<.11)); teile=[]
    hf=fein[FV%13380].all(1)&(FV<13380).all(1); m=np.zeros(13380,bool); 
    for nr,mf in((1,True),(0,False)):
        F=[];U=[]
        for i in np.where((FV<13380).all(1)&(hf==mf))[0]: q=FV[i]; k=[0]+[j for j in(1,2,3) if q[j]!=q[j-1]]; F.append(q[k]); U.append(UV[FU[i][k]])
        ids=np.unique(np.concatenate(F)); inv=-np.ones(13380,int); inv[ids]=range(len(ids)); F=[inv[f] for f in F]
        if nr: P,Q,QU,an,aw=cc(B[ids],F,U); an=ids[an]; q_=[list(x) for x in Q]; u_=np.concatenate(QU.reshape(-1,1,2))
        else: P=B[ids]; an=np.stack([ids]*3,1); aw=np.zeros((len(ids),2)); q_=[list(map(int,f)) for f in F]; u_=np.concatenate([np.array(x) for x in U])
        W=W0[an[:,0]]*(1-aw.sum(1))[:,None]+W0[an[:,1]]*aw[:,:1]+W0[an[:,2]]*aw[:,1:]; ix,w4=vier(W); po=lbs(P,ix,w4,L.T)
        me=bpy.data.meshes.new('Haut'); me.from_pydata(po.tolist(),[],[list(map(int,q)) for q in q_]); u=me.uv_layers.new(name='UV'); u.data.foreach_set('uv',u_.astype(np.float32).ravel()); me.update(); o=obj('Haut3D',me); glatt(o); o['teil']='haut'; teile.append(dict(o=o,P=P,ix=ix,w=w4,an=an,aw=aw))
    return teile
class Gewichte:
    """Welcher Punkt haengt an welchem Knochen (wie bewegung.Puppe)"""
    def __init__(s,L):
        s.L=L; r=REG[:13380]; KB=L.B[:13380]; s.t=cKDTree(KB); s.W=W0[:13380]; s.g={b:np.array(L.gel(b)) for b in B0}; s.arm=np.isin(r,[4,5,6]); s.ru=np.where(~s.arm)[0]; s.bt=cKDTree(KB[s.ru]); s.br=np.where(np.isin(r,[2,3]))[0]; s.bb=cKDTree(KB[s.br]); s.be=(s.g['upperleg01.L']+s.g['upperleg01.R'])/2; s.hz=s.be[2]; s.kopf=s.g['head']+[0,0,.06]
    def fest(s,b,n): w=np.zeros((n,len(B0)),np.float32); w[:,B0.index(b)]=1; return w
    def mittel(s,ti,di): w=1/(di+2e-3)**2; w/=w.sum(1,keepdims=True); return np.einsum('nk,nkj->nj',w,s.W[ti])
    def armnah(s,p):
        def seg(a,b): d=b-a; t=np.clip((p-a)@d/(d@d),0,1); return np.linalg.norm(p-(a+t[:,None]*d),axis=1)
        return np.min([np.minimum(seg(s.g[f'upperarm01.{h}'],s.g[f'lowerarm01.{h}']),seg(s.g[f'lowerarm01.{h}'],s.g[f'wrist.{h}'])) for h in'LR'],0)
    def naechst(s,p,name):
        di,ii=s.t.query(p,k=6); w=s.mittel(ii,di)
        if name.startswith(VOLL): return w
        an=s.armnah(p); na=an>=.10
        if na.any(): d2,i2=s.bt.query(p[na],k=6); w[na]=s.mittel(s.ru[i2],d2)
        if name.startswith(STOFF+('Flicken','Stich')) :
            a=np.clip((s.hz-p[:,2])/.32,0,1)*.80; l=np.clip((p[:,0]-s.be[0]+.10)/.20,0,1); l=l*l*(3-2*l); q=np.zeros_like(w); q[:,B0.index('root')]=1-a; q[:,B0.index('upperleg01.L')]=a*l; q[:,B0.index('upperleg01.R')]=a*(1-l); u=np.clip((s.hz+.06-p[:,2])/.12,0,1)[:,None]; w=np.where(na[:,None],w*(1-u)+q*u,w)
        return w
    def von(s,o,w):
        n=len(w); st=o.name.split('.')[0]; c=w.mean(0); gr=np.linalg.norm(np.ptp(w,axis=0)); t=o['teil']
        if 'k' in o and o['k'] in B0: return s.fest(o['k'],n)
        if st.startswith(VOLL): return s.naechst(w,st)
        if t=='flicken': # Flicken und Naht wie der Mantel darunter
            return s.naechst(np.tile(c,(1,1)),'Mantel').repeat(n,0) if st=='Stich' else s.naechst(w,'Mantel')
        if t in('impl_wache','impl_taktgefuehl','impl_feinmech') and gr>.05: # Kabel zwischen Kopf und Hals
            a=np.clip((w[:,2]-s.g['head'][2]+.07)/.09,0,1)[:,None]; return s.fest('head',n)*a+s.fest('neck01',n)*(1-a)
        if t.startswith(KOPF) and c[2]>s.g['head'][2]-.05: return s.fest('head',n)
        if np.linalg.norm(c-s.kopf)<.17 and gr<.42 and not st.startswith(STOFF+('Schal',)) or st in('Auge','Braue'): return s.fest('head',n)
        if c[1]>s.g['spine02'][1]+.13 and s.g['root'][2]<c[2]<s.kopf[2] and gr<.75 and not st.startswith(STOFF): return s.fest('spine02',n)
        if gr<.24:
            if s.armnah(c[None])[0]<.12: d,i=s.t.query(c[None],k=12); return s.mittel(i,d).repeat(n,0)
            if c[2]>s.hz-.16: d,i=s.bb.query(c[None],k=12); return s.mittel(s.br[i],d).repeat(n,0)
            d,i=s.bt.query(c[None],k=12); return s.mittel(s.ru[i],d).repeat(n,0)
        return s.naechst(w,st)
def anker(L,p):
    """naechster Punkt auf der Kopfhaut als Dreieck mit Gewichten"""
    if not hasattr(L,'_ank'):
        k=np.isin(REG,[0,1]); f=FV[(FV<13380).all(1)&k[FV%13380].all(1)]; T=np.concatenate([f[:,[0,1,2]],f[:,[0,2,3]]]); T=T[(T[:,1]!=T[:,2])]; L._ank=(T,cKDTree(L.B[T].mean(1)))
    T,t=L._ank; _,i=t.query(p,k=8); A,B_,C=[L.B[T[i][...,j]] for j in range(3)]; e0,e1=B_-A,C-A; q=p[:,None]-A; d00,d01,d11=(e0*e0).sum(-1),(e0*e1).sum(-1),(e1*e1).sum(-1); d20,d21=(q*e0).sum(-1),(q*e1).sum(-1); de=d00*d11-d01*d01+1e-18; u=np.clip((d11*d20-d01*d21)/de,0,1); v=np.clip((d00*d21-d01*d20)/de,0,1); s=np.maximum(u+v,1); u/=s; v/=s; r=np.linalg.norm(q-u[...,None]*e0-v[...,None]*e1,axis=-1); b=r.argmin(1); n=np.arange(len(p)); return T[i[n,b]],np.stack([u[n,b],v[n,b]],1)
def netze(L,gew):
    """alle sichtbaren Teile auswerten: ein Netz je (Teil, Art)"""
    sc=bpy.context.scene
    for o in sc.objects:
        n=o.name.split('.')[0]
        if o.type=='CURVE':
            c=o.data; c.bevel_resolution=0 if n in('Stich','Draht','KKabel','IKabel') else 1; c.resolution_u=2 if n=='Stich' else 4
        elif o.type=='MESH':
            for m in list(o.modifiers):
                if n in('Mantel','Handschuh','Schaft','Zipfel') and m.type=='SOLIDIFY': o.modifiers.remove(m)
                elif n in('Mantel','shoes03','Flicken') and m.type=='SUBSURF': o.modifiers.remove(m)
                elif n=='Schaft' and m.type=='SUBSURF': o.modifiers.remove(m)
    vk={o.name for o in sc.objects if o.type=='MESH'}
    for o in sc.objects:
        if o.type=='MESH' and 4<=len(o.data.vertices)<=60 and not o.modifiers and max(o.dimensions)>.09: m=o.modifiers.new('fein','SUBSURF'); m.subdivision_type='SIMPLE'; m.levels=m.render_levels=2
        if o.type=='MESH' and o.name.startswith('male_worksuit'): m=o.modifiers.new('dz','DECIMATE'); m.ratio=.55
        if o.type=='MESH' and o.name.split('.')[0] in('Wickel','Kverband') and len(o.data.vertices)>40: m=o.modifiers.new('dz','DECIMATE'); m.ratio=.5
    dg=bpy.context.evaluated_depsgraph_get(); G={}
    for o in list(sc.objects):
        if o.type not in('MESH','CURVE') or 'teil' not in o or o['teil'] in('haut','auge','braue','weg','boden'): continue
        e=o.evaluated_get(dg); me=e.to_mesh(); n=len(me.vertices) if me else 0
        if not n: continue
        st=o.name.split('.')[0]; v=np.zeros(n*3,np.float32); me.vertices.foreach_get('co',v); mw=np.array(o.matrix_world); w=v.reshape(-1,3)@mw[:3,:3].T+mw[:3,3]; nl=len(me.loops); fv=np.zeros(nl,np.int32); me.loops.foreach_get('vertex_index',fv); fs=np.zeros(len(me.polygons),np.int32); me.polygons.foreach_get('loop_total',fs); uv=np.zeros((nl,2),np.float32); cn=np.zeros(nl*3,np.float32); me.corner_normals.foreach_get('vector',cn); cn=cn.reshape(-1,3)@np.linalg.inv(mw[:3,:3]); cn/=np.linalg.norm(cn,axis=1,keepdims=True)+1e-9
        if me.uv_layers: me.uv_layers[0].data.foreach_get('uv',uv.ravel()) if False else None; 
        if me.uv_layers: q=np.zeros(nl*2,np.float32); me.uv_layers[0].data.foreach_get('uv',q); uv=q.reshape(-1,2)
        t=o['teil']; art='a' if (t in ATLAS and o.type=='MESH' and st not in('Wickel','Band','Schirm','Abz')) or st in TASCHEN or (t=='mars' and o.type=='MESH' and st not in('MLampe','MSchirm','MArmS')) else 'v'; mt=o.data.materials[0]; W=gew.von(o,w)
        if t.startswith(KOPF): c=w.mean(0); an,aw=anker(L,w if np.linalg.norm(np.ptp(w,axis=0))>.09 else np.tile(c,(n,1)))
        else: an=np.zeros((n,3),int); aw=np.zeros((n,2))
        G.setdefault((t,art),[]).append((w,W,an,aw,fv,fs,uv,cn,mt,t.startswith(KOPF))); e.to_mesh_clear()
    R={}
    for (t,art),X in G.items():
        off=np.cumsum([0]+[len(x[0]) for x in X]); V=np.concatenate([x[0] for x in X]); fv=np.concatenate([x[4]+k for x,k in zip(X,off)]); fs=np.concatenate([x[5] for x in X]); mats=[]; mi=[]
        for x in X:
            if x[8] not in mats: mats.append(x[8])
            mi.append(np.full(len(x[5]),mats.index(x[8]),np.int32))
        me=bpy.data.meshes.new('D3'); me.vertices.add(len(V)); me.vertices.foreach_set('co',V.astype(np.float32).ravel()); me.loops.add(len(fv)); me.loops.foreach_set('vertex_index',fv.astype(np.int32)); me.polygons.add(len(fs)); me.polygons.foreach_set('loop_start',np.concatenate([[0],np.cumsum(fs)[:-1]]).astype(np.int32)); u=me.uv_layers.new(name='UV'); u.data.foreach_set('uv',np.concatenate([x[6] for x in X]).ravel()); me.update(calc_edges=True); me.polygons.foreach_set('use_smooth',[True]*len(fs)); me.polygons.foreach_set('material_index',np.concatenate(mi))
        o=bpy.data.objects.new(f'D3_{t}_{art}',me); sc.collection.objects.link(o); [me.materials.append(m) for m in mats]; ix,w4=vier(np.concatenate([x[1] for x in X])); R[t,art]=dict(o=o,V=V,ix=ix,w=w4,an=np.concatenate([x[2] for x in X]),aw=np.concatenate([x[3] for x in X]),cn=np.concatenate([x[7] for x in X]),kopf=X[0][9])
    return R
def knoten(o,ziel):
    """Materialien auf Leuchten umstellen, damit sich Farbe usw. einbrennen laesst"""
    for m in o.data.materials:
        tr=m.node_tree; em=tr.nodes.get('EMB'); b=next((n for n in tr.nodes if n.type=='BSDF_PRINCIPLED'),None); aus=next(n for n in tr.nodes if n.type=='OUTPUT_MATERIAL')
        if ziel=='normal': tr.links.new(b.outputs[0],aus.inputs[0]); continue
        if em is None: em=tr.nodes.new('ShaderNodeEmission'); em.name='EMB'; kb=tr.nodes.new('ShaderNodeCombineXYZ'); kb.name='KOB'
        kb=tr.nodes['KOB']; tr.links.new(em.outputs[0],aus.inputs[0])
        def ein(k,z):
            i=b.inputs[k]
            for l in list(z.links): tr.links.remove(l)
            if i.links: tr.links.new(i.links[0].from_socket,z)
            else: v=i.default_value; z.default_value=tuple(v) if hasattr(v,'__len__') else v
        if ziel=='farbe':
            if b.inputs['Emission Strength'].default_value>.01: ein('Emission Color',em.inputs[0])
            else: ein('Base Color',em.inputs[0])
        elif ziel=='alpha': ein('Alpha',kb.inputs[0]); ein('Alpha',kb.inputs[1]); ein('Alpha',kb.inputs[2]); tr.links.new(kb.outputs[0],em.inputs[0])
        else:
            ein('Roughness',kb.inputs[0]); ein('Metallic',kb.inputs[1]); ein('Alpha',kb.inputs[2]); tr.links.new(kb.outputs[0],em.inputs[0])
            if b.inputs['Emission Strength'].default_value>.01:
                for l in list(kb.inputs[1].links): tr.links.remove(l)
                kb.inputs[1].default_value=2.0
def waehle(o): bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active=o
def punktbrand(o,name,typ='EMIT'):
    a=o.data.color_attributes.new(name,'FLOAT_COLOR','POINT'); o.data.color_attributes.active_color=a; waehle(o); bpy.ops.object.bake(type=typ); c=np.zeros(len(o.data.vertices)*4,np.float32); o.data.color_attributes[name].data.foreach_get('color',c); return c.reshape(-1,4)[:,:3].copy()
def brand(R,haut,g,AT=2048):
    sc=bpy.context.scene; sc.render.engine='CYCLES'; sc.cycles.device='CPU'; sc.render.threads_mode='FIXED'; sc.render.threads=2; sc.cycles.use_denoising=False; sc.cycles.samples=4; sc.render.bake.target='VERTEX_COLORS'
    if sc.world is None: sc.world=bpy.data.worlds.new('W')
    sc.world.light_settings.distance=.28
    for o in sc.objects: o.hide_render=o.type!='LIGHT' and not o.name.startswith(('D3_','Haut3D'))
    alle=[(k,r) for k,r in R.items()]
    for (t,art),r in alle: knoten(r['o'],'werte'); r['rm']=punktbrand(r['o'],'rm')
    for (t,art),r in alle: 
        if art=='v': knoten(r['o'],'farbe'); r['farbe']=punktbrand(r['o'],'fa')
    sc.cycles.samples=48
    for (t,art),r in alle+[(('haut',i),h) for i,h in enumerate(haut)]:
        for (t2,_),r2 in alle: r2['o'].hide_render=not(t2==t or t2 in GRUNDTEILE)
        r['ao']=punktbrand(r['o'],'ao','AO')[:,0]
    for _,r in alle: r['o'].hide_render=False
    print('Punkte gebrannt',flush=True)
    # Atlas
    A=[r for (t,art),r in alle if art=='a']; bpy.ops.object.select_all(action='DESELECT')
    for r in A: u=r['o'].data.uv_layers.new(name='Bake'); r['o'].data.uv_layers.active=u; r['o'].data.uv_layers['UV'].active_render=True; r['o'].select_set(True)
    bpy.context.view_layer.objects.active=A[0]['o']; bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=math.radians(62),island_margin=.0008,area_weight=.2); bpy.ops.object.mode_set(mode='OBJECT')
    sc.render.bake.target='IMAGE_TEXTURES'; sc.render.bake.margin=6; sc.cycles.samples=4; B_={}
    for ziel in('farbe','alpha','normal'):
        im=bpy.data.images.new('A_'+ziel,AT,AT,float_buffer=False); im.colorspace_settings.name='sRGB' if ziel=='farbe' else 'Non-Color'; sc.render.bake.use_clear=True
        for r in A:
            knoten(r['o'],ziel)
            for m in r['o'].data.materials: n=m.node_tree.nodes.get('ZIEL') or m.node_tree.nodes.new('ShaderNodeTexImage'); n.name='ZIEL'; n.image=im; m.node_tree.nodes.active=n
        for r in A: waehle(r['o']); bpy.ops.object.bake(type='NORMAL' if ziel=='normal' else 'EMIT'); sc.render.bake.use_clear=False
        q=np.zeros(AT*AT*4,np.float32); im.pixels.foreach_get(q); B_[ziel]=q.reshape(AT,AT,4)[::-1]
    return B_
def ecken(r,name='UV'):
    """je Ecke eindeutige Punkte (Ort, Normale, UV) und Dreiecke"""
    me=r['o'].data; me.calc_loop_triangles(); nl=len(me.loops); fv=np.zeros(nl,np.int32); me.loops.foreach_get('vertex_index',fv); uv=np.zeros(nl*2,np.float32); me.uv_layers[name].data.foreach_get('uv',uv); uv=uv.reshape(-1,2); T=np.zeros(len(me.loop_triangles)*3,np.int32); me.loop_triangles.foreach_get('loops',T)
    if 'cn' in r: n=r['cn']
    else: n=np.zeros(nl*3,np.float32); me.corner_normals.foreach_get('vector',n); n=n.reshape(-1,3)
    k=np.concatenate([fv[:,None],np.round(n*12).astype(np.int32),np.round(uv*8192).astype(np.int32)],1); _,e,i=np.unique(k,axis=0,return_index=True,return_inverse=True); i=i.ravel(); return fv[e],n[e],uv[e],i[T].reshape(-1,3)
STAND={'spine03':(5,0,0),'spine02':(7,3,2),'neck01':(8,-5,0),'head':(-9,-9,-5),'clavicle.L':(0,0,-7),'clavicle.R':(0,0,4),'upperleg01.L':(-8,0,0),'upperleg01.R':(6,0,2),'lowerleg01.L':(13,0,0),'lowerleg01.R':(4,0,0)}
def regler(P,frau):
    """Gesichtsformen als Verschiebung je Grundpunkt. name -> (minus, plus)"""
    b=lambda n,w=1.:[(n,w)]; lr=lambda n,w=1.:[('l'.join(n.split('*')),w),('r'.join(n.split('*')),w)]
    S={'kopf_breit':(b('head/head-scale-horiz-decr',.8),b('head/head-scale-horiz-incr',.8)),'kopf_lang':(b('head/head-scale-vert-decr',.8),b('head/head-scale-vert-incr',.7)),'kopf_kantig':(b('head/head-round',.8),b('head/head-square',.8)),'stirn':(b('forehead/forehead-trans-backward',.9),b('forehead/forehead-nubian-incr',.8)),
     'augen_gross':(lr('eyes/*-eye-scale-decr',.7),lr('eyes/*-eye-scale-incr',.9)),'augen_abstand':(lr('eyes/*-eye-trans-in',.8),lr('eyes/*-eye-trans-out',.8)),'augen_schraeg':(lr('eyes/*-eye-corner2-down',.9),lr('eyes/*-eye-corner2-up',.9)),'augen_offen':(lr('eyes/*-eye-height2-decr',.9),lr('eyes/*-eye-height2-incr',.7)),'saecke':(lr('eyes/*-eye-bag-decr',.9),lr('eyes/*-eye-bag-incr',.9)),
     'brauen_hoch':(b('eyebrows/eyebrows-trans-down',1),b('eyebrows/eyebrows-trans-up',1)),'brauen_winkel':(b('eyebrows/eyebrows-angle-down',1),b('eyebrows/eyebrows-angle-up',1)),
     'nase_breit':(b('nose/nose-scale-horiz-decr',.9),b('nose/nose-scale-horiz-incr',.9)),'nase_lang':(b('nose/nose-scale-vert-decr',.8),b('nose/nose-scale-vert-incr',.9)),'nase_hoecker':(b('nose/nose-hump-decr',.9)+b('nose/nose-curve-concave',.5),b('nose/nose-hump-incr',1)),'nase_spitze':(b('nose/nose-point-down',1),b('nose/nose-point-up',1)),'nase_fluegel':(b('nose/nose-nostrils-width-decr',1),b('nose/nose-nostrils-width-incr',.8)+b('nose/nose-flaring-incr',.6)),'nase_schief':(b('nose/nose-trans-in',1.2),b('nose/nose-trans-out',1.2)),
     'mund_breit':(b('mouth/mouth-scale-horiz-decr',.8),b('mouth/mouth-scale-horiz-incr',.8)),'lippe_oben':(b('mouth/mouth-upperlip-volume-decr',.9),b('mouth/mouth-upperlip-volume-incr',.9)+b('mouth/mouth-upperlip-height-incr',.5)),'lippe_unten':(b('mouth/mouth-lowerlip-volume-decr',.9),b('mouth/mouth-lowerlip-volume-incr',.9)+b('mouth/mouth-lowerlip-height-incr',.5)),'mund_winkel':(b('mouth/mouth-angles-down',1),b('mouth/mouth-angles-up',1)),
     'kinn_breit':(b('chin/chin-width-decr',.9),b('chin/chin-width-incr',.9)),'kinn_lang':(b('chin/chin-height-decr',.9),b('chin/chin-height-incr',.9)),'kinn_vor':(b('chin/chin-prominent-decr',1),b('chin/chin-prominent-incr',1)),'kiefer':(b('chin/chin-bones-decr',1),b('chin/chin-bones-incr',1)),
     'wangenknochen':(lr('cheek/*-cheek-bones-decr',1),lr('cheek/*-cheek-bones-incr',.9)),'wangen_voll':(lr('cheek/*-cheek-volume-decr',.7),lr('cheek/*-cheek-volume-incr',1)),'ohren_gross':(lr('ears/*-ear-scale-decr',.8),lr('ears/*-ear-scale-incr',.9)),'ohren_ab':(lr('ears/*-ear-wing-decr',1),lr('ears/*-ear-wing-incr',1))}
    r={}
    for n,(a,p) in S.items():
        for vz,z in(('-',a),('+',p)):
            q=np.zeros_like(P)
            for t,w in z: ziel(q,t,w)
            r[n+vz]=q
    f=lambda **k:form(**{**dict(ge=0. if frau else 1.,alter=41,mus=.45 if frau else .42,gew=.13 if frau else .16,gr=.60 if frau else .55,prop=.5),**k}); g0=f(); kp=np.isin(REG,[0,1]); zk=P[BM['joints']['neck01____head']].mean(0)[1]; k_=np.clip((P[:,1]-zk+.3)/.9,0,1)[:,None]*np.clip((2.2-abs(P[:,0]))/.6,0,1)[:,None]
    # Schaedel an derselben Stelle halten: mittlere Verschiebung am Kopfgelenk abziehen
    def kopf(q): d=q-g0; h=d[BM['joints']['head____head']].mean(0); return (d-h)*k_
    r['alter-']=kopf(f(alter=22)); r['alter+']=kopf(f(alter=74)); r['afrika+']=kopf(f(volk={'african':1.})); r['asien+']=kopf(f(volk={'asian':1.}))
    d=f(gew=.60)-g0; r['statur+']=d; return r
MARS=__name__=='__main__' and len(sys.argv)>2 and sys.argv[2]=='mars'   # python3 d3aus.py m mars: nur der Anzug, eigener Atlas
if __name__=='__main__':
    g=sys.argv[1]; t0=time.time(); L=laden(g,f'/home/claude/figur/d3/{g}{3 if MARS else 2}.blend'); L.T=MB(L.M); gew=Gewichte(L); aus=f'/home/claude/figur/d3/aus_{g}'+('_mars' if MARS else ''); os.makedirs(aus,exist_ok=True)
    haut=hautnetz(L)
    for o in list(bpy.context.scene.objects):
        if o.name.startswith('Koerper'): bpy.data.objects.remove(o)
    # Waffen: je Waffe eigene Handhaltung
    P=L.P; posen_={'haken':L.pose}; H_={}
    for w in() if MARS else('stange','axt','nadler','harpune','pistole'):
        po=dict(STAND); hw=waffen.halten(P,po,w); Lw=Leib(P,po); vor={o.name for o in bpy.context.scene.objects}; waffen.bauen(Lw,w,hw); H_[w]=[float(x) for x in Lw.mund]; posen_[w]=po; Tw=MB(Lw.M)[I_('wrist.R')]; U=Matrix((L.T[I_('wrist.R')]@np.linalg.inv(Tw)).tolist())
        bpy.context.view_layer.update()
        for o in bpy.context.scene.objects:
            if o.name not in vor and o.type in('MESH','CURVE'): o.matrix_world=U@o.matrix_world; o['teil']='waffe_'+w; o['k']='wrist.R'
        bpy.context.view_layer.update()
    for o in bpy.context.scene.objects:
        if o.get('teil')=='haken': o['teil']='waffe_haken'; o['k']='wrist.R'
    if MARS:
        for o in list(bpy.context.scene.objects):
            if o.get('teil') not in('mars','haut') and o.type in('MESH','CURVE','CURVES') and not o.name.startswith('Haut3D'): bpy.data.objects.remove(o)
    R=netze(L,gew); print('Netze',{f'{a}/{b}':len(r['V']) for (a,b),r in R.items()},'%.0fs'%(time.time()-t0),flush=True)
    B_=brand(R,haut,g); print('gebrannt %.0fs'%(time.time()-t0),flush=True)
    import cv2; al=(B_['alpha'][...,0]>.5); f=(np.clip(B_['farbe'][...,:3],0,1)*255+.5).astype(np.uint8); cv2.imwrite(aus+'/atlas.png',np.dstack([f[...,::-1],al.astype(np.uint8)*255])); cv2.imwrite(aus+'/normal.png',(np.clip(B_['normal'][...,:3],0,1)*255+.5).astype(np.uint8)[...,::-1])
    RG=regler(P,g=='w'); B2v=lambda d:np.stack([d[:,0],-d[:,2],d[:,1]],1)*.1
    dick=B2v(RG['statur+'])[:13380]; tk=cKDTree(L.B[:13380]); arm=np.isin(REG[:13380],[4,5,6]); ru=np.where(~arm)[0]; tr=cKDTree(L.B[ru])
    def zunahme(V,ix):
        d,i=tk.query(V,k=20); a=dick[i]; an=gew.armnah(V)<.11; d2,i2=tr.query(V,k=20); a2=dick[ru[i2]]; w=np.exp(-(d/(d[:,:1]+.03))**2); w2=np.exp(-(d2/(d2[:,:1]+.03))**2); return np.where(an[:,None],(a*w[...,None]).sum(1)/w.sum(1)[:,None],(a2*w2[...,None]).sum(1)/w2.sum(1)[:,None])
    lin=lambda c:np.where(c<=.0031308,c*12.92,1.055*np.clip(c,1e-9,None)**(1/2.4)-.055).clip(0,1); inh={}
    def ablegen(name,x):
        np.savez(f'{aus}/{name}.npz',**x); inh[name]=dict(punkte=len(x['P']),dreiecke=len(x['T']))
    for (t,art),r in R.items():
        i,n,uv,T=ecken(r,'Bake' if art=='a' else 'UV'); v0,Mi=zurueck(r['V'][i],r['ix'][i],r['w'][i],L.T); n0=np.einsum('nij,nj->ni',Mi,n); n0/=np.linalg.norm(n0,axis=1,keepdims=True)+1e-9
        ablegen(f'{t}_{art}',dict(P=v0,N=n0,UV=uv if art=='a' else np.zeros((len(i),2)),T=T,ix=r['ix'][i],w=r['w'][i],an=r['an'][i] if r['kopf'] else np.full((len(i),3),-1),aw=r['aw'][i],C=lin(r['farbe'][i]) if art=='v' else np.ones((len(i),3)),ao=r['ao'][i],rm=r['rm'][i],D=np.zeros((len(i),3)) if t.startswith(KOPF+('waffe',)) else zunahme(r['V'][i],r['ix'][i])))
    if MARS: json.dump(inh,open(aus+'/inhalt.json','w')); print(inh,'FERTIG %.0fs'%(time.time()-t0)); sys.exit()
    for j,r in enumerate(haut):
        i,n,uv,T=ecken(r); M=np.linalg.inv(np.einsum('nk,nkij->nij',r['w'][i],L.T[r['ix'][i]]))[:,:3,:3]; n0=np.einsum('nij,nj->ni',M,n); n0/=np.linalg.norm(n0,axis=1,keepdims=True); an,aw=r['an'][i],r['aw'][i]; D=dick[an[:,0]]*(1-aw.sum(1))[:,None]+dick[an[:,1]]*aw[:,:1]+dick[an[:,2]]*aw[:,1:]
        ablegen(f'haut_{j}',dict(P=r['P'][i],N=n0,UV=uv,T=T,ix=r['ix'][i],w=r['w'][i],an=an,aw=aw,C=np.ones((len(i),3)),ao=r['ao'][i],rm=np.tile([.5,0,1],(len(i),1)),D=D))
    # Augen und Brauen aus den Paketen, sie bringen ihre Grundpunkte selbst mit
    for name,datei in(('auge','proxies/eyes_high-poly.pack'),)+tuple((f'braue{q}',next(x for x in CAT['eyebrows'] if x['id']==f'eyebrow{nr:03}')['file']) for q,nr in enumerate((12,4,9,1))):
        t=Teil(datei,P); V=B2(haut_:=t.P); o=netz(name,V,t.fs,t.fv,t.fu,t.uv); o['teil']='x'; r=dict(o=o); i,n,uv,T=ecken(r); s_=t.w[i].sum(1); an=t.ref[i]; aw=t.w[i][:,1:]
        if name=='auge': # jedes Auge bewegt sich als Ganzes
            for s in(V[i][:,0]>0,V[i][:,0]<=0): c=np.unique(t.ref[i][s]); mi=c[np.argmin(np.linalg.norm(P[c]-P[c].mean(0),axis=1))]; an[s]=c[np.linspace(0,len(c)-1,3).astype(int)]; aw[s]=1/3
        ablegen(name,dict(P=V[i],N=n,UV=uv,T=T,ix=np.tile([I_('head'),0,0,0],(len(i),1)),w=np.tile([1.,0,0,0],(len(i),1)),an=an,aw=aw,C=np.ones((len(i),3)),ao=np.ones(len(i)),rm=np.tile([.15 if name=='auge' else .7,0,1],(len(i),1)),D=np.zeros((len(i),3))))
    # Haare als Straehnen, relativ zum Kopfgelenk in neutraler Haltung
    kg=np.array(L.J['head____head']); Hi=np.linalg.inv(L.T[I_('head')]); rg=np.random.default_rng(3); HA={}
    for o in bpy.context.scene.objects:
        if o.type!='CURVES' or 'teil' not in o: continue
        a=o.data.attributes['position'].data; p=np.zeros(len(a)*3,np.float32); a.foreach_get('vector',p); ns=len(o.data.curves); p=p.reshape(ns,-1,3); ra=np.zeros(len(a),np.float32); o.data.attributes['radius'].data.foreach_get('value',ra); h=list(o.data.materials[0].get('haar',(.05,.04,.03,.1,.35))); t=o['teil']; mx=5200 if t!='kurz' else 7000; ks=6
        if o.name.startswith('Fransen'): HA.setdefault('fransen',[]).append(p); continue
        s_=rg.permutation(ns)[:mx]; k=p.shape[1]; u=np.linspace(0,k-1,ks); i0=np.floor(u).astype(int).clip(0,k-2); fr=(u-i0)[None,:,None]; q=p[s_][:,i0]*(1-fr)+p[s_][:,i0+1]*fr; an,aw=anker(L,q[:,0]); q0=(q@Hi[:3,:3].T+Hi[:3,3])-kg
        HA.setdefault(t,[]).append(dict(P=q0,an=an,aw=aw,r=np.full(len(s_),ra.mean()*math.sqrt(ns/len(s_))),grau=rg.random(len(s_))<h[3],streu=rg.uniform(-1,1,len(s_))*h[4],hoch=(L.A[an[:,0]][:,2]-kg[2])))
    fr=HA.pop('fransen',[])
    if fr: # Fransen am Mantel: schmale Baender mit fester Lage
        p=np.concatenate([x[:,::1] for x in fr]); p=p[rg.permutation(len(p))[:900]]; u=np.linspace(0,p.shape[1]-1,4).astype(int); p=p[:,u]; ns=len(p); q=rg.random(ns)*6.28; sd=np.stack([np.cos(q),np.sin(q),q*0],1)[:,None]*.0011; V=np.stack([p-sd,p+sd],2).reshape(-1,3); W=gew.naechst(p[:,0],'Mantel').repeat(8,0); ix,w4=vier(W); v0,_=zurueck(V,ix,w4,L.T); b=np.arange(ns)[:,None,None]*8+np.arange(3)[None,:,None]*2; T=np.concatenate([b+np.array([0,1,3]),b+np.array([0,3,2])],2).reshape(-1,3); N=np.tile([0,-1.,.2],(len(V),1)); c=lin(np.array([.33,.25,.16]))*rg.uniform(.5,1.1,(ns,1)).repeat(8,0)
        ablegen('fransen_v',dict(P=v0,N=N/np.linalg.norm(N[0]),UV=np.zeros((len(V),2)),T=T,ix=ix,w=w4,an=np.full((len(V),3),-1),aw=np.zeros((len(V),2)),C=c,ao=np.full(len(V),.75),rm=np.tile([.9,0,1],(len(V),1)),D=zunahme(V,ix)))
    for t,X in HA.items(): np.savez(f'{aus}/haar_{t}.npz',**{k:np.concatenate([x[k] for x in X]) for k in X[0]}); inh['haar_'+t]=dict(straehnen=sum(len(x['P']) for x in X))
    # Regler: Verschiebung und Normalenaenderung je Grundpunkt
    f_=[list(map(int,dict.fromkeys(q))) for q in FV if (q<13380).all()]; tri=np.array([(q[0],q[j],q[j+1]) for q in f_ for j in range(1,len(q)-1)])
    def nor(V): n=np.zeros_like(V[:13380]); c=np.cross(V[tri[:,1]]-V[tri[:,0]],V[tri[:,2]]-V[tri[:,0]]); [np.add.at(n,tri[:,j],c) for j in range(3)]; return n/(np.linalg.norm(n,axis=1,keepdims=True)+1e-12)
    n0=nor(L.A); rr={}
    for k,q in RG.items():
        if k=='statur+': continue
        d=B2v(q); dn=np.zeros_like(d); dn[:13380]=nor(L.A+d)-n0; m=(abs(d).max(1)>2e-5)|(abs(dn).max(1)>.01); m&=(L.A[:,2]>kg[2]-.16); rr[k+'|i']=np.where(m)[0].astype(np.int32); rr[k+'|d']=d[m].astype(np.float32); rr[k+'|n']=dn[m].astype(np.float32)
    np.savez(aus+'/regler.npz',**rr)
    # Bewegungen: fertige Matrizen je Bild
    import spiel; from saetze import S
    BW={}
    for w,po in posen_.items():
        Lw=Leib(P,po); p=spiel.Puppe.__new__(spiel.Puppe); p.G={b:np.array(Lw.gel(b)) for b in B0}; p.bk=(p.G['upperleg01.L']+p.G['upperleg01.R'])/2; p.boden=float(Lw.B[:13380,2].min()); p.po={k:[float(x) for x in np.ravel(v)] for k,v in po.items() if not isinstance(v,np.ndarray) and len(v)==3}; lb,lw=Lw.B[:13380:7],W0[:13380:7]; TT=MB(Lw.M); st=next(s for n,(q,s) in S.items() if q=='strippe_'+w); mund=np.append(H_.get(w,[0,0,0]),1.); A=[];K_=[]; 
        for a,fr_,D,k in spiel.folge(p,st):
            bl=k.pop('blitz',False); heb=k.pop('heb',0.); mi=k.pop('mitte',None); T=p.matrizen(D,**k); M=np.tensordot(lw,T,1); q=np.einsum('nij,nj->ni',M[:,:3,:3],lb)+M[:,:3,3]; T=T.copy(); T[:,2,3]+=-q[:,2].min()+heb
            if mi is not None: c=(q.min(0)+q.max(0))/2; T[:,0,3]-=(c[0]-p.bk[0])*mi; T[:,1,3]-=(c[1]-p.bk[1])*mi
            T[:,0,3]-=p.bk[0]*0; A.append(np.einsum('nij,njk->nik',T,TT)[:,:3]); K_.append([a,fr_,int(bl)]); 
            if bl: BW[w+'|mund']=(T[I_('wrist.R')]@mund)[:3]
        BW[w]=np.stack(A).astype(np.float32); BW[w+'|bild']=np.array(K_); BW[w+'|farbe']=np.array(st.get('blitzfarbe',(1,.8,.5)))
    np.savez(aus+'/bewegung.npz',**BW); json.dump(dict(knochen=NAMEN,kopf=kg.tolist(),teile=inh,boden=float(L.B[:13380,2].min())),open(aus+'/inhalt.json','w')); print(inh); print('FERTIG %.0fs'%(time.time()-t0))
