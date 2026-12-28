"""Alles, was die Spielfigur ueber dem Marsanzug tragen kann. Legt Huellen um die echte Figur und setzt feste Teile darauf.
python3 ruestung.py [m|w] [Teil...]: roh3d/<g>.json/.bin -> roh3d/tracht/<g>_<teil>.npz-artige Rohdaten (.bin + .json); danach werkzeuge/tracht_import.gd"""
import numpy as np, json, os, sys
from scipy.spatial import cKDTree
from scipy.ndimage import grey_dilation, gaussian_filter, distance_transform_edt
W=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../'); R=W+'roh3d/'; Z=R+'tracht/'; os.makedirs(Z,exist_ok=True)
v=lambda *a:np.array(a,float)
nm=lambda x:x/(np.linalg.norm(x,axis=-1,keepdims=True)+1e-12)
hx=lambda s:np.array([int(s[i:i+2],16)/255 for i in(1,3,5)])
st=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
pi=np.pi; gr=np.radians
# --- Rauschen -------------------------------------------------------------------------------
def rausch(p,f,s=0):
    q=np.asarray(p)*f+s*17.3; i=np.floor(q).astype(int); u=q-i; u=u*u*(3-2*u); r=0
    for k in range(8):
        o=np.array([(k>>j)&1 for j in range(3)]); c=i+o; h=np.sin(c@v(127.1,311.7,74.7)+s)*43758.5453; h-=np.floor(h); r=r+h*np.prod(np.where(o,u,1-u),axis=-1)
    return r
def fbm(p,f,s=0,n=4): return sum(rausch(p,f*2**i,s+i)*.5**(i+1) for i in range(n))/(1-.5**n)
# --- Figur ----------------------------------------------------------------------------------
class Leib:
    def __init__(s,g):
        K=json.load(open(R+g+'.json')); B=open(R+g+'.bin','rb').read(); h=lambda r,t:np.frombuffer(B[r[0]:r[0]+r[1]],t); s.g=g; s.na=K['namen']; s.J={n:np.array(j) for n,j in zip(K['namen'],K['gelenke'])}
        P,X=[],[]; s.kopfhaut=h(K['teile']['haut_0']['P'],np.float32).reshape(-1,3).astype(float)
        for t in('mars_a','mars_v','haut_0'): P.append(h(K['teile'][t]['P'],np.float32).reshape(-1,3)); X.append(h(K['teile'][t]['X'],np.float32).reshape(-1,4))
        s.P=np.concatenate(P).astype(float); X=np.concatenate(X).astype(np.int64); s.ix=np.stack([X[:,0]%256,X[:,0]//256%256,X[:,0]//65536],1); s.w=np.stack([X[:,1]%256,X[:,1]//256%256,X[:,1]//65536],1)/255.; s.X=X; s.haupt=s.ix[np.arange(len(X)),s.w.argmax(1)]; n1,n2=K['teile']['mars_a']['n'],K['teile']['mars_v']['n']; s.haupt[n1:n1+n2]=999; s.tank={'m':.114,'w':.082}[g]; s.haupt[(s.P[:,1]>s.tank)&(s.P[:,2]>.08)]=999 # Anbauten des Anzugs zaehlen nicht zur Huelle
        s.D=np.stack([X[:,2]%4096,X[:,2]//4096,X[:,3]],1)/4095*.1-.05; s.baum=cKDTree(s.P); s.fuerw=np.where((np.arange(len(s.P))<K['teile']['mars_a']['n'])|(np.arange(len(s.P))>=len(s.P)-len(s.kopfhaut)))[0]; fi=np.array([n.startswith(('finger','meta','wrist','lowerarm')) for n in s.na]); s.fuerw=s.fuerw[~((s.P[s.fuerw,2]<.05)&((fi[s.ix[s.fuerw]])&(s.w[s.fuerw]>0)).any(1))]; s.baumw=cKDTree(s.P[s.fuerw])
    def k(s,n): return s.na.index(n)
    def wahl(s,*muster): ids=[i for i,n in enumerate(s.na) if any(n.startswith(m) for m in muster)]; return np.isin(s.haupt,ids)
class Rohr:
    """Koordinaten um eine Achse: t entlang (Meter), a rundum (0 = vorn). Oben und unten darf sie in eine Halbkugel uebergehen."""
    def __init__(s,L,a,b,vorn,wahl,t0,t1,nt=60,na=96,kappe=None,luecke=.004,glatt=1.4,weit=.9):
        s.L=L; s.a=np.array(a,float); d=np.array(b,float)-s.a; s.l=np.linalg.norm(d); s.d=d/s.l; f=np.array(vorn,float); s.f=nm(f-s.d*(f@s.d)); s.q=np.cross(s.d,s.f); s.kap=kappe; s.t0,s.t1,s.nt,s.na=t0,t1,nt,na
        P=L.P[wahl]; r=P-s.a; t=r@s.d; x=r@s.f; y=r@s.q; rr=np.hypot(x,y); rr=np.where(rr>weit,0,rr); an=np.arctan2(y,x)
        if kappe: # ab kappe[0] nach oben als Kugel mit kappe[1] Meter je Bogenmass
            z1,rh=kappe; o=t>z1; e=np.arctan2(t-z1,rr); R_=np.where(o,np.hypot(rr,t-z1),rr); t=np.where(o,z1+e*rh,t); rr=R_
        s.pts=P; H=np.zeros((nt,na)); it=np.round((t-t0)/(t1-t0)*(nt-1)).astype(int); ia=np.round((an+pi)/(2*pi)*na).astype(int)%na; ok=(it>=0)&(it<nt); np.maximum.at(H,(it[ok],ia[ok]),rr[ok])
        G=np.concatenate([H,H,H],1); i=distance_transform_edt(G==0,return_distances=False,return_indices=True); G=G[tuple(i)]; G=grey_dilation(G,(3,5)); G=gaussian_filter(G,(glatt,glatt*1.4),mode='nearest'); s.H=G[:,na:2*na]+luecke
    def rad(s,t,a):
        x=np.clip((t-s.t0)/(s.t1-s.t0)*(s.nt-1),0,s.nt-1.001); y=((a+pi)/(2*pi)*s.na)%s.na; i=x.astype(int); j=y.astype(int); u=x-i; w=y-j; H=s.H; j2=(j+1)%s.na; j=j%s.na
        return (H[i,j]*(1-w)+H[i,j2]*w)*(1-u)+(H[i+1,j]*(1-w)+H[i+1,j2]*w)*u
    def ort(s,t,a,h=0.):
        r=s.rad(t,a)+h; di=np.cos(a)[...,None]*s.f+np.sin(a)[...,None]*s.q
        if s.kap: z1,rh=s.kap; e=np.clip((t-z1)/rh,0,pi/2); return s.a+s.d*(np.minimum(t,z1)+np.sin(e)*r)[...,None]+di*(np.cos(e)*r)[...,None]
        return s.a+s.d*t[...,None]+di*r[...,None]
# --- Teil sammeln ---------------------------------------------------------------------------
class Teil:
    def __init__(s,L): s.L=L; s.l=[]
    def dazu(s,P,N,T,C,ru,me,ao=None,knochen=None,D=None,W=None):
        if W is None and knochen is None: P=np.asarray(P)
        n=len(P); L=s.L; ao=np.ones(n) if ao is None else ao; C=np.broadcast_to(C,(n,3)); ru=np.broadcast_to(ru,(n,)); me=np.broadcast_to(me,(n,))
        if W is not None: ix,w=W
        elif knochen is None:
            d,i=L.baumw.query(P,8); i=L.fuerw[i]; q=1/(d+.004)**2; M=np.zeros((n,len(L.na))); [np.add.at(M,(np.arange(n),L.ix[i[:,j],k]),q[:,j]*L.w[i[:,j],k]) for j in range(8) for k in range(3)]; ix,w=oben3(M)
        else: ix=np.zeros((n,3),int); w=np.zeros((n,3)); ix[:,0]=L.k(knochen); w[:,0]=1
        if D is None: _,i=L.baum.query(P if knochen is None else P.mean(0)[None],6 if knochen is None else 40); D=np.broadcast_to(L.D[i].mean(1),(n,3)) if knochen is None else np.broadcast_to(L.D[i[0]].mean(0),(n,3))
        s.l.append((P,N,T,C,ru,me,ao,ix,w,D))
    def speichere(s,n):
        """Farben gedeckt und staubig: Der Shader legt Kratzer und Laufspuren darueber"""
        o=0; X=[[] for _ in range(10)]
        for e in s.l:
            for i,x in enumerate(e): X[i].append(np.asarray(x)+o if i==2 else np.asarray(x))
            o+=len(e[0])
        P,N,T,C,ru,me,ao,ix,w,D=[np.concatenate(x) for x in X]; g=C.mean(1,keepdims=True); leucht=(me>1.5)[:,None]; C=np.where(leucht,C,(g+(C-g)*.74)*.80); wi=np.round(w*255).astype(int); wi[:,0]+=255-wi.sum(1); dq=np.round((np.clip(D,-.05,.05)+.05)/.1*4095).astype(int); i3=ix*(wi>0)
        pk=np.stack([i3[:,0]+i3[:,1]*256+i3[:,2]*65536,wi[:,0]+wi[:,1]*256+wi[:,2]*65536,dq[:,0]+dq[:,1]*4096,dq[:,2]],1).astype(np.float32); c=(np.concatenate([np.clip(C,0,1),np.clip(ao,0,1)[:,None]],1)*255+.5).astype(np.uint8)
        b=[(np.round(P*8192)/8192).astype(np.float32),(np.round(nm(N)*64)/64).astype(np.float32),c,np.stack([np.round(ru*64)/64,me],1).astype(np.float32),pk,T.astype(np.int32)]; o=0; k={}
        for a,x in zip('PNCVXT',b): q=np.ascontiguousarray(x).tobytes(); k[a]=[o,len(q)]; o+=len(q)
        open(Z+f'{s.L.g}_{n}.bin','wb').write(b''.join(np.ascontiguousarray(x).tobytes() for x in b)); json.dump(k,open(Z+f'{s.L.g}_{n}.json','w')); return len(P),len(T)
def oben3(M):
    i=np.argsort(-M,1)[:,:3]; w=np.take_along_axis(M,i,1); return i,w/w.sum(1,keepdims=True)
def gitter(nu,nv,ring):
    i,j=np.meshgrid(np.arange(nu-1),np.arange(nv if ring else nv-1),indexing='ij'); i=i.ravel(); j=j.ravel(); k=(j+1)%nv; a,b,c,d=i*nv+j,(i+1)*nv+j,(i+1)*nv+k,i*nv+k; return np.concatenate([np.stack([a,b,c],1),np.stack([a,c,d],1)])
def normale(X,ring,aussen):
    """Flaechennormale eines Gitters, nach aussen gedreht"""
    u=np.gradient(X,axis=0); w=(np.roll(X,-1,1)-np.roll(X,1,1))/2 if ring else np.gradient(X,axis=1); n=nm(np.cross(u,w)); s=np.sign((n*aussen).sum(-1,keepdims=True)); s[s==0]=1; return n*s
# --- Werkstoffe: (Punkt, Randnaehe 0..1) -> Farbe, Rauheit, Metall ---------------------------
def lack(f,unter='#5b5a58',rau=.42,ab=.5,dreck=.45,s=1,me=0.,streif=None):
    f,unter=hx(f),hx(unter)
    def m(p,k,uv=None):
        g=fbm(p,14,s); q=fbm(p,60,s+5,3); c=f*(.82+.32*g)[:,None]
        if streif is not None and uv is not None: c=streif(c,uv,p)
        w=st(.60,.72,q*.55+k*.62*ab+.12*fbm(p,150,s+3,2))[:,None]; c=c*(1-w)+unter*(.7+.6*q)[:,None]*w; d=(st(.45,.8,fbm(p,7,s+9))*dreck)[:,None]; c=c*(1-d*.55)+hx('#3a3026')*d*.55
        return c,np.clip(rau+.25*w[:,0]*0+.22*d[:,0]+.1*(q-.5),.12,1),np.clip(me+w[:,0]*.55,0,1)
    return m
def metall(f,rau=.38,rost=.3,s=2):
    f=hx(f)
    def m(p,k,uv=None):
        g=fbm(p,18,s); q=fbm(p,70,s+4,3); c=f*(.72+.5*g)[:,None]+(k*.16)[:,None]; r=(st(.56,.74,fbm(p,22,s+7)+.12*(q-.5))*rost)[:,None]; c=c*(1-r)+hx('#6e3d20')*(.7+.6*q)[:,None]*r; return c,np.clip(rau+.4*r[:,0]+.12*(q-.5),.14,1),np.clip(.85-r[:,0]*.8,0,1)
    return m
def stoff(f,web=0.,dreck=.4,s=3,rau=.86,f2=None):
    f=hx(f); f2=f*.72 if f2 is None else hx(f2)
    def m(p,k,uv=None):
        g=fbm(p,9,s)[:,None]; c=f*(1-g)+f2*g; q=fbm(p,120,s+2,2)[:,None]; c=c*(.80+.4*q); 
        if web: c=c*(1-.22*((np.sin(p[:,0]*web)*np.sin(p[:,2]*web)>.0)[:,None]))
        d=(st(.4,.8,fbm(p,6,s+6))*dreck)[:,None]; c=c*(1-d*.5)+hx('#332a20')*d*.5; c=c+(k[:,None]*.05); return c,np.full(len(p),rau),np.zeros(len(p))
    return m
def glut(f): f=hx(f); return lambda p,k,uv=None:(np.broadcast_to(f,(len(p),3)),np.full(len(p),.4),np.full(len(p),2.))
def glas(f): f=hx(f); return lambda p,k,uv=None:(np.broadcast_to(f,(len(p),3)),np.full(len(p),.13),np.full(len(p),.35))
def blei(s=4): return metall('#6b6f75',.55,.12,s)
# --- Flaechen auf einer Huelle ----------------------------------------------------------------
def flicken(T,H,t0,t1,a0,a1,mat,unten=.004,dick=.008,rund=.012,ecke=.25,nu=28,nv=28,profil=None,knochen=None,W=None):
    """Platte mit runden Ecken und abfallendem Rand. t0/t1 duerfen von a abhaengen, a0/a1 von t (Funktionen von 0..1)"""
    ring=a1-a0>2*pi-.001 if not callable(a0) and not callable(a1) else False; f=lambda x,q:x(q) if callable(x) else x
    u=np.linspace(-1,1,nu); w=np.linspace(-1,1,nv,endpoint=not ring); u=np.sign(u)*abs(u)**.8; w=w if ring else np.sign(w)*abs(w)**.8; U,V=np.meshgrid(u,w,indexing='ij')
    if ring: x,y=U,V
    else: # Quadrat mit runden Ecken
        m=np.maximum(abs(U),abs(V)); r=np.hypot(U,V)+1e-9; k=1-ecke*(1-1/np.maximum(r/np.maximum(m,1e-9),1))*m**3*1.2; x,y=U*k,V*k
    s=(x+1)/2; q=(y+1)/2; A0=f(a0,s); A1=f(a1,s); a=A0+(A1-A0)*q; t=f(t0,q)+(f(t1,q)-f(t0,q))*s; rr=H.rad(t,a)
    # Abstand zum Rand in Metern
    lt=abs(f(t1,q)-f(t0,q))/2; la=abs(A1-A0)/2*rr; e=(1-abs(U))*lt if ring else np.minimum((1-abs(U))*lt,(1-abs(V))*la); h=unten+dick*np.sqrt(np.clip(1-(1-np.clip(e/rund,0,1))**2,0,1))-.012*(e<=1e-9)
    if profil is not None: h=h+profil(s,q,t,a)*np.clip(e/rund,0,1)
    X=H.ort(t,a,h); au=X-H.ort(t,a,h-.05); n=normale(X,ring,au); P=X.reshape(-1,3); ka=1-np.clip(e/(rund*1.1),0,1).ravel(); C,ru,me=mat(P,ka*(e.ravel()>1e-9),np.stack([s.ravel(),q.ravel()],1)); ao=np.where(e.ravel()<1e-9,.35,.62+.38*np.clip(e.ravel()/(rund*.8),0,1))
    T.dazu(P,n.reshape(-1,3),gitter(nu,nv,ring),C,ru,me,ao,knochen,W=W)
def band(T,H,weg,breit,mat,unten=.004,dick=.004,n=60,m=7,knochen=None):
    """Riemen entlang eines Wegs [(t,a)...] auf der Huelle"""
    w=np.array(weg,float); k=np.linspace(0,1,len(w)); s=np.linspace(0,1,n)
    from scipy.interpolate import PchipInterpolator as I
    t=I(k,w[:,0])(s); a=I(k,w[:,1])(s); M=H.ort(t,a); ta=nm(np.gradient(M,axis=0)); au=nm(M-H.ort(t,a,-.03)); qu=nm(np.cross(ta,au)); x=np.linspace(-1,1,m); X=M[:,None]+qu[:,None]*(x*breit/2)[None,:,None]+au[:,None]*(unten+dick*(1-x**4)-.006*(abs(x)>.99))[None,:,None]
    nn=normale(X,False,np.broadcast_to(au[:,None],X.shape)); P=X.reshape(-1,3); C,r,me=mat(P,np.tile(abs(x)**6,n)); T.dazu(P,nn.reshape(-1,3),gitter(n,m,False),C,r,me,np.tile(1-.5*(abs(x)>.99),n),knochen)
# --- Feste Koerper ----------------------------------------------------------------------------
def rahmen(z,x=None):
    z=nm(np.array(z,float)); x=np.array(x if x is not None else((1,0,0) if abs(z[0])<.8 else(0,1,0)),float); x=nm(x-z*(x@z)); return np.stack([x,np.cross(z,x),z],1)
def dreh(T,mitte,achse,profil,mat,knochen,n=40,W=None,x=None):
    """Drehkoerper: profil = [(Radius, Hoehe)...] entlang der Achse"""
    p=np.array(profil,float); R_=rahmen(achse,x); a=np.linspace(0,2*pi,n,endpoint=False); X=np.stack([p[:,None,0]*np.cos(a),p[:,None,0]*np.sin(a),np.repeat(p[:,1:],n,1)],-1); d=np.gradient(p,axis=0); nr=np.stack([d[:,1:]*np.cos(a),d[:,1:]*np.sin(a),np.repeat(-d[:,:1],n,1)],-1); nr=nm(nr); P=(X@R_.T+np.array(mitte)).reshape(-1,3); N=(nr@R_.T).reshape(-1,3); C,r,me=mat(P,np.zeros(len(P))); T.dazu(P,N,gitter(len(p),n,True),C,r,me,None,knochen,W=W)
def wulst(T,mitte,achse,R_,r,mat,knochen,n=48,m=10,oval=(1,1),x=None,W=None):
    F=rahmen(achse,x); a=np.linspace(0,2*pi,n,endpoint=False)[:,None]; b=np.linspace(0,2*pi,m,endpoint=False)[None]; c=np.stack([np.cos(a)*np.cos(b),np.sin(a)*np.cos(b),np.sin(b)+0*a],-1); X=c*r+np.stack([np.cos(a)*R_*oval[0]+0*b,np.sin(a)*R_*oval[1]+0*b,0*a+0*b],-1); P=(X@F.T+np.array(mitte)).reshape(-1,3); N=(c@F.T).reshape(-1,3); T_=gitter(n,m,True); i=np.arange(m); j=(i+1)%m; o=(n-1)*m; T_=np.concatenate([T_,np.stack([o+i,i,j],1),np.stack([o+i,j,o+j],1)]); C,ru,me=mat(P,np.zeros(len(P))); T.dazu(P,N,T_,C,ru,me,None,knochen,W=W)
def rohr(T,weg,r,mat,knochen,m=9,n=40,W=None):
    from scipy.interpolate import PchipInterpolator as I
    w=np.array(weg,float); k=np.r_[0,np.cumsum(np.linalg.norm(np.diff(w,axis=0),axis=1))]; s=np.linspace(0,k[-1],n); M=np.stack([I(k,w[:,i])(s) for i in range(3)],1); ta=nm(np.gradient(M,axis=0)); x=nm(np.cross(ta,(0.13,.2,.97))); y=np.cross(ta,x); a=np.linspace(0,2*pi,m,endpoint=False); c=x[:,None]*np.cos(a)[None,:,None]+y[:,None]*np.sin(a)[None,:,None]; rr=np.broadcast_to(r,(n,))[:,None,None]; X=M[:,None]+c*rr; P=X.reshape(-1,3); C,ru,me=mat(P,np.zeros(len(P))); T.dazu(P,c.reshape(-1,3),gitter(n,m,True),C,ru,me,None,knochen,W=W)
def kasten(T,mitte,gr_,mat,knochen,R_=np.eye(3),rund=.008,n=7,form=None,W=None):
    """Quader mit runden Kanten; form(p in -1..1) -> p verformt ihn"""
    g=np.array(gr_,float)/2; rund=min(rund,g.min()*.95); u=np.linspace(-1,1,n); u=np.sign(u)*abs(u)**.45
    for ax in range(3):
        for sg in(-1,1):
            i,j=[(1,2),(2,0),(0,1)][ax]; A,B=np.meshgrid(u,u,indexing='ij'); q=np.zeros((n,n,3)); q[...,i]=A*g[i]; q[...,j]=B*g[j]; q[...,ax]=sg*g[ax]; k=np.clip(q,-(g-rund),g-rund); d=nm(q-k+1e-9*np.sign(q)); X=k+d*rund; N=d.copy(); ka=(np.maximum(abs(A),abs(B))>.8).ravel()*1.
            if form is not None: X=form(X/g)*g; N=normale(X,False,d)
            P=(X@R_.T+np.array(mitte)).reshape(-1,3); C,r,me=mat(P,ka*.8); T.dazu(P,(N@R_.T).reshape(-1,3),gitter(n,n,False),C,r,me,None,knochen,W=W)
def bolzen(T,orte,achsen,r,h,mat,knochen):
    for o,a in zip(orte,achsen): dreh(T,o,a,[(0,h),(r*.75,h),(r,h*.6),(r,-h)],mat,knochen,8)
