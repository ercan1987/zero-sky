"""Schritt 4: Hautbilder verkleinern und Ebenen fuer Dreck, Schorf, Brandwunden, Narben im UV-Raum rechnen"""
import sys; from mensch import *; import cv2,pickle
Z_='/home/claude/nach-der-ebbe/strippe3d/'; os.makedirs(Z_,exist_ok=True); N=1024
def gitter(P,maske):
    X=np.zeros((N,N,3),np.float32); D=np.zeros((N,N),bool); r=np.zeros((N,N),np.uint8)
    for q,u in zip(FV,FU):
        if (q>=13380).any(): continue
        uv=UV[u]*[N,-N]+[0,N]; 
        for t in((0,1,2),(0,2,3)):
            a,b,c=uv[list(t)]; pa,pb,pc=P[q[list(t)]]; d=(b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0])
            if abs(d)<1e-9: continue
            x0,y0=np.floor(np.min([a,b,c],0)).astype(int)-1; x1,y1=np.ceil(np.max([a,b,c],0)).astype(int)+1; x0,y0=max(x0,0),max(y0,0); x1,y1=min(x1,N-1),min(y1,N-1); y,x=np.mgrid[y0:y1+1,x0:x1+1]; px,py=x+.5-a[0],y+.5-a[1]; s=(px*(c[1]-a[1])-py*(c[0]-a[0]))/d; o=((b[0]-a[0])*py-(b[1]-a[1])*px)/d; k=(s>=-.15)&(o>=-.15)&(s+o<=1.15)&~D[y0:y1+1,x0:x1+1]; i=(s>=0)&(o>=0)&(s+o<=1); k|=i
            X[y0:y1+1,x0:x1+1][k]=(pa+(pb-pa)*s[...,None]+(pc-pa)*o[...,None])[k]; D[y0:y1+1,x0:x1+1]|=i; r[y0:y1+1,x0:x1+1][k]=REG[q[0]]
    return X,D,r
rg=np.random.default_rng(5); TAB=rg.random((64,64,64)).astype(np.float32)
def rausch(X,sk,oct=5,rau=.6):
    s=0;a=1;n=0
    for o in range(oct):
        p=X*sk*2**o+o*7.3; i=np.floor(p).astype(int); f=p-i; f=f*f*(3-2*f); v=0
        for c in range(8): d=np.array([c&1,c>>1&1,c>>2]); j=(i+d)&63; v=v+TAB[j[...,0],j[...,1],j[...,2]]*np.prod(np.where(d,f,1-f),-1)
        s=s+a*v; n+=a; a*=rau
    return (s/n-.5)*1.9+.5
ra=lambda v,a,b:np.clip((v-a)/(b-a),0,1)
def zellen(X,sk):
    p=X*sk; i=np.floor(p).astype(int); d1=np.full(X.shape[:-1],9.); d2=d1.copy()
    for c in np.ndindex(3,3,3):
        j=i+np.array(c)-1; h=np.stack([TAB[(j[...,0]+k*11)&63,(j[...,1]+k*23)&63,(j[...,2]+k*5)&63] for k in range(3)],-1); q=np.linalg.norm(j+h-p,axis=-1); d2=np.minimum(d2,np.maximum(q,d1)); d1=np.minimum(d1,q)
    return d1,d2-d1
def linie(X,pts,breit,zack=.0016):
    """Narbe: Abstand zum Linienzug, etwas unruhig"""
    W=X+(np.stack([rausch(X+k*3.1,60,3) for k in range(3)],-1)-.5)*zack*4; d=np.full(X.shape[:-1],9.); 
    for a,b in zip(pts[:-1],pts[1:]): a,b=np.array(a),np.array(b); q=b-a; t=np.clip((W-a)@q/(q@q),0,1); d=np.minimum(d,np.linalg.norm(W-(a+t[...,None]*q),axis=-1))
    return np.clip(1-d/breit,0,1)
for g in sys.argv[1:] or 'mw':
    d=pickle.load(open(f'd3/{g}.pkl','rb')); P=d['P']; A_=B2(P); J=lambda k:A_[BM['joints'][k+'____head']].mean(0); k0=J('head'); X,D,r=gitter(A_,None); H=X-k0; ko=r==0
    ko&=np.linalg.norm(H-[0,0,.05],axis=-1)<.2; hals=(H[...,2]<0)&(H[...,2]>-.14)&(np.hypot(H[...,0],H[...,1])<.12); ges=ko|hals; haende=np.zeros_like(ko); arm=np.zeros_like(ko)
    for h in'LR': e,w=J(f'lowerarm01.{h}'),J(f'wrist.{h}'); haende|=np.linalg.norm(X-w,axis=-1)<.24; arm|=(np.linalg.norm(X-(e+w)/2,axis=-1)<.18)
    vf=D&ko&(H[...,1]<-.01); Hv=H[vf]
    def auf(x,z,vorn=True): k=(abs(Hv[:,0]-x)<.004)&(abs(Hv[:,2]-z)<.004); return (x,Hv[k,1].min() if k.any() else -.08,z)
    def zug(*q): q=np.array(q); t=np.linspace(0,len(q)-1,len(q)*5); x,z=[np.interp(t,range(len(q)),q[:,i]) for i in(0,1)]; return [auf(a,b+dz) for a,b in zip(x,z)]
    ea=J('eye.L')-k0; dz=ea[2]-.056; print('Auge',ea)
    F=lambda p,r_,z,sk=22:1-(np.linalg.norm(H-np.array(p),axis=-1)/r_+(rausch(X,sk,5)-.5)*2*z)
    dreck=np.maximum(ra(rausch(X,11,7,.75),.58,.76)*.9,ra(rausch(X+9,38,4),.60,.74)*.6); rot=ra(rausch(X+4,6,5,.65),.52,.78); c1,_=zellen(X+rausch(X,30,3)[...,None]*.012,34); schorf=(1-ra(c1+(rausch(X+2,70,4,.75)-.5)*.75,.13,.24))*ra(rausch(X+6,8,3),.50,.56)
    _,kz=zellen(X+np.stack([rausch(X+k,60,4) for k in range(3)],-1)*.018,46); netz=.62+.38*(1-ra(kz,0,.18)); fl=.75+.25*rausch(X+1,50,4)
    sy=lambda x,y,z:(x,y,z); aug=np.array([.031,-.09,.056]) if g=='m' else np.array([.030,-.088,.055])
    brand1=ra(F((-.062,-.05,.035),.056,.55),0,.12)*netz*fl*ges; brand2=ra(np.maximum(F((.060,-.01,-.045),.062,.5),F((.040,-.05,-.085),.05,.5)),0,.12)*netz*fl*ges
    e,w=J('lowerarm01.R'),J('wrist.R'); q=X-(e*.55+w*.45); brand2=np.maximum(brand2,ra(1-(np.linalg.norm(q,axis=-1)/.075+(rausch(X,22,5)-.5)*1.1),0,.12)*netz*fl)
    russ=np.max([ra(F(auf(0,.088),.05,.35),0,.6)]+[ra(F(auf(s*ea[0],ea[2]+.002),.027,.35),0,.6) for s in(-1,1)],0)*ges
    v=lambda x,z:(x,-.085+.55*abs(x)**1.5,z)
    Li=lambda b,*q:linie(H,zug(*q),b); vo=H[...,1]<-.02
    n1=np.maximum(Li(.0042,(.037,.100),(.034,.074)),Li(.0044,(.030,.040),(.036,.018),(.045,-.006)))
    n2=np.maximum(Li(.0038,(.013,.030),(.017,.014),(.021,.0),(.021,-.018),(.027,-.040)),Li(.0028,(.004,-.026),(.024,-.033)))
    n3=np.maximum.reduce([Li(.0034,(-.013,.050),(.013,.044)),Li(.0042,(-.058,.030),(-.036,.008)),Li(.0034,(-.056,.014),(-.040,.026)),Li(.0038,(-.008,.122),(-.028,.106),(-.044,.090))])
    n1,n2,n3=[a*ges*vo for a in(n1,n2,n3)]
    s8=lambda *c:(np.clip(np.stack(c,-1),0,1)*255+.5).astype(np.uint8)[...,::-1]
    def rand(im): # Raender ueber die Inselgrenze ziehen
        m=(~D).astype(np.uint8); k=cv2.dilate(D.astype(np.uint8),np.ones((9,9)))&m; b=cv2.blur(im.astype(np.float32)*D[...,None],(9,9)); n=cv2.blur(D.astype(np.float32),(9,9)); o=im.copy(); o[k>0]=(b/np.maximum(n,1e-3)[...,None])[k>0]; return o
    cv2.imwrite(f'{Z_}{g}_ebene1.png',rand(s8(dreck,rot,schorf))); cv2.imwrite(f'{Z_}{g}_ebene2.png',rand(s8(brand1,brand2,russ))); cv2.imwrite(f'{Z_}{g}_ebene3.png',rand(s8(n1,n2,n3)))
    sicht=cv2.dilate((ges|haende|arm).astype(np.uint8),np.ones((9,9))); gs=1280; sm=cv2.GaussianBlur(cv2.resize(sicht.astype(np.float32),(gs,gs)),(0,0),2)[...,None]
    for v_ in('caucasian','asian','african'):
        for a_ in('young','middleage','old'):
            f=A+f'textures/skin_{a_}_{v_}_{"male" if g=="m" else "female"}.jpg'; im=cv2.resize(cv2.imread(f),(gs,gs),interpolation=cv2.INTER_AREA).astype(np.float32); gr=cv2.resize(cv2.resize(im,(gs//14,gs//14),interpolation=cv2.INTER_AREA),(gs,gs)); cv2.imwrite(f'{Z_}{g}_haut_{v_[:2]}_{a_[0]}.png',(im*sm+gr*(1-sm)).clip(0,255).astype(np.uint8))
    print(g,D.mean(),ges.mean())
    if g=='m': cv2.imwrite('/tmp/eb.jpg',cv2.resize(np.hstack([cv2.imread(f'{Z_}m_ebene{i}.png') for i in(1,2,3)]),(1950,650)))
for n in('ice','blue','green','grey','brown','darkbrown'): im=cv2.imread(A+f'textures/eyes_{n}.png',-1); cv2.imwrite(f'{Z_}auge_{n}.png',cv2.resize(im,(512,512),interpolation=cv2.INTER_AREA))
