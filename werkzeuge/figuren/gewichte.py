"""Heilt den Marsanzug: Einige Punkte am Oberschenkel hingen an fremden Fingern, beim Zielen zog das den Stoff mit. python3 gewichte.py
Solche Punkte erkennt man an falschen Gewichten oder an viel zu langen Kanten; sie bekommen Ort, Richtung und Gewicht ihrer Nachbarn im Netz."""
from ruestung import *
for g in 'mw':
    L=Leib(g); K=json.load(open(R+g+'.json')); B=bytearray(open(R+g+'.bin','rb').read())
    for t in('mars_a','mars_v'):
        k=K['teile'][t]; h=lambda q,ty,n:np.frombuffer(bytes(B[k[q][0]:k[q][0]+k[q][1]]),ty).reshape(-1,n).copy(); P=h('P',np.float32,3); N=h('N',np.float32,3); X=h('X',np.float32,4); T=h('T',np.int32,3); I=X.astype(np.int64)
        ix=np.stack([I[:,0]%256,I[:,0]//256%256,I[:,0]//65536],1); w=np.stack([I[:,1]%256,I[:,1]//256%256,I[:,1]//65536],1).astype(int); J=np.array([L.J[n] for n in L.na]); f=np.array([n.startswith(('finger','metacarpal','wrist')) for n in L.na])
        bad=(f[ix]&(w>0)&(np.linalg.norm(P[:,None]-J[ix],axis=2)>.16)).any(1); E=np.concatenate([T[:,[0,1]],T[:,[1,2]],T[:,[2,0]]]); E=np.concatenate([E,E[:,::-1]]); l=np.linalg.norm(P[E[:,0]]-P[E[:,1]],axis=1); kurz=np.full(len(P),9.); np.minimum.at(kurz,E[:,0],l); m=np.zeros(len(P)); z=np.zeros(len(P)); np.add.at(m,E[:,0],l); np.add.at(z,E[:,0],1); m/=np.maximum(z,1)
        bad|=(m>.10)&(kurz>.36); lang=l.max(); offen=bad.copy(); r=0
        for r in range(60): # vom Rand her nach innen
            s=offen[E[:,0]]&~offen[E[:,1]]; wer=np.unique(E[s,0])
            if not len(wer): break
            for i in wer: nb=E[s&(E[:,0]==i),1]; P[i]=P[nb].mean(0); N[i]=nm(N[nb].mean(0)); X[i]=X[nb[0]]
            offen[wer]=False
        for _ in range(30): # glaetten
            Q=P.copy(); [Q.__setitem__(i,P[E[E[:,0]==i,1]].mean(0)) for i in np.where(bad&~offen)[0]]; P=Q
        l=np.linalg.norm(P[E[:,0]]-P[E[:,1]],axis=1); print(g,t,'geheilt',bad.sum(),'offen',offen.sum(),'laengste Kante %.3f -> %.3f'%(lang,l.max()))
        for q,a in(('P',P),('N',N),('X',X)): B[k[q][0]:k[q][0]+k[q][1]]=a.astype(np.float32).tobytes()
    open(R+g+'.bin','wb').write(bytes(B))
