"""Greifen: Arm per IK zum Gegenstand, Hand auf die Achse, Finger schliessen bis zum Kontakt."""
from mensch import *
from scipy.optimize import minimize
E_=lambda v:np.asarray(v,float)/(np.linalg.norm(v)+1e-12)
MH=lambda p:np.array([p[0],p[2],-p[1]])          # Blender-Richtung -> MakeHuman-Richtung
KN={b['name']:b for b in BM['bones']}
def rot(a,w):
    a=E_(a); K=np.array([[0,-a[2],a[1]],[a[2],0,-a[0]],[-a[1],a[0],0]]); return np.eye(3)+math.sin(w)*K+(1-math.cos(w))*K@K
def rahmen(x,y): x=E_(x); z=E_(np.cross(x,y)); return np.stack([x,np.cross(z,x),z],1)
def jo(P,n,e='head'): return P[BM['joints'][KN[n][e]]].mean(0)
def wickel(R,a):
    """Drehwinkel von R um Achse a"""
    q=rot_q(R); return 2*math.atan2(np.dot(q[1:],a),q[0])
def rot_q(R):
    m=Matrix(R.tolist()).to_quaternion(); q=np.array([m.w,m.x,m.y,m.z]); return q if q[0]>=0 else -q
class Hand:
    """Masse der ruhenden Hand"""
    def __init__(s,P,h):
        s.h=h; s.w=jo(P,f'wrist.{h}'); s.mcp=np.stack([jo(P,f'finger{f}-1.{h}') for f in range(2,6)]); s.k=E_(s.mcp[3]-s.mcp[0]); s.d=E_(s.mcp.mean(0)-s.w); n=E_(np.cross(s.k,s.d)); dt=jo(P,f'finger1-3.{h}','tail')-s.mcp[0]; s.n=n if n@dt>0 else -n
        s.F={f:np.stack([jo(P,f'finger{f}-{i}.{h}') for i in(1,2,3)]+[jo(P,f'finger{f}-3.{h}','tail')]) for f in range(1,6)}; s.br=np.linalg.norm(s.mcp[3]-s.mcp[0])
def abstand(p,q,c,a,N=7):
    """kleinster Abstand der Strecke p-q zur Achse"""
    t=np.linspace(0,1,N)[:,None]; x=p+(q-p)*t-c; return np.linalg.norm(x-(x@a)[:,None]*a,axis=1)
def schliessen(H,r,schraeg=8,dick=.0068,tief=.010,vor=-.009):
    """Finger um einen Zylinder mit Radius r (Meter). Liefert Gelenkdrehungen und die Achse in der ruhenden Hand"""
    r=r*10; fd=dick*10; vz=1 if np.cross(H.k,H.n)@H.d>0 else -1
    a=rot(H.n,math.radians(schraeg)*vz)@H.k; c=H.mcp.mean(0)+H.n*(r+tief*10)+H.d*vor*10; pose={}; enden={}; mitten={}
    grenz=(88,105,72)
    for f in range(2,6):
        J=H.F[f]; df=E_(J[3]-J[0]); q=E_(np.cross(df,H.n)); # Drehung um q bringt df Richtung n
        M=np.eye(3); o=J[0].copy(); hd=fd*(1 if f<5 else .85)
        for i in range(3):
            l=J[i+1]-J[i]; w=0
            # Beugen, bis die vordere Haelfte des Gliedes am Griff anliegt
            for v in range(0,grenz[i]+1,2):
                e=o+M@rot(q,math.radians(v))@l; dd=abstand(o,e,c,a,9)
                if v and dd[4:].min()<r+hd*(1.0 if i else 1.05): break
                w=v
            if i==0 and f==2: w=max(w,12)
            pose[f'finger{f}-{i+1}.{H.h}']=(tuple(q),float(w)); M=M@rot(q,math.radians(w)); o=o+M@l
        enden[f]=o; mitten[f]=o-M@l*.5
    # Daumen: gegenueber den Fingern um den Griff legen
    T=H.F[1]; tq=E_(np.cross(E_(T[3]-T[1]),H.n)); mitte=(enden[2]+enden[3])/2
    ax=[E_(np.cross(H.k,H.d)),H.d,H.k]
    def fk(x):
        R1=rot(x[:3],np.linalg.norm(x[:3])+1e-9); p1=T[0]; p2=p1+R1@(T[1]-T[0]); R2=R1@rot(tq,x[3]); p3=p2+R2@(T[2]-T[1]); R3=R2@rot(tq,x[4]); p4=p3+R3@(T[3]-T[2]); return p1,p2,p3,p4
    rad=a if (H.mcp[0]-H.mcp[3])@a>0 else -a; so=r+fd*1.12; ho=max((H.F[2][0]-c)@rad,(enden[2]-c)@rad); ri=H.n*.93-H.d*.30; ri=E_(ri-(ri@a)*a); zt=c+rad*((H.F[2][0]-c)@rad*.75)+ri*(so+fd*1.5)
    def kost(x):
        p1,p2,p3,p4=fk(x); d3=abstand(p3,p4,c,a); d2=abstand(p2,p3,c,a); v=np.clip(so-np.concatenate([d2,d3]),0,None)
        k=60*(v**2).sum()+22*((p4-zt)**2).sum()+.10*(x[:3]**2).sum()+.05*(x[3]**2+x[4]**2)
        for f_ in(2,3):
            for q_ in(enden[f_],mitten[f_]): k+=25*max(0,fd*1.8-np.linalg.norm(p4-q_))**2+15*max(0,fd*1.8-np.linalg.norm((p3+p4)/2-q_))**2
        return k
    best=min((minimize(kost,x0,method='L-BFGS-B',bounds=[(-1.25,1.25)]*3+[(-.2,1.0),(-.15,1.35)]) for x0 in [[*(np.random.default_rng(i).uniform(-.8,.8,3)),.4,.5] for i in range(14)]),key=lambda o:o.fun); x=best.x; H.rest=np.linalg.norm(fk(x)[3]-zt)
    pose[f'finger1-1.{H.h}']=(tuple(x[:3]),math.degrees(np.linalg.norm(x[:3]))); pose[f'finger1-2.{H.h}']=(tuple(tq),math.degrees(x[3])); pose[f'finger1-3.{H.h}']=(tuple(tq),math.degrees(x[4]))
    return pose,c,a
def locker(H,beuge=(16,26,16),mehr=5,daumen=(6,10)):
    """Entspannte Hand: Finger zum kleinen hin staerker gebeugt"""
    pose={}
    for f in range(2,6):
        J=H.F[f]; q=E_(np.cross(E_(J[3]-J[0]),H.n))
        for i in range(3): pose[f'finger{f}-{i+1}.{H.h}']=(tuple(q),beuge[i]+mehr*(f-2))
    T=H.F[1]; tq=E_(np.cross(E_(T[3]-T[1]),H.n)); dt=E_(T[2]-T[0]); zi=E_(H.d*1.0+H.n*.42+(H.mcp[0]-H.mcp[3])/H.br*.10); aw=math.degrees(math.acos(np.clip(dt@zi,-1,1))); pose[f'finger1-1.{H.h}']=(tuple(E_(np.cross(dt,zi))),min(aw*.8,38)); pose[f'finger1-2.{H.h}']=(tuple(tq),daumen[0]); pose[f'finger1-3.{H.h}']=(tuple(tq),daumen[1]); return pose
def arm(P,pose,h,ziel,Gh,pol):
    """Zwei-Knochen-IK. ziel: Handgelenk (MH), Gh: Handdrehung, pol: wohin der Ellbogen zeigt. Gibt Pose und Winkel"""
    M=posen(P,pose); vb=lambda n:M[BN.index(n)]; par=KN[f'upperarm01.{h}']['parent']; Mp=vb(par)
    s0,e0,w0=jo(P,f'upperarm01.{h}'),jo(P,f'lowerarm01.{h}'),jo(P,f'wrist.{h}'); S=(Mp@np.append(s0,1))[:3]; u0,f0=E_(e0-s0),E_(w0-e0); A=np.linalg.norm(e0-s0); B=np.linalg.norm(w0-e0)
    D=ziel-S; L=np.linalg.norm(D); zu=L/(A+B); L=min(L,(A+B)*.995); D=E_(D); ziel=S+D*L; ca=(A*A+L*L-B*B)/(2*A*L); pp=np.asarray(pol,float); pp=E_(pp-(pp@D)*D); E=S+D*A*ca+pp*A*math.sqrt(max(0,1-ca*ca)); u1,f1=E_(E-S),E_(ziel-E)
    vorn=np.array([0,0,1.]); g=-pp; G1=rahmen(u1,g-(g@u1)*u1)@rahmen(u0,vorn).T; F0=rahmen(f0,vorn); y=g-(g@f1)*f1; Gf=rahmen(f1,y)@F0.T
    rel=Gf.T@Gh; tw=wickel(rel,f0); tw=(tw+math.pi)%(2*math.pi)-math.pi; knick=math.degrees(math.acos(np.clip((Gh@f0)@f1,-1,1)))
    p={f'upperarm01.{h}':G1,f'upperarm02.{h}':G1,f'lowerarm01.{h}':Gf@rot(f0,tw*.18),f'lowerarm02.{h}':Gf@rot(f0,tw*.62),f'wrist.{h}':Gh}
    return p,dict(dreh=math.degrees(tw),knick=knick,streck=zu,beuge=math.degrees(math.acos(np.clip(u1@f1,-1,1))),ell=E)
def greif(P,pose,h,ort,achse,r,pol=None,hin=None,fest=None,still=False,kipp=0,_n=0,zuvor=None,mass=None,**kw):
    """Hand h fasst einen Stab: ort und achse in Blender-Metern/Richtung. achse zeigt zur Daumenseite. Sucht den bequemsten Griff rund um den Stab."""
    H=Hand(P,h); F,c,a=schliessen(H,r,**kw); T=MH(ort)*10; X=E_(MH(achse)); sd=1 if h=='L' else -1; pol=MH(pol) if pol is not None else np.array([sd*.55,-.7,-.55])
    a=-a if a@(H.mcp[0]-H.mcp[3])<0 else a   # Richtung Daumen/Zeigefinger
    A0=rahmen(a,H.n); q=np.array([0,1.,0]) if abs(X[1])<.9 else np.array([0,0,1.]); best=None
    quer=E_(np.cross(X,[0,1.,0])) if abs(X[1])<.95 else np.array([1.,0,0]); X0=X
    for ki in (range(-kipp,kipp+1,4) if kipp else [0]):
        X=rot(quer,math.radians(ki))@X0
        for w in (range(0,360,6 if kipp else 4) if fest is None else [fest]):
            Gh=rot(X,math.radians(w))@rahmen(X,q)@A0.T; ha=T-Gh@(c-H.w); p,i=arm(P,pose,h,ha,Gh,pol)
            k=(i['dreh']/75)**2*1.0+(i['knick']/36)**2*2+max(0,i['streck']-.985)**2*4000+(ki/45)**2
            if hin is not None: k+=.35*(1-(Gh@H.n)@E_(MH(hin)))
            if zuvor is not None: k+=.9*(math.acos(np.clip((np.trace(Gh@zuvor.T)-1)/2,-1,1))/.6)**2
            if best is None or k<best[0]: best=(k,w,p,i,X)
    X=best[4]; best=best[:4]
    if best[3]['streck']>.965 and _n<8: # zu weit weg: Gegenstand zum Koerper holen
        M=posen(P,pose); S=(M[BN.index(KN[f'upperarm01.{h}']['parent'])]@np.append(jo(P,f'upperarm01.{h}'),1))[:3]; T2=T+E_(S-T)*(best[3]['streck']-.955)*np.linalg.norm(T-S)*.9; ort[0],ort[1],ort[2]=T2[0]/10,-T2[2]/10,T2[1]/10
        return greif(P,pose,h,ort,achse,r,(pol[0],-pol[2],pol[1]),hin,fest,still,kipp,_n+1,zuvor,mass,**kw)
    k,w,p,i=best; pose.update(p); pose.update(F)
    if mass is not None: mass.append(i)
    if not still: print(f"Griff {h}: Winkel {w}, Unterarmdrehung {i['dreh']:.0f}, Handgelenk {i['knick']:.0f}, Ellbogen {i['beuge']:.0f}, Streckung {i['streck']:.2f}")
    return Vector((X[0],-X[2],X[1])).normalized()
def haengen(P,pose,h,ort,pol=None,innen=.9,knick=6,vorn=.0,**kw):
    """Arm locker, Handflaeche zum Koerper. ort: Handgelenk in Blender-Metern"""
    H=Hand(P,h); sd=1 if h=='L' else -1; T=MH(ort)*10; M=posen(P,pose); S=(M[BN.index(KN[f'upperarm01.{h}']['parent'])]@np.append(jo(P,f'upperarm01.{h}'),1))[:3]; la=np.linalg.norm(jo(P,f'lowerarm01.{h}')-jo(P,f'upperarm01.{h}'))+np.linalg.norm(jo(P,f'wrist.{h}')-jo(P,f'lowerarm01.{h}'))
    if np.linalg.norm(T-S)>.965*la: T=S+E_(T-S)*la*.965
    pol=MH(pol) if pol is not None else np.array([sd*.35,-.2,-1.])
    p,i=arm(P,pose,h,T,np.eye(3),pol); M=posen(P,pose); S=(M[BN.index(KN[f'upperarm01.{h}']['parent'])]@np.append(jo(P,f'upperarm01.{h}'),1))[:3]; f=E_(T-i['ell']); 
    n=np.array([-sd*innen,0,-math.sqrt(1-innen**2)+vorn]); n=E_(n-(n@f)*f); Gh=rahmen(f,n)@rahmen(H.d,H.n).T; Gh=rot(np.cross(f,n),math.radians(knick))@Gh; p,i=arm(P,pose,h,T,Gh,pol); pose.update(p); pose.update(locker(H,**kw)); print(f"Locker {h}: Unterarmdrehung {i['dreh']:.0f}, Handgelenk {i['knick']:.0f}, Ellbogen {i['beuge']:.0f}, Streckung {i['streck']:.2f}")
