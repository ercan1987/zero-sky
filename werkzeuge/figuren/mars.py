"""Der Anzug aus Tiefhall an der 3D-Spielfigur. python3 mars.py m|w -> d3/<g>3.blend (nur Koerper, Kopf und Anzug, alle Teile heissen mars*)"""
import sys; from d3teile import *
WEISS,GRAU,SIGNAL='#c4bfb2','#2c3033','#c2462b'
def keramik(n,farbe=WEISS,dreck=.22,rau=.36):
    s=K.Mat(n); c=s.misch(s.rampe(s.rausch(5,5),.3,.75),farbe,'#aaa597' if farbe==WEISS else farbe); c=s.misch(s.rechne('MULTIPLY',s.rampe(s.rausch(34,9,.8,1.6),.60,.70),.40),c,'#6f6a60'); c=s.misch(s.rechne('MULTIPLY',s.kanten(.53,.60),.45),c,'#5d5a54'); c=s.dreck(c,dreck,'#4a443b')
    return s.aus(c,s.rechne('ADD',rau,s.rechne('MULTIPLY',s.rausch(12,6),.22)),0,s.rausch(60,4),.10,.0008)
def gewebe(n,farbe,dunkel,web=640,dreck=.25,stepp=0.):
    s=K.Mat(n); c=s.misch(s.rampe(s.rausch(4,6),.3,.75),farbe,dunkel); h=s.rechne('MULTIPLY',s.rausch(web,1),.5)
    if stepp: # Steppnaehte quer: haelt die Waermeschicht
        w=s.add('ShaderNodeTexWave',wave_type='BANDS',bands_direction='Z',wave_profile='SIN'); w.inputs['Scale'].default_value=stepp; w.inputs['Distortion'].default_value=.5; w.inputs['Detail'].default_value=0; s.link(s.koord(),w.inputs['Vector']); q=s.rampe(w.outputs[1],0,.30); c=s.misch(s.rechne('MULTIPLY',s.rechne('SUBTRACT',1,q),.75),c,'#4d4a44'); h=s.rechne('ADD',h,s.rechne('MULTIPLY',q,1.4))
    return s.aus(s.dreck(c,dreck,'#463f36'),.82,0,h,.5,.0022)
# --- feines Netz vom Koerper, in Ruhelage (A) und Pose (B)
def feinnetz(L,stufen=2):
    r=REG[:13380]; A,B=L.A[:13380].copy(),L.B[:13380].copy(); F=[list(map(int,dict.fromkeys(q))) for q in FV if (q<13380).all()]; ok=np.isin(r,[2,3,4,5,7,8,9])|((r==1)&(A[:,2]<L.J['neck01____head'][2]+.02)); F=[f for f in F if ok[f].all()]
    def glaetten(X,F,n,fest):
        E=np.array([(a,b) for f in F for a,b in zip(f,f[1:]+f[:1])]); E=np.concatenate([E,E[:,::-1]]); z=np.bincount(E[:,0],minlength=len(X)); z[z==0]=1
        for i in range(n):
            q=np.stack([np.bincount(E[:,0],X[E[:,1],k],minlength=len(X)) for k in range(3)],1)/z[:,None]; X=np.where(fest[:,None],X,X+(q-X)*(.55 if i%2==0 else -.53)) if n>0 else X
        return X
    kn=np.bincount([a for f in F for a in f],minlength=13380)==0; B0_=B; B=glaetten(B,F,60,kn)
    X=np.concatenate([A,B],1)
    for _ in range(stufen):
        ek={}; neu=[]; n=len(X); G=[]
        def mi(a,b):
            k=(min(a,b),max(a,b))
            if k not in ek: ek[k]=n+len(neu); neu.append((X[a]+X[b])/2)
            return ek[k]
        for f in F:
            c=[mi(a,b) for a,b in zip(f,f[1:]+f[:1])]; m=n+len(neu); neu.append(X[f].mean(0)); k=len(f)
            for i in range(k): G.append([f[i],c[i],m,c[i-1]])
        X=np.concatenate([X,np.array(neu)]); F=G
        X[:,3:]=glaetten(X[:,3:],F,10,np.zeros(len(X),bool))
    b=np.unique(np.concatenate(F)); inv=-np.ones(len(X),int); inv[b]=range(len(b)); X=X[b]; Q=inv[np.array(F)]; T=np.concatenate([Q[:,[0,1,2]],Q[:,[0,2,3]]]); return X[:,:3],X[:,3:],T
def nor(V,T):
    n=np.zeros_like(V); c=np.cross(V[T[:,1]]-V[T[:,0]],V[T[:,2]]-V[T[:,0]]); [np.add.at(n,T[:,j],c) for j in range(3)]; return n/(np.linalg.norm(n,axis=1,keepdims=True)+1e-12)
def schnitt(f,T):
    """Dreiecke an f=0 abschneiden: neue Punkte als (a,b,t), Rand bleibt eine glatte Linie"""
    neu={}; pts=[]; aus=[]; n=len(f); p=f>0; v=p[T].sum(1); aus=[tuple(t) for t in T[v==3]]
    def m(a,b):
        k=(min(a,b),max(a,b))
        if k not in neu: a_,b_=k; neu[k]=n+len(pts); pts.append((a_,b_,f[a_]/(f[a_]-f[b_])))
        return neu[k]
    for t in T[(v==1)|(v==2)]:
        t=list(map(int,t)); i=next(i for i in range(3) if p[t[i]]==(p[t].sum()==1)); a,b,c=t[i],t[(i+1)%3],t[(i+2)%3]
        if p[a]: aus.append((a,m(a,b),m(a,c)))
        else: x,y=m(a,b),m(a,c); aus+=[(x,b,c),(x,c,y)]
    return np.array(pts).reshape(-1,3),np.array(aus,int)
weich=lambda x:(lambda t:t*t*(3-2*t))(np.clip(x,0,1))
def smin(*F,k=.012):
    r=F[0]
    for g in F[1:]: h=np.clip(.5+.5*(g-r)/k,0,1); r=g*(1-h)+r*h-k*h*(1-h)
    return r
class Netz:
    def __init__(s,L): s.L=L; s.A,s.B,s.T=feinnetz(L); s.n=nor(s.B,s.T); s.na=nor(s.A,s.T); print('Feinnetz',len(s.A),len(s.T))
    def teil(s,name,f,mat,unten,dick,rund=.007,k=None,flach=0):
        """f: Abstand zum Rand in Metern (innen positiv). Der Rand rollt auf die Unterlage ab"""
        P,T=schnitt(f,s.T); ia,ib,t=P[:,0].astype(int),P[:,1].astype(int),P[:,2:3]; le=lambda X:np.concatenate([X,X[ia]*(1-t)+X[ib]*t]); B,n=le(s.B),le(s.n); F=np.concatenate([f,np.zeros(len(P))]); n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-9
        h=unten+dick*np.sqrt(np.clip(1-(1-np.clip(F/rund,0,1))**2,0,1)); V=B+n*h[:,None]; b=np.unique(T); inv=-np.ones(len(V),int); inv[b]=range(len(b)); me=bpy.data.meshes.new(name); me.from_pydata(V[b].tolist(),[],inv[T].tolist()); o=obj(name,me); glatt(o); me.materials.append(mat)
        if flach: m=mod(o,'DECIMATE'); m.ratio=flach
        if k: o['k']=k
        return o
def stiefel(L,N,s,u,hier,gu,ke,kg,si,me):
    """Stiefel: Fussform als Schale, darunter eine dicke Sohle aus dem eigenen Umriss"""
    fk=f'foot.{s}'; A=N.A; f=np.where(hier,smin(.022-u,u+.030,k=.001),-.05); N.teil('MStiefel',f,gu,.015,.004,.006,fk,.6)
    k=hier&(u<-.012)
    # Sohle im Rahmen des Fusses
    from scipy.spatial import ConvexHull
    R=L.dreh(fk); g=L.gel(fk); q=np.array([list(R.transposed()@(Vector(p)-g)) for p in (N.B+N.n*.016)[k]]); h=q[ConvexHull(q[:,:2]).vertices][:,:2]; c=h.mean(0); w=np.unwrap(np.arctan2(*(h-c).T[::-1])); n=48; ww=np.linspace(0,2*np.pi,n,endpoint=False)
    d=np.linalg.norm(np.diff(np.r_[h,h[:1]],axis=0),axis=1); t=np.r_[0,np.cumsum(d)]; hh=np.r_[h,h[:1]]; um=np.stack([np.interp(np.linspace(0,t[-1],n,endpoint=False),t,hh[:,i]) for i in(0,1)],1); um+=(um-c)/np.linalg.norm(um-c,axis=1)[:,None]*.003; zu=q[:,2].min()
    y0,y1=um[:,1].min(),um[:,1].max(); lg=y1-y0; fein=np.linspace(0,1,97)[:-1]; U=np.stack([np.interp(fein,np.linspace(0,1,n+1),np.r_[um[:,i],um[:1,i]]) for i in(0,1)],1); nr_=(U-c)/np.linalg.norm(U-c,axis=1)[:,None]
    ys=np.linspace(y0+.006,y1-.006,25); mx=np.array([(lambda v:(v.min()+v.max())/2)(U[abs(U[:,1]-y)<.012][:,0]) for y in ys]); hoch=lambda y:np.interp((y-y0)/lg,[0,.22,.42,.60,1],[.050,.058,.078,.112,.112])
    def haube(name,m,ab,von=-9,bis=9,ringe=14,dick=0):
        """glatte Stiefelkappe ueber dem Sohlenumriss; mit von/bis nur ein Streifen davon"""
        V=[]
        for j in range(ringe+1):
            p=j/ringe*math.pi/2; e=U+nr_*(.001+ab); sc=math.cos(p)**.62 if j<ringe else 0; sy=1-(1-sc)*.62; Y=c[1]+(e[:,1]-c[1])*sy; X=np.interp(Y,ys,mx); X=X+(e[:,0]-np.interp(e[:,1],ys,mx))*sc; V.append(np.stack([X,Y,zu+.012+(hoch(Y)-.012+ab)*math.sin(p)**.85],1))
        V=np.array(V); m_=V.shape[1]; V=V.reshape(-1,3); T=np.array([t for j in range(ringe) for i in range(m_) for t in((j*m_+i,j*m_+(i+1)%m_,(j+1)*m_+(i+1)%m_),(j*m_+i,(j+1)*m_+(i+1)%m_,(j+1)*m_+i))]); f=np.minimum(V[:,1]-y0-von,y0+bis-V[:,1])
        if von>-9 or bis<9:
            Q,T=schnitt(f,T); V=np.concatenate([V,V[Q[:,0].astype(int)]*(1-Q[:,2:])+V[Q[:,1].astype(int)]*Q[:,2:]]) if len(Q) else V
        b_=np.unique(T); inv=-np.ones(len(V),int); inv[b_]=range(len(b_)); me_=bpy.data.meshes.new(name); me_.from_pydata(V[b_].tolist(),[],inv[T].tolist()); o=obj(name,me_); o.location=g; o.rotation_euler=R.to_euler(); me_.materials.append(m)
        bearb(o,lambda b:(bmesh.ops.remove_doubles(b,verts=b.verts,dist=.0004),bmesh.ops.recalc_face_normals(b,faces=b.faces))); mod(o,'SOLIDIFY',thickness=dick,offset=-1) if dick else None; glatt(o,50); o['k']=fk
    haube('MStiefelF',gu,0); haube('MKappe',ke,.0045,-.1,.082,dick=.004); haube('MFerse',kg,.004,lg-.060,9.5,dick=.004)
    for y_ in(.112,.146): haube('MLasche',kg,.0045,y_,y_+.020,dick=.004)
    for name,zo,zd,m,aus in(('MSohle',zu+.022,.024,gu,.003),('MSohleR',zu+.024,.007,si if 0 else kg,.0045)):
        b=bmesh.new(); e=um+(um-c)/np.linalg.norm(um-c,axis=1)[:,None]*aus; o_=[b.verts.new((x,y,zo)) for x,y in e]; u_=[b.verts.new((x,y,zo-zd+(.010*max(0,(-(y-c[1])-.07)/.06) if zd>.02 else 0))) for x,y in e]
        for i in range(n): b.faces.new((o_[i-1],o_[i],u_[i],u_[i-1]))
        b.faces.new(o_); b.faces.new(u_[::-1]); bmesh.ops.triangulate(b,faces=[f for f in b.faces if len(f.verts)>4]); bmesh.ops.recalc_face_normals(b,faces=b.faces); me_=bpy.data.meshes.new(name); b.to_mesh(me_); b.free(); o=obj(name,me_); o.location=g; o.rotation_euler=R.to_euler(); me_.materials.append(m); mod(o,'BEVEL',width=.003,segments=1,limit_method='ANGLE'); glatt(o,40); o['k']=fk
    for i in range(9): # Profil
        y=np.linspace(um[:,1].min()+.02,um[:,1].max()-.02,9)[i]; xs=[np.interp(0,[0,1],[0,1])]; nah=um[abs(um[:,1]-y)<.02]; br_=np.ptp(nah[:,0])+.008; o=koerperform('MProfil','wuerfel',gu,(br_,.012,.010),g+R@Vector((nah[:,0].mean(),y,zu-.004+.010*max(0,(-(y-c[1])-.07)/.06))),R,.001); o['k']=fk
def anzug(L,frau):
    N=Netz(L); A,na=N.A,N.na; J=lambda k:L.J[k+'____head']; g=L.gel; x,y,z=A.T; ax=abs(x); sx=np.sign(x); S=lambda s:sx==(1 if s=='L' else -1); weit=lambda s:np.where(S(s),9.,-9.)
    def glied(a,b,vorn):
        d=b-a; l=np.linalg.norm(d); d=d/l; t=(A-a)@d; r=A-a-t[:,None]*d; R=np.linalg.norm(r,axis=1); v=np.array(vorn,float); v-=d*(v@d); v/=np.linalg.norm(v); return t,l-t,R,(r@v)/(R+1e-9)*.05
    we=gewebe('MWeiss','#b9b4a7','#a39e91',dreck=.28,stepp=11); gr=gewebe('MGrau','#33383b','#24282a',420,.3); ke=keramik('MKeramik'); kg=keramik('MGraphit',GRAU,.25,.42); si=keramik('MSignal',SIGNAL,.2,.4); gu=keramik('MGummi','#1f2325',.18,.62); li=K.licht('MLicht','#49e0d2',1.8); st=K.riemen('MGurt','#3a3d3e',.8); se=K.riemen('MSeil','#c9552a',.85); me=altblech('MStahl','#8b8f90',.12,.32); gl=K.glas('MGlas','#1c2b2c',.12)
    hals=J('neck01'); rumpf=np.isin; bein={};arm={};unt={};sch={}
    for s in'LR':
        q=1 if s=='L' else -1; bein[s]=glied(J(f'upperleg01.{s}'),J(f'lowerleg01.{s}'),(.35*q,-1,0)); sch[s]=glied(J(f'lowerleg01.{s}'),J(f'foot.{s}'),(.15*q,-1,0)); arm[s]=glied(J(f'upperarm01.{s}'),J(f'lowerarm01.{s}'),(q*.75,-.15,.9)); unt[s]=glied(J(f'lowerarm01.{s}'),J(f'wrist.{s}'),(q*.8,.1,.75))
    from scipy.spatial import cKDTree
    ti=cKDTree(L.A[:13380]).query(A)[1]; rg_=REG[:13380][ti]; istarm=np.isin(rg_,[4,5]); istbein=np.isin(rg_,[7,8,9]); istrumpf=np.isin(rg_,[1,2,3])
    # weiche Grenze zwischen Arm und Rumpf, damit Plattenraender dort nicht ausfransen
    E=np.concatenate([N.T[:,[0,1]],N.T[:,[1,2]],N.T[:,[2,0]]]); E=np.concatenate([E,E[:,::-1]]); zz_=np.bincount(E[:,0],minlength=len(A)); armw=istarm.astype(float)
    for _ in range(60): armw=armw*.4+.6*np.bincount(E[:,0],armw[E[:,1]],minlength=len(A))/zz_
    frei=(.42-armw)*.09; schw=J('upperarm01.L')[0]
    fern=lambda k,f:np.where(k,f,-.05)
    # --- Unterzug: grau an den Gelenken, weiss gesteppt dazwischen
    grenze=smin(.735-z,z-(J('foot.L')[2]+.012),*[fern(1,np.where(istarm&S(s),unt[s][1]-.012,.05)) for s in'LR'])
    knie=np.max([np.where(S(s)&istbein,.062-abs(sch[s][0]),-.05) for s in'LR'],0); ell=np.max([np.where(S(s)&istarm,.052-abs(unt[s][0]),-.05) for s in'LR'],0)
    bauch=smin(z-.215,.425-z+.25*np.clip(ax-.05,0,1),frei,k=.004); seite=smin(z-.35,.60-z,ax-.095,.045-abs(y-.0)*.7,frei,k=.004); innen=np.where(istbein|istrumpf,smin(.045-ax*.55,.10-z,z+.20),-.05); ache=np.where(z>.52,.045-np.minimum(np.linalg.norm((A-(J('upperarm01.L')+[-.02,0,-.075]))*[1,.7,1],axis=1),np.linalg.norm((A-(J('upperarm01.R')+[.02,0,-.075]))*[1,.7,1],axis=1))+.02,-.05)
    grau=np.max([knie,ell,bauch,seite,innen,ache,z-.700],0)
    with teil('mars'):
        N.teil('AnzugG',smin(grau,grenze,k=.001),gr,.007,.001,.004,flach=.32); N.teil('AnzugW',smin(-grau,grenze,k=.001),we,.007,.006,.009,flach=.40)
        # --- Keramik
        brust=np.where(z<.3,-.05,smin(frei,z-.455-.10*np.clip(ax-.07,0,1),.655-z-.30*np.clip(.06-ax,0,1)*1.2-.25*np.clip(ax-.09,0,1),.64*schw-ax,(-na[:,1]-.18)*.07,k=.02)); mitte=ax-.0045
        N.teil('MBrust',smin(brust,mitte,k=.004),ke,.012,.010,.009,'spine02',.45)
        N.teil('MSteg',smin(brust-.004,.012-ax,k=.004),kg,.010,.004,.004,'spine02',.45)
        ruecken=np.where(z<.3,-.05,smin(frei,z-.40,.655-z,.66*schw-ax,(na[:,1]-.15)*.07,k=.02)); N.teil('MRuecken',ruecken,ke,.012,.008,.009,'spine02',.4)
        for i,zz in enumerate((.405,.355,.305,.255)): # Bauchlamellen
            N.teil('AnzugL',np.where(istarm,-.05,smin(.0165-abs(z-zz-.10*np.clip(ax-.02,0,.1)),.092-ax-.006*i,(-na[:,1]-.12)*.07,k=.012)),kg,.008,.007,.006,flach=.5)
        for s in'LR':
            q=1 if s=='L' else -1; t,u,R,c=arm[s]; hier=S(s)&(istarm|(istrumpf&(z>.57))); f=np.where(hier,smin(t+.052,.120-t,c+.012,.135-R,k=.03),-.05); N.teil('MSchulter',f,ke,.013,.013,.011,f'upperarm01.{s}',.5)
            if s=='L': # Streifen: das Zeichen der Kranich
                N.teil('MStreif',smin(f-.004,.0085-abs(t-.088),k=.003),si,.0255,.0016,.003,f'upperarm01.{s}'); N.teil('MStreif',smin(f-.004,.0035-abs(t-.068),k=.002),si,.0255,.0016,.002,f'upperarm01.{s}')
            else: N.teil('MStreif',smin(f-.004,.0035-abs(t-.088),k=.002),kg,.0255,.0014,.002,f'upperarm01.{s}')
            t,u,R,c=unt[s]; ha=S(s)&istarm; f=np.where(ha,smin(t-.058,u-.045,c+.020,k=.02),-.05); N.teil('MElle',f,ke,.012,.010,.009,f'lowerarm01.{s}',.5)
            N.teil('MBund',np.where(ha,smin(u-.010,.036-u,k=.004),-.05),kg,.010,.008,.007,f'lowerarm02.{s}',.5); N.teil('MBundS',np.where(ha,smin(u-.034,.041-u,k=.001),-.05),si,.012,.004,.003,f'lowerarm02.{s}',.5)
            f=np.where(ha,.040-np.linalg.norm(A-(J(f'lowerarm01.{s}')+[q*.022,.035,.0]),axis=1),-.05); N.teil('MEllb',f,kg,.010,.010,.012,None,.5)
            t,u,R,c=bein[s]; hb=S(s)&(istbein|istrumpf); f=np.where(hb,smin(t-.125,.335-t-.35*np.clip(c,-.05,.05),c-.004,k=.03),-.05); N.teil('MSchenkel',f,ke,.013,.010,.010,f'upperleg01.{s}',.45)
            t,u,R,c=sch[s]; hu=S(s)&istbein; f=np.where(hu,smin(t-.070,.325-t,c-.002,k=.025),-.05); N.teil('MSchien',f,ke,.013,.010,.010,f'lowerleg01.{s}',.45)
            f=np.where(hu,.052-np.linalg.norm((A-(J(f'lowerleg01.{s}')+[0,-.060,.012]))*[1.05,.5,.92],axis=1),-.05); N.teil('MKnie',f,kg,.012,.013,.014,f'lowerleg01.{s}',.5)
            f=np.where(hu,smin(u-.005,.170-u,k=.002),-.05); N.teil('AnzugS',f,kg if 0 else gu,.013,.009,.008,flach=.5); N.teil('MSchaft',np.where(hu,smin(u-.150,.178-u,k=.006),-.05),ke,.016,.011,.009,f'lowerleg01.{s}',.5); N.teil('MSchaftS',np.where(hu,smin(u-.178,.185-u,k=.001),-.05),si,.017,.004,.003,f'lowerleg01.{s}',.5)
            f=.066-np.linalg.norm((A-np.array([q*.175,.0,.115]))*[.6,.85,1],axis=1); N.teil('MHuefte',np.where(hb,f,-.05),ke,.012,.010,.010,'root',.5)
        # --- Schuhe, Handschuhe
        r=REG
        for s in'LR': stiefel(L,N,s,sch[s][1],S(s)&istbein,gu,ke,kg,si,me)
        hand=np.isin(r,[6])
        for h in'LR': hand|=np.isin(r,[5])&(((L.A-L.J[f'wrist.{h}____head'])**2).sum(1)<.055**2)
        L.schale('Handschuh',hand&(np.arange(len(r))<13380),.0022,gr,.0018,sub=0)
        # --- Tragwerk: Streben aussen an den Beinen, Wirbel am Ruecken
        nah=[o for o in bpy.context.scene.objects if o.get('teil') is None and o.type=='MESH' and o.name.startswith(('Anzug','M'))]; bv=baum(nah); ob=lambda p,d,w=.3:(lambda h:h if h else p+d*.09)(bv.ray_cast(p+d*w,-d,w)[0])
        for s in'LR':
            q=1 if s=='L' else -1; hu_,kn,fu=g(f'upperleg01.{s}'),g(f'lowerleg01.{s}'),g(f'foot.{s}'); Rb=L.dreh(f'upperleg01.{s}'); Ru=L.dreh(f'lowerleg01.{s}'); d1=(Rb@Z(q,.12,0)).normalized(); d2=(Ru@Z(q,.12,0)).normalized()
            p0=ob(hu_+Z(0,0,-.02),d1)+d1*.010; p1=ob(kn,d2)+d2*.010; p2=ob(fu+Z(0,0,.055),d2)+d2*.008; m1=ob(hu_.lerp(kn,.5),d1)+d1*.012; m2=ob(kn.lerp(fu,.42),d2)+d2*.012
            def strebe(ps,k,b=.017,dd=d1):
                c=rohr('MStrebe',ps,b/2,me); c['k']=k
                for a_,b_ in zip(ps,ps[1:]):
                    if (b_-a_).length>.12: w=(b_-a_).normalized(); o=koerperform('MStrebeH','zyl',kg,(b*1.75,b*1.75,(b_-a_).length*.42),a_.lerp(b_,.5)+dd*.001,w.to_track_quat('Z','Y').to_matrix(),.002,14); o['k']=k
            strebe([p0,m1,p1],f'upperleg01.{s}'); strebe([p1,m2,p2],f'lowerleg01.{s}',.015,d2)
            for p,d,gr_,k in((p0,d1,.062,f'upperleg01.{s}'),(p1,d2,.054,f'lowerleg01.{s}'),(p2,d2,.036,f'lowerleg01.{s}')):
                M=d.to_track_quat('Z','Y').to_matrix(); o=koerperform('MGelenk','zyl',kg,(gr_,gr_,.020),p,M,.003,28); o['k']=k; o=koerperform('MGelenkS','zyl',si if gr_>.06 else me,(gr_*.55,gr_*.55,.006),p+d*.011,M,.0015,20); o['k']=k
        br=g('spine02'); Rs=L.dreh('spine02')
        for k,zz in(('spine03',.0),('spine04',.012),('spine05',.03),('root',.03)):
            p=ob(g(k)+Z(0,0,zz),Z(0,1,0)); o=koerperform('MWirbel','wuerfel',kg,(.052,.024,.040),p+Z(0,.004,0),L.dreh(k),.006); o['k']=k; o=koerperform('MWirbelS','wuerfel',me,(.018,.012,.046),p+Z(0,.016,0),L.dreh(k),.003); o['k']=k
        # --- Kragen: hier sass der Helm
        n1=g('neck01'); Rk=L.dreh('spine01')@Matrix.Rotation(math.radians(13),3,'X'); kc=n1+Z(0,-.004,-.012); B_=frau
        for rx,ry,h,r_,m_ in((.091,.098,.0,.0135,kg),(.089,.096,.014,.0075,ke),(.086,.093,.0215,.0030,si)): o=rohr('MKragen',ring(kc+Rk@Z(0,0,h),rx,ry,Rk,56),r_,m_,True); o.data.bevel_resolution=3; o['k']='spine01'
        for w in(35,145,215,325): a=math.radians(w); o=koerperform('MRiegel','wuerfel',me,(.020,.014,.022),kc+Rk@Z(.101*math.cos(a),.108*math.sin(a),.004),Rk@Matrix.Rotation(a-math.pi/2,3,'Z'),.003); o['k']='spine01'
        # --- Rucksack: Luft, Waerme, Filter
        rk=ob(br+Z(0,0,.10),Z(0,1,0)); m=rk+Rs@Z(0,.058,.0)
        def an(o,k='spine02'): o['k']=k; return o
        an(koerperform('MPack','wuerfel',ke,(.250,.105,.330),m,Rs,.030)); an(koerperform('MPackR','wuerfel',kg,(.262,.050,.20),m+Rs@Z(0,.0,.01),Rs,.012)); an(koerperform('MPackD','wuerfel',kg,(.150,.020,.19),m+Rs@Z(0,.052,-.03),Rs,.008))
        for i in range(5): an(koerperform('MRippe','wuerfel',me,(.118,.010,.010),m+Rs@Z(0,.063,-.095+.030*i),Rs,.002))
        for q in(-1,1):
            an(koerperform('MFlasche','zyl',ke,(.070,.070,.235),m+Rs@Z(q*.150,.002,-.035),Rs,.016,26)); an(koerperform('MFlascheK','zyl',si if q<0 else kg,(.052,.052,.030),m+Rs@Z(q*.150,.002,.098),Rs,.005,22)); an(koerperform('MFlascheB','zyl',kg,(.074,.074,.022),m+Rs@Z(q*.150,.002,-.045),Rs,.003,26))
            an(rohr('MSchlauch',[m+Rs@Z(q*.150,.0,.11),m+Rs@Z(q*.158,-.03,.165),m+Rs@Z(q*.135,-.095,.170),kc+Rk@Z(q*.088,.030,-.002)],.0085,gu))
        for i in range(3): an(koerperform('MLampe','wuerfel',li,(.012,.006,.006),m+Rs@Z(-.024+.024*i,.054,.105),Rs,.001))
        # Adas Wolke: ein Kratzbild auf dem Deckel; drei Voegel auf der Brust
        bv2=baum([o for o in bpy.context.scene.objects if o.name.startswith('MBrust')]); v0=br+Rs@Z(.034,0,.146)
        for i,(a,b,w) in enumerate(((-.004,-.006,.017),(.020,.010,.012),(.034,.024,.008))):
            pts=[]
            for u,h in((-1,.35),(-.45,.62),(0,0),(.45,.62),(1,.35)): p=v0+Rs@Z(a+u*w,-.4,b+h*w*.62); h_=bv2.ray_cast(p,Rs@Z(0,1,0))[0]; pts.append((h_ if h_ else p+Rs@Z(0,.28,0))+Rs@Z(0,-.0012,0))
            an(rohr('MVogel',pts,.0020,si))
        # --- Geschirr und Brustgeraet
        bvs=baum(nah,L)
        for q in(-1,1): an(traeger('MTrag',bvs,br+Z(q*.088,0,.05),(1,0,0),.030,st,br.z-.02,.006,.005))
        p=ob(br+Rs@Z(-.066,0,.150),Rs@Z(0,-1,0)); an(koerperform('MGeraet','wuerfel',kg,(.070,.024,.056),p+Rs@Z(0,-.010,0),Rs,.005)); an(koerperform('MSchirm','wuerfel',li,(.040,.004,.020),p+Rs@Z(-.006,-.0235,.008),Rs,.001)); an(koerperform('MKnopf','zyl',si,(.012,.012,.007),p+Rs@Z(.023,-.024,.010),Rs@Matrix.Rotation(math.pi/2,3,'X'),.001,14)); [an(koerperform('MRille','wuerfel',me,(.044,.003,.003),p+Rs@Z(0,-.0225,-.010-.007*i),Rs)) for i in range(2)]
        an(rohr('MSchlauch',[p+Rs@Z(-.03,-.008,-.02),p+Rs@Z(-.075,-.012,-.06),p+Rs@Z(-.110,.05,-.085),m+Rs@Z(-.150,-.02,-.13)],.006,gu))
        # --- Guertel: Taschen, Erdkasten, das Seil
        hu=(g('upperleg01.L')+g('upperleg01.R'))/2; c=hu+Z(0,0,.082); pg=gurt('MGurt',bvs,c,(0,.05,1),.036,st,.008,.006,8)
        an(koerperform('MSchnalle','wuerfel',ke,(.058,.016,.044),min(pg,key=lambda a:a.y)+Z(0,-.004,0),L.dreh('root'),.005),'root'); an(koerperform('MSchnalleS','wuerfel',si,(.030,.006,.008),min(pg,key=lambda a:a.y)+Z(0,-.013,0),L.dreh('root'),.001),'root')
        def am(w): d=Z(math.cos(math.radians(w)),math.sin(math.radians(w)),0); p=max(pg,key=lambda a:(a-c).normalized().dot(d)); return p,(Matrix((Z(-d.y,d.x,0),d,Z(0,0,1)))).transposed(),d
        for w,gr_ in((-62,(.062,.034,.078)),(-128,(.070,.036,.084)),(28,(.060,.036,.080))):
            p,M,d=am(w); an(koerperform('MTasche','wuerfel',we,gr_,p+d*(gr_[1]/2+.003)+Z(0,0,-.022),M,.009),'root'); an(koerperform('MTascheK','wuerfel',gr,(gr_[0]*1.05,gr_[1]*1.1,gr_[2]*.36),p+d*(gr_[1]/2+.004)+Z(0,0,.004),M,.007),'root'); an(koerperform('MTascheS','wuerfel',me,(.014,.006,.016),p+d*(gr_[1]+.006)+Z(0,0,-.012),M,.002),'root')
        p,M,d=am(128); q0=p+d*.045+Z(0,0,-.030); an(koerperform('MErde','wuerfel',kg,(.100,.075,.120),q0,M,.010),'root'); an(koerperform('MErdeD','wuerfel',ke,(.106,.081,.026),q0+Z(0,0,.056),M,.006),'root'); an(koerperform('MErdeG','wuerfel',gl,(.060,.006,.058),q0+d*.037+Z(0,0,-.012),M,.003),'root'); an(koerperform('MErdeS','wuerfel',si,(.060,.005,.008),q0+d*.0385+Z(0,0,.032),M,.001),'root'); an(rohr('MErdeH',[q0+M@Z(-.034,0,.066),q0+M@Z(-.030,0,.090),q0+M@Z(.030,0,.090),q0+M@Z(.034,0,.066)],.0042,me),'root')
        sm=m+Rs@Z(.0,.082,-.03); Rq=Rs@Matrix.Rotation(math.pi/2,3,'X') # das Seil, an dem du hingst
        for i in range(7):
            pt=[a+Rs@Z(noise.noise(a*18+Z(i,0,0))*.012,noise.noise(a*15+Z(0,i,0))*.008,noise.noise(a*17+Z(0,0,i))*.014) for a in ring(sm+Rs@Z(.004*(i%3)-.004,.003+.0062*(i%4),0),.072+.007*(i%3),.118+.008*((i+1)%3),Rq,44,.004,i)]; o=rohr('MSeil',pt,.0052,se,True); an(o)
        for zz in(-.012,.0,.012): an(rohr('MSeil',ring(sm+Rs@Z(0,.012,.108+zz),.026,.022,Rs,20),.0054,se,True))
        an(rohr('MSeil',[sm+Rs@Z(.02,.022,.10),sm+Rs@Z(.075,.030,.05),sm+Rs@Z(.095,.028,-.06),sm+Rs@Z(.088,.022,-.165)],.0050,se)); an(koerperform('MSeilE','kegel',gu,(.014,.014,.030),sm+Rs@Z(.087,.021,-.178),Rs,.002,12)); an(rohr('MHaken',ring(sm+Rs@Z(-.045,.03,.085),.012,.022,Rq,20),.0032,me,True))
        # --- Geraet am linken Unterarm
        el,wr=g('lowerarm01.L'),g('wrist.L'); d=(wr-el).normalized(); au=Z(1,-.55,.1); au=(au-d*au.dot(d)).normalized(); bva=baum([o for o in bpy.context.scene.objects if o.name.startswith('MElle')]); p=bva.ray_cast(el.lerp(wr,.60)+au*.2,-au)[0] or el.lerp(wr,.6)+au*.055; M=Matrix((d.cross(au),d,au)).transposed()
        for o in(koerperform('MArm','wuerfel',kg,(.050,.086,.014),p+au*.005,M,.004),koerperform('MArmS','wuerfel',li,(.034,.052,.004),p+au*.0125-d*.010,M,.001),koerperform('MArmK','wuerfel',si,(.010,.012,.005),p+au*.0125+d*.030,M,.001)): o['k']='lowerarm01.L'
def bauen(g):
    L=laden(g,f'/home/claude/figur/d3/{g}2.blend')
    for o in list(bpy.context.scene.objects):
        if o.type in('MESH','CURVE') and o.get('teil') not in('haut','auge','braue','haken') or o.type=='CURVES' and not o['teil'].startswith(('kurz','frisur2','bart2')): bpy.data.objects.remove(o)
    anzug(L,g=='w'); return L
if __name__=='__main__':
    g=sys.argv[1]; L=bauen(g); s={}
    for o in bpy.context.scene.objects:
        if o.get('teil')=='mars': s[o.name.split('.')[0]]=s.get(o.name.split('.')[0],0)+1
    print(s); bpy.ops.wm.save_as_mainfile(filepath=f'/home/claude/figur/d3/{g}3.blend')
