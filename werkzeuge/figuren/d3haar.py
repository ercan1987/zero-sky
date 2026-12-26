"""Gepflegte Frisuren aus Tiefhall nachtraeglich an die Spielfigur. python3 d3haar.py m|w [bild]  -> d3/aus_<g>/haar_frisur8..10.npz"""
import sys; from d3teile import *; import d3aus as X; from szene import *; import cv2
g=sys.argv[1]; L=laden(g,f'/home/claude/figur/d3/{g}2.blend'); L.T=X.MB(L.M); kj=L.J['head____head']; k=L.gel('head'); R=L.dreh('head')
def kappe(p,t=.098,f=.45,u=-.03): return p[2]>kj[2]+t+.006*noise.noise(Vector(p)*45)-f*max(0,p[1]-kj[1]+.03) and p[2]>kj[2]+u and not(abs(p[0])>.060 and p[1]<kj[1]+.030 and p[2]<kj[2]+.080)
hm=lambda n:K.strang(n,'#6a6a6a',.85,grau=.08,streu=.30)
KO=np.array(kj); CE=KO+np.array([0,.012,.055]); ks=6
from mathutils.bvhtree import BVHTree
f_=[list(map(int,dict.fromkeys(q))) for q in FV if (q<13380).all() and REG[q[0]] in(0,1)]; SCH=BVHTree.FromPolygons([tuple(p) for p in L.A[:13380]],f_)
def flaeche_r(p):
    d=(p-CE); r=np.linalg.norm(d); d/=r; h=SCH.ray_cast(Vector(CE+d*.3),Vector(-d),.3)[0]; return d,r,(np.linalg.norm(np.array(h)-CE) if h else .07)
def legen(name,n,maske,laenge,fluss,hub,mat,dicke,haengt=-9.,streu=.10,wirbel=.0):
    """Gekaemmtes Haar: jede Straehne laeuft auf der Kopfhaut in Richtung fluss(p) und faellt unter der Hoehe haengt frei"""
    F=np.array([q for q in FV if (q<13380).all() and maske(L.A[q].mean(0))]); A_=L.A; a,b_,c,d=[A_[F[:,i]] for i in range(4)]; fl=np.linalg.norm(np.cross(b_-a,c-a),axis=1)+1e-12; w=rng.choice(len(F),n,p=fl/fl.sum()); u,v=rng.random((2,n,1)); P0=(a[w]*(1-u)+b_[w]*u)*(1-v)+(d[w]*(1-u)+c[w]*u)*v; seg=13; P=np.zeros((n,seg,3))
    for i in range(n):
        p=P0[i].copy(); P[i,0]=p; l=laenge(p-KO)*(1+rng.normal(0,.07)); st=rng.normal(0,streu,3); h_=hub*(1+rng.normal(0,.35)); q0=p-KO
        for j in range(1,seg):
            t=j/(seg-1); q=p-KO; di=np.array(fluss(q,q0,t),float)+st; nr,r,rs=flaeche_r(p); frei=q[2]<haengt
            if frei: di=di*.12+np.array([0,0,-1.])
            else: di-=nr*(di@nr)
            p=p+di/np.linalg.norm(di)*l/(seg-1); nr,r,rs=flaeche_r(p); soll=rs+.0015+h_*math.sin(math.pi*min(1,t*1.15+.05))**.7
            if (not frei) or r<soll: p=CE+nr*(soll if not frei else max(r,soll))
            P[i,j]=p+wirbel*np.sin(np.array([1,2,3])*i+t*9)
    M=L.T[X.I_('head')]; Q=P@M[:3,:3].T+M[:3,3]; h=bpy.data.hair_curves.new(name); h.add_curves([seg]*n); h.attributes['position'].data.foreach_set('vector',Q.astype(np.float32).ravel()); ra=h.attributes.get('radius') or h.attributes.new('radius','FLOAT','POINT'); ra.data.foreach_set('value',np.tile(np.linspace(1,.4,seg)*dicke,n).astype(np.float32)); o=obj(name,h); h.materials.append(mat); return o
SX=.028; sg=lambda x:1 if x>0 else -1; N_=7000 if len(sys.argv)<3 else 5200
top=lambda q:float(np.clip((q[2]-.075)/.05,0,1))
with teil('frisur8'): legen('Scheitel',N_,lambda p:kappe(p,.092),lambda q:.022+(.062 if q[0]<SX else .030)*top(q),lambda q,q0,t:(-1 if q0[0]<SX else 1,.45-.9*np.clip(-q0[1]-.05,0,.05)/.05*(1-t),-.35 if q[2]<.10 else 0),.013,hm('H8'),.00024)
with teil('frisur9'): legen('Gekaemmt',N_,lambda p:kappe(p,.095),lambda q:.026+.055*top(q),lambda q,q0,t:(q0[0]*2,1,.25*(1-t) if q0[1]<-.05 else -.35),.012,hm('H9'),.00024)
with teil('frisur10'): legen('Bob',N_,lambda p:kappe(p,.090),lambda q:.150+.075*top(q),lambda q,q0,t:(1.1*sg(q0[0]-.012) if q0[1]<.035 else q0[0]*9,.50 if q0[1]<.02 else 1.1,-.25),.012,hm('H10'),.00026,haengt=.045,streu=.07)
if len(sys.argv)>2:
    welt('#7d909c',.6); flaeche((-1.6,-3,2.2),(0,0,.4),1.4,200,'#ffeeda'); flaeche((2.2,1.2,1.5),(0,0,.5),1.0,110,'#9fd6e6'); c=k+Z(0,0,.04); out=[]
    for f in('frisur8','frisur9','frisur10'):
        for o in bpy.context.scene.objects:
            if 'teil' in o: o.hide_render=o['teil'] not in(f,'haut','auge','braue','kurz' if f!='frisur10' else 'x')
            if o['teil']==f if 'teil' in o else 0:
                m=o.data.materials[0]; n=next((n for n in m.node_tree.nodes if n.type=='BSDF_HAIR_PRINCIPLED'),None)
        for v in((.35,-1.25,.1),(1.2,-.45,.1),(-1.0,-.8,.15),(.5,1.2,.2)): kamera(c+Z(*v),c,70); male('/tmp/h.png',360,400,10); out.append(cv2.imread('/tmp/h.png'))
    cv2.imwrite(f'/tmp/haar_{g}.jpg',np.vstack([np.hstack(out[i:i+4]) for i in(0,4,8)])); sys.exit()
kg=np.array(kj); Hi=np.linalg.inv(L.T[X.I_('head')]); rg=np.random.default_rng(3); aus=f'/home/claude/figur/d3/aus_{g}'; ks=6
for o in bpy.context.scene.objects:
    if o.type!='CURVES' or o.get('teil') not in('frisur8','frisur9','frisur10'): continue
    a=o.data.attributes['position'].data; p=np.zeros(len(a)*3,np.float32); a.foreach_get('vector',p); ns=len(o.data.curves); p=p.reshape(ns,-1,3)[:,:]; ra=np.zeros(len(a),np.float32); o.data.attributes['radius'].data.foreach_get('value',ra); h=list(o.data.materials[0]['haar'])
    s_=rg.permutation(ns)[:5200]; kk=p.shape[1]; u=np.linspace(0,kk-1,ks); i0=np.floor(u).astype(int).clip(0,kk-2); fr=(u-i0)[None,:,None]; q=p[s_][:,i0]*(1-fr)+p[s_][:,i0+1]*fr; an,aw=X.anker(L,q[:,0]); q0=(q@Hi[:3,:3].T+Hi[:3,3])-kg
    np.savez(f"{aus}/haar_{o['teil']}.npz",P=q0,an=an,aw=aw,r=np.full(len(s_),ra.mean()*math.sqrt(ns/len(s_))),grau=rg.random(len(s_))<h[3],streu=rg.uniform(-1,1,len(s_))*h[4],hoch=(L.A[an[:,0]][:,2]-kg[2])); print(o['teil'],len(s_))
