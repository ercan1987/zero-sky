from ding import *
def achse(bv,a,b,anzahl,breite,mat,name='Wickel',ab=.002,weit=.13,wirr=.22,dick=.0022):
    """Verband oder Klebeband: ueberlappende Lagen von a nach b"""
    a,b=Vector(a),Vector(b); d=(b-a).normalized()
    for i in range(anzahl):
        t=i/max(1,anzahl-1); n=(d+Vector(rng.normal(0,wirr,3))).normalized(); gurt(name,bv,a.lerp(b,t),n,breite*rng.uniform(.85,1.15),mat,ab+.0012*(i%3),dick,2,44,weit)
def flicken(bv,ort,blick,gr,mat,naht,dreh=0,ab=.003,stich=True):
    """Aufgenaehtes Stueck, folgt der Oberflaeche; blick zeigt zur Figur hin"""
    d=Vector(blick).normalized(); x=d.cross(Vector((0,0,1))).normalized(); y=x.cross(d); q=Matrix.Rotation(math.radians(dreh),3,d); x=q@x; y=q@y; N=9; P={}; V=[];F=[]
    for i in range(N):
        for j in range(N):
            u=(i/(N-1)-.5)*gr[0]; v=(j/(N-1)-.5)*gr[1]; rnd=(i in(0,N-1) or j in(0,N-1)); p=Vector(ort)+x*(u+rnd*rng.normal(0,.004))+y*(v+rnd*rng.normal(0,.004)); h=bv.ray_cast(p-d*.25,d,.45)
            if h[0] is None: return
            P[i,j]=len(V); V.append(h[0]-d*(ab+.0025*(1-rnd)+rng.normal(0,.0006)))
    for i in range(N-1):
        for j in range(N-1): F.append((P[i,j],P[i+1,j],P[i+1,j+1],P[i,j+1]))
    me=bpy.data.meshes.new('Flicken'); me.from_pydata(V,[],F); o=obj('Flicken',me); o.data.materials.append(mat); glatt(o); mod(o,'SOLIDIFY',thickness=.0025,offset=0); mod(o,'SUBSURF',levels=1,render_levels=1)
    if not stich: return o
    m=Vector(np.mean(V,0)); rand=[(i,0) for i in range(N)]+[(N-1,j) for j in range(1,N)]+[(i,N-1) for i in range(N-2,-1,-1)]+[(0,j) for j in range(N-2,0,-1)]
    for k,(i,j) in enumerate(rand):
        p=V[P[i,j]]; a=(m-p).normalized(); 
        for e in((0,) if gr[0]<.08 else (0,.5)):
            q=p.lerp(V[P[rand[(k+1)%len(rand)]]],e); rohr('Stich',[q+a*.007-d*.0018,q-d*.003,q-a*.008-d*.0002],.0011,naht)
    return o
def fransen(L,o,n,laenge,mat,name='Fransen',nur=None):
    """Faeden an allen offenen Raendern eines Kleidungsstuecks"""
    me=o.data; zahl={}
    for p in me.polygons:
        for e in p.edge_keys: zahl[e]=zahl.get(e,0)+1
    R=[(me.vertices[a].co.copy(),me.vertices[b].co.copy()) for (a,b),z in zahl.items() if z==1]; R=[r for r in R if nur is None or nur(r[0])]
    if not R or n<=0: return
    seg=6; w=rng.integers(0,len(R),n); P=np.zeros((n,seg,3)); 
    for i,k in enumerate(w):
        a,b=R[k]; p=a.lerp(b,rng.random()); l=laenge*rng.gamma(2,.5); d=Vector(rng.normal(0,.35,3))+Vector((0,0,-1)); P[i,0]=p
        for j in range(1,seg): d=(d+Vector(rng.normal(0,.35,3))+Vector((0,0,-.35))).normalized(); p=p+d*l/(seg-1); P[i,j]=p
    h=bpy.data.hair_curves.new(name); h.add_curves([seg]*n); h.attributes['position'].data.foreach_set('vector',P.astype(np.float32).ravel()); ra=h.attributes.get('radius') or h.attributes.new('radius','FLOAT','POINT'); ra.data.foreach_set('value',np.tile(np.linspace(1,.6,seg)*.0007,n).astype(np.float32)); q=obj(name,h); h.materials.append(mat); return q
def seil(p,r,mat,cyc=False):
    """Gedrehtes Seil aus zwei Straengen"""
    p=[Vector(q) for q in p]; n=len(p)
    for s in(0,math.pi):
        q=[]
        for i,a in enumerate(p):
            t=(p[(i+1)%n]-p[i-1]).normalized() if 0<i<n-1 or cyc else (p[min(i+1,n-1)]-p[max(i-1,0)]).normalized(); u=t.cross(Vector((.3,.2,1))).normalized(); w=t.cross(u); f=i*1.1+s; q.append(a+(u*math.cos(f)+w*math.sin(f))*r*.55)
        rohr('Seil',q,r*.62,mat,cyc)
