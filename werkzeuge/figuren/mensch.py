import sys,json,math,os; sys.path.insert(0,'/home/claude/figur')
import bpy, numpy as np, bmesh
from mathutils import Matrix, Vector
from pack import *
BM,BR=pack('base.pack'); TM,TR=pack('targets.pack'); CAT=json.load(open(A+'catalog.json')); TI=TR['idx'].astype(int)
_k=lambda a:(TR[a+'lo'].astype(np.uint16)|(TR[a+'hi'].astype(np.uint16)<<8)).astype(np.int16).astype(np.float32)
TD=np.stack([_k(a) for a in 'xyz'],1)
P0=BR['positions'].reshape(-1,3).astype(np.float64); REG=BR['regions']
FV=BR['faceVerts'].reshape(-1,4).astype(int); FU=BR['faceUVs'].reshape(-1,4).astype(int); UV=BR['uvs'].reshape(-1,2)
B2=lambda p:np.stack([p[:,0],-p[:,2],p[:,1]],1)*.1     # MakeHuman -> Blender, Meter
ZO='/home/claude/figur/a/anny/data/mpfb2/targets/'; _Z={}
def ziel(P,n,w):
    if n not in _Z:
        d=np.loadtxt(gzip.open(ZO+n+'.target.gz','rt'),comments='#',ndmin=2); _Z[n]=(d[:,0].astype(int),d[:,1:4]) if d.size else (np.zeros(0,int),np.zeros((0,3)))
    i,d=_Z[n]; P[i]+=d*w
def form(ge=1.,alter=30,mus=.5,gew=.5,gr=.5,prop=.5,volk={'caucasian':1.},extra={}):
    """ge 0 Frau 1 Mann, alter Jahre, mus/gew/gr/prop 0..1"""
    P=P0.copy(); G={'female':1-ge,'male':ge}
    AL={'child':max(0,1-(alter-11)/14) if alter<25 else 0,'old':max(0,(alter-25)/65) if alter>25 else 0}; AL['young']=1-AL['child']-AL['old']
    drei=lambda v,n:{'min'+n:max(0,1-2*v),'average'+n:1-abs(2*v-1),'max'+n:max(0,2*v-1)}
    for g,a in G.items():
        for y,b in AL.items():
            if a*b<=0: continue
            for e,c in volk.items(): ziel(P,f'macrodetails/{e}-{g}-{y}',a*b*c)
            for m,d in drei(mus,'muscle').items():
                for w,f in drei(gew,'weight').items():
                    q=a*b*d*f
                    if q<=0: continue
                    ziel(P,f'macrodetails/universal-{g}-{y}-{m}-{w}',q)
                    h=2*gr-1
                    if h: ziel(P,f'macrodetails/height/{g}-{y}-{m}-{w}-'+('maxheight' if h>0 else 'minheight'),q*abs(h))
                    r=2*prop-1
                    if r: ziel(P,f'macrodetails/proportions/{g}-{y}-{m}-{w}-'+('idealproportions' if r>0 else 'uncommonproportions'),q*abs(r))
    for n,w in extra.items(): ziel(P,n,w)
    return P
BN=[b['name'] for b in BM['bones']]
def posen(P,pose):
    """pose: Knochen -> (x,y,z) Grad um die Weltachsen im MakeHuman-Raum. Gibt Matrizen je Knochen."""
    J={k:P[v].mean(0) for k,v in BM['joints'].items()}; M={}
    par={b['name']:b['parent'] for b in BM['bones']}; kopf={b['name']:J[b['head']] for b in BM['bones']}
    def mat(n):
        if n in M: return M[n]
        p=par[n]; Mp=mat(p) if p else np.eye(4)
        L=np.eye(4)
        if n in pose:
            if isinstance(pose[n],np.ndarray): R=np.linalg.inv(Mp[:3,:3])@pose[n]   # Drehung in der Welt
            elif len(pose[n])==2: R=np.array(Matrix.Rotation(math.radians(pose[n][1]),3,Vector(pose[n][0])))
            else:
                x,y,z=[math.radians(a) for a in pose[n]]; R=np.array((Matrix.Rotation(y,3,'Y')@Matrix.Rotation(z,3,'Z')@Matrix.Rotation(x,3,'X')))
            L[:3,:3]=R; L[:3,3]=kopf[n]-R@kopf[n]
        M[n]=Mp@L; return M[n]
    return np.stack([mat(n) for n in BN])
W0=np.zeros((len(P0),len(BN)),np.float32)
for i in range(len(P0)): 
    a,b=BR['wOff'][i],BR['wOff'][i+1]; W0[i,BR['wBone'][a:b]]=BR['wVal'][a:b]
W0/=np.maximum(W0.sum(1,keepdims=True),1e-6)
def haut(P,W,M):
    T=np.tensordot(W,M,1); return np.einsum('nij,nj->ni',T[:,:3,:3],P)+T[:,:3,3]
class Teil:
    """Kleidung, Haar, Augen: sitzt auf dem Koerper"""
    def __init__(s,datei,P):
        s.m,r=pack(datei); s.ref=r['refs'].reshape(-1,3).astype(int); s.w=r['weights'].reshape(-1,3)
        sc=np.array([abs(P[a][i]-P[b][i])/l if l else 1 for i,(a,b,l) in enumerate([q or (0,0,0) for q in s.m['scale']])]) if s.m.get('scale') else np.ones(3)
        s.P=np.einsum('ni,nij->nj',s.w,P[s.ref])+r['offsets'].reshape(-1,3)*sc
        s.W=np.einsum('ni,nij->nj',s.w,W0[s.ref]); s.fs=r['faceSizes']; s.fv=r['faceVerts'].astype(int); s.fu=r['faceUVs'].astype(int); s.uv=r['uvs'].reshape(-1,2); s.weg=r.get('deleteVerts',np.zeros(0,int)).astype(int)
def netz(name,V,fs,fv,fu=None,uv=None,glatt=True):
    me=bpy.data.meshes.new(name); me.vertices.add(len(V)); me.vertices.foreach_set('co',V.astype(np.float32).ravel())
    # Dreiecke stehen als Vierecke mit doppelter Ecke im Paket
    st=np.concatenate([[0],np.cumsum(fs)[:-1]]).astype(int)
    me.loops.add(len(fv)); me.loops.foreach_set('vertex_index',fv.astype(np.int32)); me.polygons.add(len(fs)); me.polygons.foreach_set('loop_start',st.astype(np.int32))
    if fu is not None:
        u=me.uv_layers.new(name='UV'); u.data.foreach_set('uv',uv[fu].astype(np.float32).ravel())
    me.update(calc_edges=True); me.validate(); me.polygons.foreach_set('use_smooth',[glatt]*len(me.polygons))
    o=bpy.data.objects.new(name,me); bpy.context.scene.collection.objects.link(o); return o
def koerpernetz(V,weg=()):
    k=np.ones(len(V),bool); k[13380:]=False; k[np.array(list(weg),int)]=False
    f=k[FV].all(1); fv,fu=FV[f],FU[f]
    tri=fv[:,2]==fv[:,3]; fs=np.where(tri,3,4); m=np.ones_like(fv,bool); m[tri,3]=False
    return netz('Koerper',B2(V),fs,fv[m],fu[m],UV)
def neu():
    bpy.ops.wm.read_factory_settings(use_empty=True)

def finger(P,pose,h,beuge=(18,28,22),daumen=14,zeig=1.):
    """Finger kruemmen, Achse aus der Hand selbst"""
    J=lambda n,e:P[BM['joints'][next(b[e] for b in BM['bones'] if b['name']==n)]].mean(0)
    q=J(f'finger5-1.{h}','head')-J(f'finger2-1.{h}','head'); d=J(f'finger3-3.{h}','tail')-J(f'finger3-1.{h}','head'); q/=np.linalg.norm(q); no=np.cross(q,d); dm=J(f'finger1-3.{h}','tail')-J(f'finger2-1.{h}','head'); sg=1 if no@dm>0 else -1; 
    # Drehung um q bewegt d in Richtung q x d
    for f in range(2,6):
        for g in range(1,4): pose[f'finger{f}-{g}.{h}']=(tuple(q),sg*beuge[g-1]*(zeig if f==2 else 1+.12*(f-3)))
    for g in range(2,4): pose[f'finger1-{g}.{h}']=(tuple(q),sg*daumen)
    return pose
