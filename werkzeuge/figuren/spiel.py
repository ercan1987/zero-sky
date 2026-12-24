"""Spielbilder: laedt eine gesicherte Puppe, stellt die Bewegungen und rechnet alle acht Blickrichtungen mit blitz.c"""
import numpy as np,ctypes,math,json,cv2,sys,os,time
L_=ctypes.CDLL('/home/claude/figur/blitz.so'); fp=ctypes.POINTER(ctypes.c_float); ip=ctypes.POINTER(ctypes.c_int); q_=lambda a:a.ctypes.data_as(fp); i_=lambda a:a.ctypes.data_as(ip)
B,H,AX,AY=340,320,170,225; MASS=78.
def blitz(P,T,F,HP,HF,boden,richt=range(8),ss=4,B=B,H=H,ax=AX,ay=AY,mass=MASS):
    P=np.ascontiguousarray(P,np.float32); HP=np.ascontiguousarray(HP,np.float32); r=np.array(list(richt),np.int32); A=np.zeros((len(r),H,B,5),np.float32); T=np.ascontiguousarray(T,np.int32); F=np.ascontiguousarray(F,np.float32); HF=np.ascontiguousarray(HF,np.float32)
    L_.blitz(q_(P),len(P),i_(T),len(T),q_(F),q_(HP),HP.shape[0],HP.shape[1] if HP.shape[0] else 7,q_(HF),ctypes.c_float(boden),B,H,ax,ay,ctypes.c_float(mass),ss,len(r),i_(r),q_(A)); return A
def entwickeln(A,hell=1.02):
    """linear -> Bild, etwas Kontrast und Schaerfe; Schatten weich unterlegen"""
    o=np.zeros(A.shape[:3]+(4,),np.uint8)
    for i in range(len(A)):
        nz,lb_,sz_,_=cv2.connectedComponentsWithStats((A[i,...,3]>.02).astype(np.uint8),connectivity=8)
        for k in range(1,nz):
            if sz_[k,4]<14: A[i][lb_==k,:4]=0
        c=np.clip(A[i,...,:3]*hell,0,1)**(1/2.2); c=np.clip(c+.22*(c-.40)*(1-abs(2*c-1)),0,1); a=np.clip(A[i,...,3:4],0,1); p=c*a; bl=cv2.GaussianBlur(p,(0,0),.8); w=np.clip((a-.6)/.4,0,1); p=np.clip(p+.34*w*(p-bl),0,a)
        sh=cv2.GaussianBlur(A[i,...,4],(0,0),2.6); sh=np.clip(sh-.03,0,1)[...,None]; y,x=np.mgrid[:H,:B] if A.shape[1]==H and A.shape[2]==B else np.mgrid[:A.shape[1],:A.shape[2]]; ys,xs=np.where(A[i,...,3]>.5); mx,my=(xs.mean(),np.percentile(ys,96)) if len(xs) else (AX,AY); hb=max(26,(xs.max()-xs.min())/2-14) if len(xs) else 26; r_=np.hypot(x-mx-8,(y-my+8)*1.7); sh=sh*np.clip(1-(r_-hb)/46,0,1)[...,None]**1.3; al=a+(1-a)*sh; al=np.where(al<.045,0,al); o[i,...,3]=(al[...,0]*255+.5).astype(np.uint8); o[i,...,:3]=(np.where(al>0,p/np.maximum(al,1e-4),0).clip(0,1)*255+.5).astype(np.uint8)
    return o

from mensch import BM
B0=[b['name'] for b in BM['bones']]; EL=[B0.index(b['parent']) if b['parent'] else -1 for b in BM['bones']]; C4=np.array([[1,0,0],[0,0,-1],[0,1,0]],float); NB=[6,10,8,3,8]; TEMPO=[5.0,15.0,14.0,8.0,12.0]
def rx(a,k): 
    c,s=math.cos(a),math.sin(a); return np.array([[[1,0,0],[0,c,-s],[0,s,c]],[[c,0,s],[0,1,0],[-s,0,c]],[[c,-s,0],[s,c,0],[0,0,1]]][k])
def euler(d): x,y,z=[math.radians(v) for v in d]; return C4@rx(y,1)@rx(z,2)@rx(x,0)@C4.T
class Puppe:
    def __init__(s,datei):
        z=np.load(datei); s.z={k:z[k] for k in z.files}; s.P,s.T,s.F,s.HP,s.HF=[s.z[k] for k in('P','T','F','HP','HF')]; s.boden=float(z['boden']); s.G={b:g for b,g in zip(B0,s.z['G'])}; s.bk=(s.G['upperleg01.L']+s.G['upperleg01.R'])/2; s.po=json.loads(str(z['pose'])); s.bi=np.where((s.z['W'].max(0)>1e-4)|(s.z['HW'].max(0)>1e-4 if len(s.z['HW']) else False))[0]; s.W=s.z['W'][:,s.bi]; s.HW=s.z['HW'][:,s.bi]; s.kopfhaut(); s.krumen()
    def krumen(s,haltungen=()):
        """abgerissene Stoffkrumen entfernen: unter den Boden Gefallenes, kleine Inseln, die nichts beruehren, und ueberdehnte Dreiecke"""
        from scipy import ndimage as nd
        s.T=s.T[(s.P[:,2]>s.boden-.03)[s.T].all(1)]; R=s.P
        for D,k in [(None,{})]+list(haltungen):
            P=R if D is None else s.stelle(D,**k)[0]; T=s.T
            if D is not None:
                l=lambda P_:np.max([np.linalg.norm(P_[T[:,a]]-P_[T[:,b]],axis=1) for a,b in((0,1),(1,2),(2,0))],0); T=T[~(l(P)>np.maximum(l(R)*4,.10))]
            h=.014; im=np.zeros(len(P),bool); im[T.ravel()]=1; q=((np.clip(P,-3,3)+3)/h).astype(int)+1; g=np.zeros((int(6/h)+4,)*3,bool); g[tuple(q[im].T)]=1; l,k_=nd.label(g,np.ones((3,3,3))); L=l[tuple(q.T)]; c=np.bincount(L[im],minlength=k_+1); t=np.unique(np.sort(L[T],1),axis=0); v=np.zeros(k_+1,bool); v[t[t[:,0]!=t[:,2]].ravel()]=1; lose=(c<450)&~v; s.T=T[~lose[L[T[:,0]]]]
        if len(s.HP): # Faeden und Haare ohne Halt
            from scipy.spatial import cKDTree
            im=np.zeros(len(R),bool); im[s.T.ravel()]=1; ok=(cKDTree(R[im]).query(s.HP[:,0],distance_upper_bound=.05)[0]<.05)&(s.HP[...,2].min(1)>s.boden-.03); s.HP,s.HW,s.HF=s.HP[ok],s.HW[ok],s.HF[ok]
    def kopfhaut(s):
        from scipy.spatial import cKDTree
        if not len(s.HP): return
        kw=s.z['HW'][:,B0.index('head')]>.9; W_=s.HP[kw][:,0]; c=s.HF[kw][:,:3]
        if len(W_)<500: return
        k=np.where((s.z['W'][:,B0.index('head')]>.6)&(s.F[:,6]==0))[0]; d,i=cKDTree(W_).query(s.P[k],k=6); t=np.clip((.012-d.mean(1))/.005,0,1)[:,None]*.86; s.F=s.F.copy(); s.F[k,:3]=s.F[k,:3]*(1-t)+c[i].mean(1)*.8*t
    def matrizen(s,D,wurzel=(0,0,0),weg=(0,0,0),kipp=(0,0,0)):
        A=[None]*len(B0)
        def m(i):
            if A[i] is not None: return A[i]
            b=B0[i]; M=m(EL[i]) if EL[i]>=0 else np.eye(4)
            if b in D or EL[i]<0:
                q=np.eye(4); R=euler(D.get(b,(0,0,0)) if EL[i]>=0 else wurzel); g=s.G[b] if EL[i]>=0 else s.bk; q[:3,:3]=R; q[:3,3]=g-R@g+(np.array(weg) if EL[i]<0 else 0); M=M@q
            A[i]=M; return M
        for i in range(len(B0)): m(i)
        A=np.stack(A)
        if any(kipp): K_=np.eye(4); R=euler(kipp); g=np.array([s.bk[0],s.bk[1],s.boden]); K_[:3,:3]=R; K_[:3,3]=g-R@g; A=np.einsum('ij,njk->nik',K_,A)
        return A
    def stelle(s,D,heb=0.,mitte=None,**k):
        T=s.matrizen(D,**k); f=lambda V,W,T: np.einsum('nij,nj->ni',(M:=np.tensordot(W,T,1))[:,:3,:3],V)+M[:,:3,3]
        lb=f(s.z['LB'],s.z['LW'],T); T=T.copy(); T[:,2,3]+=s.boden-lb[:,2].min()+heb
        if mitte is not None: c=(lb.min(0)+lb.max(0))/2; T[:,0,3]-=(c[0]-s.bk[0])*mitte; T[:,1,3]-=(c[1]-s.bk[1])*mitte
        t=T[s.bi].astype(np.float32); P=f(s.P,s.W,t); P[:,2]=np.maximum(P[:,2],s.boden+.001); HP=s.HP
        if len(HP): M=np.tensordot(s.HW,t,1); HP=np.einsum('nij,nkj->nki',M[:,:3,:3],HP)+M[:,None,:3,3]; HP[...,2]=np.maximum(HP[...,2],s.boden+.001)
        m=T[B0.index('wrist.R')]; return P,HP,m[:3,:3]@s.z['mund']+m[:3,3]
def kurve(K,t):
    """periodische weiche Kurve durch (phase,wert)"""
    x=[a for a,_ in K]; y=[b for _,b in K]; x=[x[-2]-1]+x+[x[1]+1]; y=[y[-2]]+y+[y[1]]; t%=1; i=max(j for j in range(1,len(x)-2) if x[j]<=t); u=(t-x[i])/(x[i+1]-x[i]); a,b,c,d=y[i-1:i+3]; return .5*(2*b+(c-a)*u+(2*a-5*b+4*c-d)*u*u+(3*b-a-3*c+d)*u**3)
SCH=[(0,-34),(.14,-12),(.36,27),(.5,12),(.7,-30),(.86,-44),(1,-34)]; KNI=[(0,14),(.14,34),(.36,12),(.5,66),(.68,88),(.86,44),(1,14)]; FUS=[(0,-8),(.14,-14),(.36,24),(.5,26),(.7,2),(.86,-8),(1,-8)]
def lauf(p,t,st):
    k=st.get('schritt',1.); D={}; ro=lambda b,i: p.po.get(b,[0,0,0])[i]
    for h,o in(('L',0.),('R',.5)):
        q=t+o; D[f'upperleg01.{h}']=(kurve(SCH,q)*k-ro(f'upperleg01.{h}',0),-.7*ro(f'upperleg01.{h}',1),-.7*ro(f'upperleg01.{h}',2)); D[f'lowerleg01.{h}']=(kurve(KNI,q)*(k*.8+.2)-ro(f'lowerleg01.{h}',0),0,0); D[f'foot.{h}']=(kurve(FUS,q)*k*.8,0,0)
    s1=math.cos(2*math.pi*t); D['spine03']=(st.get('vor',7),0,0); D['spine02']=(0,-9*s1*k,0); D['spine01']=(0,-5*s1*k,0); D['neck01']=(-4,8*s1*k,0); D['upperarm01.L']=(30*s1*k+4,0,0); D['lowerarm01.L']=(-(34+16*-s1)*k,0,0)
    r=st.get('rarm',.45); D['upperarm01.R']=(-30*s1*k*r,0,0); D['lowerarm01.R']=(-12*k*r,0,0)
    if st.get('beid'): D['upperarm01.L']=(0,0,0); D['lowerarm01.L']=(0,0,0); D['upperarm01.R']=(0,0,0); D['lowerarm01.R']=(0,0,0); D['clavicle.L']=(0,0,0)
    return D,dict(heb=.045*k*max(0,math.sin(4*math.pi*(t-.36)-0))**2 if (t%.5)>.36 else 0,wurzel=(0,4*s1*k,1.5*math.sin(2*math.pi*t)))
def st_(L,f): return L[f]
def angriff(p,f,st):
    a=st['art']; z=lambda *L: L[f]; D={'upperleg01.L':(z(-4,-10,-16,-26,-30,-27,-16,-5),0,0),'lowerleg01.L':(z(6,12,18,18,26,27,16,6),0,0),'upperleg01.R':(z(2,5,8,14,18,17,10,3),0,0),'lowerleg01.R':(z(4,8,10,6,5,6,6,3),0,0)}; k={}
    if a=='hieb':
        D.update({'upperarm01.R':(z(-20,-72,-118,-112,-66,-34,-20,-7),0,z(0,-6,-12,-4,10,14,8,2)),'lowerarm01.R':(z(-30,-66,-84,-52,-12,-4,-10,-4),0,0),'spine03':(z(-2,-5,-7,0,9,13,9,3),0,0),'spine02':(z(-2,-5,-7,-2,7,10,7,2),z(-5,-12,-17,-8,12,20,13,4),0),'neck01':(z(0,4,8,2,-6,-9,-6,-2),z(4,10,14,6,-10,-16,-10,-3),0),'upperarm01.L':(z(4,10,14,2,-22,-28,-12,-2),0,z(2,6,10,8,6,4,2,0)),'lowerarm01.L':(z(-6,-14,-24,-30,-34,-26,-14,-4),0,0)})
    elif a=='stoss':
        D.update({'upperarm01.R':(z(6,18,30,14,-12,-14,-4,0),0,0),'lowerarm01.R':(z(20,48,62,70,78,74,44,14),0,0),'spine03':(z(0,-3,-5,6,16,16,9,3),0,0),'spine02':(z(0,-3,-4,3,9,9,5,1),z(-4,-12,-20,-4,16,18,10,3),0),'neck01':(z(0,3,5,-5,-14,-14,-8,-2),z(3,10,16,3,-13,-14,-8,-2),0),'upperarm01.L':(z(-6,-18,-26,-34,-44,-40,-20,-6),0,0),'lowerarm01.L':(z(-8,-26,-40,-40,-34,-30,-18,-6),0,0)})
    elif a=='schuss':
        w=st.get('dreh',-36); q=z(.45,.9,1,1,1,.95,.7,.3); r=z(0,0,0,1,.7,.35,.1,0); D={'spine03':(-3*q-4*r,w*.36*q,0),'spine02':(-2*q-4*r,w*.36*q,0),'spine01':(-3*r,w*.28*q,0),'neck01':(3*q+4*r,-w*.7*q,0),'upperleg01.L':(-8*q,0,0),'lowerleg01.L':(12*q,0,0),'upperleg01.R':(6*q,0,0),'lowerleg01.R':(5*q,0,0)}
        if st.get('pistole'): D.update({'upperarm01.R':(st.get('hoch',-50)*q-9*r,0,0),'lowerarm01.R':(st.get('ell',20)*q-10*r,0,0),'upperarm01.L':(10*q,0,0)})
        k['blitz']=f==3
    elif a=='schlag':
        D.update({'upperarm01.R':(z(-14,-10,4,-50,-84,-66,-30,-8),0,0),'lowerarm01.R':(z(-60,-92,-104,-54,-8,-40,-50,-16),0,0),'spine02':(z(0,-3,-5,4,10,8,4,1),z(-5,-14,-22,0,20,16,8,2),0),'neck01':(0,z(4,11,17,0,-15,-12,-6,-2),0),'upperarm01.L':(z(-20,-36,-44,-36,-22,-26,-20,-6),0,0),'lowerarm01.L':(z(-40,-70,-80,-78,-66,-60,-36,-10),0,0)})
    return D,k
def treffer(p,f,st): z=lambda *L: L[f]; b=st.get('beid'); D={'spine03':(z(-9,-13,-6),0,0),'spine02':(z(-7,-10,-4),z(10,16,7),z(3,6,2)),'neck01':(z(14,10,3),z(-8,-10,-3),0),'upperleg01.L':(z(-8,-14,-7),0,0),'lowerleg01.L':(z(12,24,12),0,0),'upperleg01.R':(z(4,-4,-2),0,0),'lowerleg01.R':(z(10,22,10),0,0)}; D.update({} if b else {'upperarm01.L':(z(-20,-34,-14),0,z(10,16,6)),'lowerarm01.L':(z(-30,-46,-20),0,0),'upperarm01.R':(z(-8,-16,-6),0,z(-8,-12,-4))}); return D,{}
def fall(p,f,st):
    z=lambda *L: L[f]; b=st.get('beid'); D={'upperleg01.L':(z(-14,-34,-46,-34,-14,-4,-3,-3),0,z(0,0,0,0,2,4,5,5)),'lowerleg01.L':(z(24,60,84,74,42,16,5,4),0,0),'upperleg01.R':(z(-8,-24,-34,-22,-10,-6,-8,-8),0,0),'lowerleg01.R':(z(20,56,80,72,44,20,10,9),0,0),'spine03':(z(8,14,12,4,-4,-2,0,0),0,0),'spine02':(z(6,10,8,2,-4,-2,0,0),z(4,8,10,8,6,5,5,5),0),'neck01':(z(12,16,8,-6,-14,-6,0,2),z(0,6,14,24,34,40,42,42),0),'foot.L':(z(-5,0,10,24,36,42,44,44),0,0),'foot.R':(z(-5,0,10,24,36,42,44,44),0,0)}
    if not b: D.update({'upperarm01.L':(z(-14,-36,-62,-92,-122,-146,-152,-152),0,z(4,8,14,16,16,14,14,14)),'lowerarm01.L':(z(-20,-36,-44,-36,-24,-18,-16,-16),0,0),'upperarm01.R':(z(-6,-14,-22,-26,-18,-4,2,2),0,z(-4,-10,-18,-26,-30,-30,-30,-30)),'lowerarm01.R':(z(0,-6,-10,-8,0,8,10,10),0,0)})
    return D,dict(kipp=(z(5,14,30,50,68,78,81,81),0,0),mitte=z(0,.05,.12,.25,.4,.5,.55,.55))
def stand(p,f,st):
    b=math.sin(2*math.pi*f/6); c=math.cos(2*math.pi*f/6); k=st.get('atem',1.); D={'spine03':(.7*b*k,.6*c,0),'spine02':(.9*b*k,0,0),'neck01':(-1.2*b*k,1.6*c*k,0),'clavicle.L':(0,0,.9*b*k),'clavicle.R':(0,0,-.9*b*k),'upperarm01.L':(0 if st.get('beid') else 1.2*c*k,0,0)}; return D,{}
def folge(p,st):
    R=[]
    for a,n in enumerate(NB):
        for f in range(n): R.append((a,f)+({0:lambda:stand(p,f,st),1:lambda:lauf(p,f/n,st),2:lambda:angriff(p,f,st),3:lambda:treffer(p,f,st),4:lambda:fall(p,f,st)}[a]()))
    return R
def saeubern(p,R): n=len(p.T); p.krumen([(D,{x:y for x,y in k.items() if x!='blitz'}) for a,f,D,k in R if (a,f) in((1,2),(1,7),(2,2),(2,5),(3,1),(4,3),(4,7))]); print('Krumen',n-len(p.T))
def leuchten(o,A,ort,farbe,boden,richt):
    for i,d in enumerate(richt):
        a=-(1-d)*math.pi/4; ca,sa=math.cos(a),math.sin(a); X=ca*ort[0]+sa*ort[1]; Y=-sa*ort[0]+ca*ort[1]; x=X*MASS+AX; y=AY-((ort[2]-boden)*.8660254+Y*.5)*MASS; g=np.exp(-((np.mgrid[:H,:B][1]-x)**2+(np.mgrid[:H,:B][0]-y)**2)/(2*3.0**2)); g2=np.exp(-((np.mgrid[:H,:B][1]-x)**2+(np.mgrid[:H,:B][0]-y)**2)/(2*8.5**2))*.32; g=np.clip(g*1.3+g2,0,1)[...,None]; q=o[i].astype(float)/255; al=q[...,3:]+(1-q[...,3:])*g; c=(q[...,:3]*q[...,3:]*(1-g)+np.array(farbe)*g*1.0)/np.maximum(al,1e-4); o[i]=(np.concatenate([np.clip(c,0,1),al],2)*255+.5).astype(np.uint8)
    return o
def satz(datei,name,st,ordner='/home/claude/figur/satz/',nur=None):
    p=Puppe(datei); R=folge(p,st); saeubern(p,R); Q=np.zeros((len(R),8,H,B,4),np.uint8); t=time.time()
    for j,(a,f,D,k) in enumerate(R):
        if nur and (a,f) not in nur: continue
        bl=k.pop('blitz',False); P,HP,m=p.stelle(D,**k); o=entwickeln(blitz(P,p.T,p.F,HP,p.HF,p.boden)); Q[j]=leuchten(o,None,m,st.get('blitzfarbe',(1,.86,.55)),p.boden,range(8)) if bl else o
    print(name,'%.0fs'%(time.time()-t),flush=True)
    if nur: return Q
    packen(Q,name,ordner)
def packen(Q,name,ordner,nb=NB,tempo=TEMPO,**mehr):
    """Q[Bild,Richtung] -> Bilderbogen; Reihenfolge je Bewegung: Richtung, dann Bild"""
    os.makedirs(ordner,exist_ok=True); F=[]; an={}; o=0; j=0
    for a,n in enumerate(nb): an[str(a)]=o; F+=[Q[j+f,d] for d in range(8) for f in range(n)]; o+=8*n; j+=n
    r=[]
    for f in F: k=f[...,3]>11; ys=np.where(k.any(1))[0]; xs=np.where(k.any(0))[0]; r.append((xs[0],ys[0],xs[-1]+1,ys[-1]+1))
    for W in(2048,2560,3072,3400,3700,4096):
        x=y=h=0; pos={}
        for i in sorted(range(len(F)),key=lambda i:-(r[i][3]-r[i][1])):
            w,hh=r[i][2]-r[i][0]+2,r[i][3]-r[i][1]+2
            if x+w>W: x=0; y+=h; h=0
            pos[i]=(x,y); x+=w; h=max(h,hh)
        if y+h<=W*1.12: break
    A=np.zeros((y+h,W,4),np.uint8); L=[]
    for i,f in enumerate(F): a,b,c,e=r[i]; X,Y=pos[i]; A[Y:Y+e-b,X:X+c-a]=f[b:e,a:c]; L.append([int(v) for v in(X,Y,c-a,e-b,a-AX,b-AY)])
    cv2.imwrite(f'{ordner}{name}.webp',A[...,[2,1,0,3]],[cv2.IMWRITE_WEBP_QUALITY,93]); json.dump({'an':an,'n':nb,'t':tempo,'f':L,**mehr},open(f'{ordner}{name}.json','w'),separators=(',',':')); print(name,W,y+h,os.path.getsize(f'{ordner}{name}.webp')//1024,'KB',flush=True)
