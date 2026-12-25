from hand import *
P=form(1,41,.5,.35)
H=Hand(P,'R'); print('k',H.k.round(2),'d',H.d.round(2),'n',H.n.round(2),'br',H.br); 
for f in range(1,6): print(f,(np.linalg.norm(np.diff(H.F[f],axis=0),axis=1)*10).round(1),'cm','Richtung n/d/k',[(E_(v)@H.n).round(2) for v in np.diff(H.F[f],axis=0)],[(E_(v)@H.d).round(2) for v in np.diff(H.F[f],axis=0)])
for kw in({},dict(schraeg=14,vor=-.012),dict(schraeg=4,vor=-.006)):
    p,c,a=schliessen(H,.0155,**kw); print(kw,'Daumenrest dm',H.rest); print({k:round(v[1]) for k,v in p.items() if 'finger1' not in k}); print({k:(np.round(v[0],2).tolist(),round(v[1])) for k,v in p.items() if 'finger1' in k})
