"""Bewegungen fuer Schrottkrabbe und Wachdrohne: Beine finden ihren Tritt selbst (Zwei-Glieder-Loesung)"""
from spiel import *; import spiel
E_=lambda v: v/(np.linalg.norm(v)+1e-12)
def dreh(R,g,t=(0,0,0)): q=np.eye(4); q[:3,:3]=R; q[:3,3]=np.array(g)-R@np.array(g)+np.array(t); return q
def ax(a,w): a=E_(np.array(a,float)); w=math.radians(w); K_=np.array([[0,-a[2],a[1]],[a[2],0,-a[0]],[-a[1],a[0],0]]); return np.eye(3)+math.sin(w)*K_+(1-math.cos(w))*K_@K_
def rahm(a,n): a=E_(a); n=E_(n-(n@a)*a); return np.stack([a,n,np.cross(a,n)],1)
class Untier:
    def __init__(s,n):
        z=np.load(f'/home/claude/figur/puppen/{n}.npz'); s.z=z; j=json.load(open(f'/home/claude/figur/puppen/{n}.json')); s.kette=j.get('kette',[]); s.gl=j['glieder']; s.G={k:np.array(v) for k,v in j['G'].items()}; s.bein={k:{a:np.array(b) for a,b in v.items()} for k,v in j['bein'].items()}; s.P,s.T,s.F,s.HP,s.HF=[z[k] for k in('P','T','F','HP','HF')]; s.W=z['W'].argmax(1); s.HW=z['HW'].argmax(1) if len(z['HW']) else np.zeros(0,int); s.boden=float(z['boden']); s.n=n
    def stelle(s,leib,fuss,arm={},knie=1.):
        """leib: 4x4; fuss: Bein->Zielpunkt; arm: Glied->3x3 um sein Gelenk"""
        M={'leib':leib}
        for b,v in s.bein.items():
            h,k,f=v['h'],v['k'],v['f']; H=(leib@np.append(h,1))[:3]; F=np.array(fuss.get(b,f),float); a,c=np.linalg.norm(k-h),np.linalg.norm(f-k); D=F-H; L=np.clip(np.linalg.norm(D),abs(a-c)+.01,a+c-.004); d=E_(D); F=H+d*L; ca=(a*a+L*L-c*c)/(2*a*L); au=F-H; au[2]=0; auf=np.array(v['pol'],float) if 'pol' in v else np.array([0,0,1.])*knie+E_(au)*.12; auf=E_(auf-(auf@d)*d); K_=H+d*a*ca+auf*a*math.sqrt(max(0,1-ca*ca)); n0=np.cross(k-h,f-k); n1=np.cross(K_-H,F-K_)
            R=rahm(K_-H,n1)@rahm(k-h,n0).T; m=np.eye(4); m[:3,:3]=R; m[:3,3]=H-R@h; M[b+'m']=m; R=rahm(F-K_,n1)@rahm(f-k,n0).T; m=np.eye(4); m[:3,:3]=R; m[:3,3]=K_-R@k; M[b+'p']=m
        for g in('SL','SR'):
            if g+'a' in s.gl: M[g+'a']=leib@dreh(arm.get(g+'a',np.eye(3)),s.G[g+'a']); M[g+'h']=M[g+'a']@dreh(arm.get(g+'h',np.eye(3)),s.G[g+'h']); M[g+'d']=M[g+'h']@dreh(arm.get(g+'d',np.eye(3)),s.G[g+'d'])
        for g,eltern in s.kette: M[g]=M[eltern]@dreh(arm.get(g,np.eye(3)),s.G[g])
        T=np.stack([M[g] for g in s.gl]); f=lambda P,w: np.einsum('nij,nj->ni',T[w][:,:3,:3],P)+T[w][:,:3,3]
        P=f(s.P,s.W).astype(np.float32); P[:,2]=np.maximum(P[:,2],.001); HP=s.HP
        if len(HP): HP=(np.einsum('nij,nkj->nki',T[s.HW][:,:3,:3],HP)+T[s.HW][:,None,:3,3]).astype(np.float32); HP[...,2]=np.maximum(HP[...,2],.001)
        return P,HP,M
def krabbe(u,a,f):
    z=lambda *L: L[f]; c=u.G['leib']; F={b:v['f'].copy() for b,v in u.bein.items()}; arm={}; X=(1,0,0); Y=(0,1,0); Zz=(0,0,1); auf=lambda g,w: ax(np.cross([-.36*(1 if g=='SL' else -1),-1,-.16],Zz),-w)
    if a==0: t=2*math.pi*f/6; L=dreh(ax(X,1.2*math.sin(t))@ax(Y,.8*math.cos(t)),c,(0,0,.010*math.sin(t))); arm={'SLd':auf('SL',9+7*math.sin(t)),'SRd':auf('SR',9-7*math.sin(t)),'SLa':ax(Zz,3*math.sin(t)),'SRa':ax(Zz,-3*math.cos(t))}
    elif a==1:
        t=f/10; L=dreh(ax(Y,2.2*math.sin(2*math.pi*t))@ax(Zz,2*math.cos(2*math.pi*t)),c,(.012*math.sin(2*math.pi*t),0,.035+.016*math.cos(4*math.pi*t)))
        for b in F:
            q=(t+(.5 if (int(b[1])+(b[0]=='L'))%2 else 0)+.06*int(b[1]))%1; A=.24
            if q<.55: F[b][1]+=-A+2*A*q/.55
            else: r=(q-.55)/.45; F[b][1]+=A-2*A*(.5-.5*math.cos(math.pi*r)); F[b][2]+=.15*math.sin(math.pi*r)
        arm={'SLa':ax(X,-7+3*math.sin(2*math.pi*t)),'SRa':ax(X,-7-3*math.sin(2*math.pi*t)),'SLd':auf('SL',12),'SRd':auf('SR',12)}
    elif a==2:
        h=z(.3,.8,1,.5,-.2,-.25,-.1,0); v=z(0,.06,.09,-.10,-.26,-.24,-.12,-.03); L=dreh(ax(X,-15*h),c,(0,v,.07*max(h,0)+.03)); o=z(14,28,34,30,4,-4,4,8); s_=z(-14,-34,-44,-10,16,14,6,0); w=z(4,12,18,2,-14,-13,-6,0); arm={'SLa':ax(Zz,w)@ax(X,s_),'SRa':ax(Zz,-w)@ax(X,s_),'SLh':ax(X,z(0,-6,-10,4,14,12,5,0)),'SRh':ax(X,z(0,-6,-10,4,14,12,5,0)),'SLd':auf('SL',o),'SRd':auf('SR',o)}
        for b in('L0','R0'): F[b]=F[b]+np.array([0,v*.6,.16*max(0,h)])
    elif a==3: k=z(1,.8,.35); L=dreh(ax(X,-10*k)@ax(Y,9*k),c,(.03*k,.12*k,-.06*k)); arm={'SLa':ax(Zz,-16*k)@ax(X,-20*k),'SRa':ax(Zz,16*k)@ax(X,-20*k),'SLd':auf('SL',26*k),'SRd':auf('SR',26*k)}
    else:
        k=z(.12,.35,.62,.85,1,.97,1,1); L=dreh(ax(Y,17*k)@ax(X,-6*k),c,(.03*k,.04*k,-.235*k))
        for b in F: r=1+.10*k*(1 if int(b[1])%2 else -1.6); h=u.bein[b]['h']; F[b][:2]=h[:2]+(F[b][:2]-h[:2])*r; F[b][2]+=(.02+.10*(int(b[1])==1 and b[0]=='L'))*k
        arm={'SLa':ax(X,24*k),'SRa':ax(X,20*k)@ax(Zz,14*k),'SLd':auf('SL',18*k),'SRd':auf('SR',5*k)}
    return L,F,arm,[]
def drohne(u,a,f):
    z=lambda *L: L[f]; c=u.G['leib']; F={b:v['f'].copy() for b,v in u.bein.items()}; X=(1,0,0); Y=(0,1,0); Zz=(0,0,1); bl=[]
    if a==0: t=2*math.pi*f/6; L=dreh(ax(X,1.1*math.sin(t))@ax(Zz,2.6*math.cos(t)),c,(0,0,.018*math.sin(t)))
    elif a==1:
        t=f/10; L=dreh(ax(X,4+2*math.sin(6*math.pi*t))@ax(Y,3*math.sin(2*math.pi*t)),c,(.03*math.sin(2*math.pi*t),0,-.05+.03*math.cos(6*math.pi*t)))
        for i,b in enumerate(sorted(F)):
            q=(t+i/3)%1; A=.30
            if q<.64: F[b][1]+=-A+2*A*q/.64
            else: r=(q-.64)/.36; F[b][1]+=A-2*A*(.5-.5*math.cos(math.pi*r)); F[b][2]+=.26*math.sin(math.pi*r)
    elif a==2: k=z(.5,1,1,1,1,.7,.4,.1); r=z(0,0,0,1,.55,.9,.3,0); L=dreh(ax(X,7*k-7*r)@ax(Zz,z(0,0,0,-3,0,3,0,0)),c,(0,.10*r-.05*k,-.10*k)); bl=[-1] if f==3 else ([1] if f==5 else [])
    elif a==3: k=z(1,.75,.3); L=dreh(ax(Y,11*k)@ax(X,-9*k),c,(.08*k,.12*k,-.06*k))
    else:
        k=z(.05,.18,.40,.68,.95,1,.96,1); L=dreh(ax(Y,-23*k)@ax(X,13*k),c,(-.10*k,-.10*k,-1.02*k))
        for b in F: F[b][:2]*=1+.26*k
    return L,F,{},[u_mund(s_) for s_ in bl]
def u_mund(s_): return np.array([0,0,1.52])+np.array([s_*.27,-.86,-.345])
def satz_untier(n,name,ordner='/home/claude/figur/satz/',nur=None,tempo=None,blitzfarbe=(1,.86,.55)):
    u=Untier(n); R=[(a,f) for a,k in enumerate(NB) for f in range(k)]; Q=np.zeros((len(R),8,H,B,4),np.uint8); t=time.time()
    for j,(a,f) in enumerate(R):
        if nur and (a,f) not in nur: continue
        L,F,arm,bl=globals()[n](u,a,f); P,HP,M=u.stelle(L,F,arm); Q[j]=entwickeln(blitz(P,u.T,u.F,HP,u.HF,0.))
        for m in bl: Q[j]=leuchten(Q[j],None,(M['leib']@np.append(m,1))[:3],blitzfarbe,0.,range(8))
    print(name,'%.0fs'%(time.time()-t),flush=True)
    if nur: return Q
    packen(Q,name,ordner,tempo=tempo or TEMPO)
if __name__=='__main__':
    for x in sys.argv[1:]: satz_untier(x,x+'_0')
