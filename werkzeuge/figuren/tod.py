"""Sterbeboegen: python3 tod.py name ...   -> satz/<name>_t.webp/json
Monster: Bewegung 4 neu (14 Bilder: Schlag, Taumeln, auf den Ruecken, Zucken). Menschen: Bewegung 5 = rueckwaerts umgerissen (12 Bilder)."""
from untier import *; import saetze
X,Y,Zz=(1,0,0),(0,1,0),(0,0,1); NT=14
def g(L,f): return L[min(f,len(L)-1)]
#        0    1    2    3    4    5     6     7     8    9    10   11   12   13
ROLL =[ -10, -22, -16,  14,  44,  88, 132, 168, 188, 181, 183, 180, 181, 180]
HOP  =[ .04, .10, .03,   0, .10, .24, .26, .12,   0, .035,  0,   0,   0,   0]
KRUM =[ -.3, -.5, -.2, -.3, -.4, -.5, -.2,  .2, .55, .45, .85, .70, 1.0, .95]   # -1 gespreizt, 1 eingekrallt
def sterben(name,u,f):
    r=g(ROLL,f); hop=g(HOP,f); k=g(KRUM,f); w=max(0,min(1,(r-20)/150)); c=u.G['leib']; F={}; arm={}; z=lambda *L: L[f] if f<len(L) else L[-1]
    zuck=z(0,0,0,0,0,0,0,0,0,0,.5,-.35,.12,0)
    vier=name in('jaguar','affe','nebelhund')
    if vier: r=min(r,180)*96/180 if r>0 else r*.6
    for b,v in u.bein.items():
        h,f0=v['h'],v['f']; s=1 if b[0]=='L' else -1; i=int(b[1]); lang=np.linalg.norm(f0-h)
        if vier: ziel=h+np.array([s*.02,(-.34 if i==0 else .34)+.06*zuck*(1 if i else -1)*s,-(.60+.05*zuck*s)])*(lang/.75); F[b]=(1-w)*f0+w*ziel; continue
        if name=='goldfalke': ziel=h+np.array([s*.05,-.26+.10*zuck*s,-.30-.05*zuck]); F[b]=(1-w)*f0+w*ziel; continue
        if name in('molch','kaiman'): ziel=h+np.array([s*(.30-.10*k),(-.10 if i==0 else .10)+.05*zuck*s,-.16-.10*k-.05*zuck]); F[b]=(1-w)*f0+w*ziel; continue
        aus=f0-h; ein=np.array([aus[0]*(.34+.10*((i+(s>0))%2)),aus[1]*.45+.05*s*zuck,-abs(lang)*(.62+.10*((i*2+(s>0))%3))]); weit=np.array([aus[0]*1.12,aus[1]*1.15,aus[2]*.55])
        q=max(0,k); p=max(0,-k); F[b]=h+aus*(1-q-p)+ein*q+weit*p
    q=max(0,k)
    if name=='krabbe':
        auf=lambda g_,w_: ax(np.cross([-.36*(1 if g_=='SL' else -1),-1,-.16],Zz),-w_); o=z(30,40,34,30,36,42,40,30,20,16,4,14,2,3)
        arm={'SLa':ax(Zz,z(-20,-34,-24,-10,-24,-34,-30,-10,10,14,26,20,28,28))@ax(X,-24*(1-w)+20*w),'SRa':ax(Zz,-z(-20,-34,-24,-10,-24,-34,-30,-10,10,14,20,24,22,22))@ax(X,-24*(1-w)+12*w),'SLd':auf('SL',o),'SRd':auf('SR',o+4*zuck)}
    elif name=='goldfalke':
        d=lambda o,h,v: {'FL1':ax(Y,-o)@ax(X,v),'FR1':ax(Y,o)@ax(X,v),'FL2':ax(Y,-h),'FR2':ax(Y,h)}
        arm={'K':ax(Zz,z(20,34,20,0,-20,-30,-30,-34,-38,-34,-36,-32,-36,-36))@ax(X,14*w),'U':ax(X,z(20,30,24,20,24,28,26,24,26,20,24,18,20,20)),'T1':ax(X,-10*w),**d(z(20,40,46,30,10,-10,-22,-26,-30,-24,-30,-26,-30,-30)+6*zuck,z(10,30,20,-4,-20,-26,-30,-20,-26,-16,-26,-20,-26,-26)+10*zuck,4)}
    else:
        kop=z(-14,-26,-18,6,18,26,18,8,14,8,14,10,13,12); arm={'K':ax(X,kop*(.6 if name in('kaiman','molch') else 1))@ax(Zz,z(16,26,14,-8,-18,-22,-16,-10,14,18,20,24,22,22)*(1.2 if vier else .8)),'U':ax(X,z(14,26,20,10,14,24,26,22,24,16,22,14,18,18))}
        if name=='skorpion': T=[(20,24,10,0,-10,-20,-30,-40,-44,-40,-46,-44,-46,-46),(16,20,8,-6,-16,-26,-34,-44,-48,-42,-50,-46,-50,-50),(20,26,10,-6,-14,-24,-30,-36,-44,-36,-46,-38,-44,-44)]; arm.update({'T%d'%(i+1):ax(X,z(*t))@ax(Zz,8*w*(i+1)) for i,t in enumerate(T)})
        else: s_=z(16,26,8,-14,-26,-16,6,20,14,20,24,16,22,20); arm.update({'T%d'%i:ax(Zz,s_*(.7 if i==1 else 1)*(1 if i%2 or name in('kaiman','molch') else .6)) for i in(1,2,3)})
    arm={k_:v for k_,v in arm.items() if k_ in dict(u.kette) or k_[0]=='S'}
    P,HP,M=u.stelle(np.eye(4),F,arm)
    R=ax(Zz,z(0,-4,-8,-6,2,10,16,20,22,22,22,22,22,22))@ax(X,z(-10,-16,-8,4,6,0,-4,-2,0,0,0,0,0,0))@ax(Y,r+4*zuck)
    P=(P-c)@R.T; bo=np.percentile(P[:,2],.4 if not vier else .8); wo=np.array([z(0,.05,.07,.06,.10,.16,.20,.22,.22,.22,.22,.22,.22,.22),z(.05,.13,.15,.12,.10,.08,.06,.05,.05,.05,.05,.05,.05,.05),hop-bo]); P=P+wo; P[:,2]=np.maximum(P[:,2],.001)
    if len(HP): HP=(HP-c)@R.T+wo; HP[...,2]=np.maximum(HP[...,2],.001); HP=HP.astype(np.float32)
    return P.astype(np.float32),HP
def ruecken(p,f,st):
    """rueckwaerts umgerissen, Arme fliegen hoch, bleibt mit ausgebreiteten Armen auf dem Ruecken liegen"""
    z=lambda *L: L[f]; b=st.get('beid')
    D={'spine03':(z(-10,-18,-16,-8,0,4,2,-3,-1,0,0,0),0,0),'spine02':(z(-10,-18,-14,-4,6,8,2,-4,0,0,0,0),z(4,8,10,10,8,6,5,4,4,4,4,4),0),'neck01':(z(16,26,12,-10,-26,-24,-4,10,4,6,4,5),z(0,-6,-12,-14,-10,2,14,24,30,32,33,33),0),
     'upperleg01.L':(z(-6,-20,-44,-66,-70,-58,-40,-24,-16,-14,-12,-12),0,z(0,2,4,6,8,8,8,8,8,8,8,8)),'lowerleg01.L':(z(10,24,46,64,70,66,60,48,40,34,32,32),0,0),'upperleg01.R':(z(2,-4,-20,-44,-58,-50,-30,-14,-6,-7,-5,-5),0,z(0,-2,-4,-6,-7,-8,-9,-9,-9,-9,-9,-9)),'lowerleg01.R':(z(14,26,34,44,52,48,34,18,8,10,7,7),0,0)}
    if not b: D.update({'upperarm01.L':(z(-16,-50,-84,-110,-128,-140,-148,-152,-150,-152,-150,-150),0,z(8,18,28,34,36,36,34,32,32,32,32,32)),'lowerarm01.L':(z(-20,-34,-40,-30,-20,-18,-16,-14,-14,-20,-14,-14),0,0),'upperarm01.R':(z(-10,-34,-56,-58,-44,-26,-12,-4,0,-4,0,0),z(0,0,-6,-18,-34,-50,-62,-68,-70,-70,-70,-70),z(-8,-20,-34,-42,-46,-44,-42,-40,-40,-40,-40,-40)),'lowerarm01.R':(z(-10,-24,-26,-12,0,8,14,18,20,14,20,20),0,0)})
    else: D.update({'upperarm01.R':(z(-6,-16,-24,-22,-14,-8,-4,0,0,0,0,0),z(0,6,16,30,46,58,66,70,70,70,70,70),z(-4,-10,-18,-26,-32,-36,-38,-40,-40,-40,-40,-40)),'lowerarm01.R':(z(0,-6,-8,0,6,12,16,20,20,16,20,20),0,0),'upperarm01.L':(z(-10,-34,-60,-84,-104,-120,-134,-146,-150,-150,-150,-150),0,z(4,10,14,18,20,20,20,20,20,20,20,20)),'lowerarm01.L':(z(-6,-16,-22,-24,-20,-18,-16,-14,-14,-20,-14,-14),0,0)})
    return D,dict(kipp=(z(-3,-9,-20,-36,-54,-70,-82,-87,-84,-87,-86,-86),0,0),mitte=z(0,.03,.08,.18,.3,.42,.5,.55,.55,.55,.55,.55),heb=z(0,.02,.05,.07,.05,.02,0,0,0,0,0,0))
def bauch(u):
    """Das Bauchblech der Krabbe zeigt mit der Rueckseite nach aussen und bekaeme kein Licht: umdrehen"""
    P,T=u.P,u.T.copy(); nn=np.cross(P[T[:,1]]-P[T[:,0]],P[T[:,2]]-P[T[:,0]]); c=P[T].mean(1); m=(c[:,2]<.43)&(nn[:,2]>0)&(np.abs(c[:,0])<.40)&(np.abs(c[:,1])<.34)&(u.W[T[:,0]]==u.gl.index('leib')); T[m]=T[m][:,::-1]; return T
def zeige(Q,name,richt=(1,3,6)):
    R=[]
    for d in richt:
        r=[]
        for q in Q[:,d]: a=q[70:300,50:300,3:]/255.; r.append((np.array([62,60,56])*(1-a)+q[70:300,50:300,:3]*a).astype(np.uint8))
        R.append(np.hstack(r))
    I=np.vstack(R); cv2.imwrite(f'/tmp/tod_{name}.jpg',cv2.resize(I,None,fx=.5,fy=.5,interpolation=cv2.INTER_AREA)[...,::-1],[1,88])
def mache(n,nur=None):
    t=time.time(); mon=os.path.exists(f'/home/claude/figur/puppen/{n[:-2]}.json')
    if mon and n!='drohne_0':
        u=Untier(n[:-2]); 
        if n=='krabbe_0': u.T=bauch(u)
        L=range(NT) if nur is None else nur; Q=np.stack([entwickeln(blitz(P,u.T,u.F,HP,u.HF,0.)) for P,HP in(sterben(n[:-2],u,f) for f in L)]); a=4; nb=NT; te=17.
    else:
        pu,st=saetze.S[n]; p=Puppe(f'/home/claude/figur/puppen/{pu}.npz'); R=[ruecken(p,f,st) for f in range(12)]; p.krumen([(D,dict(k)) for D,k in(R[3],R[7],R[11])]); L=range(12) if nur is None else nur
        Q=np.stack([entwickeln(blitz(P,p.T,p.F,HP,p.HF,p.boden)) for P,HP,m in(p.stelle(R[f][0],**R[f][1]) for f in L)]); a=5; nb=12; te=15.
    print(n,'%.0fs'%(time.time()-t),flush=True); zeige(Q,n)
    if nur is None: packen(Q,n+'_t','/home/claude/figur/satz/',[nb],[te]); j=json.load(open(f'/home/claude/figur/satz/{n}_t.json')); j['an']={str(a):0}; json.dump(j,open(f'/home/claude/figur/satz/{n}_t.json','w'),separators=(',',':'))
if __name__=='__main__':
    nur=None; N=[]
    for x in sys.argv[1:]:
        if x.startswith('-'): nur=[int(q) for q in x[1:].split(',')]
        else: N.append(x)
    for x in N: mache(x,nur)
