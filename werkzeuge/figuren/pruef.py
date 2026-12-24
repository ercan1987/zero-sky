from schau import *; from spiel import *; from saetze import S
o=[]; L=sys.argv[1:]
for n in L:
    pn,st=S[n]; p=Puppe(f'puppen/{pn}.npz'); w=np.abs(p.P-p.bk).max(1); print(n,'weit',(np.abs(p.P[:,:2]-p.bk[:2]).max(1)>1.0).sum())
    R=folge(p,st); saeubern(p,R)
    for a,f,D,k in R:
        if (a,f) not in((0,0),(1,2),(2,2),(4,7)): continue
        k.pop('blitz',0); P,HP,m=p.stelle(D,**k); o.append(entwickeln(blitz(P,p.T,p.F,HP,p.HF,p.boden,(0 if a==1 else 2 if a==2 else 1,)))[0])
tafel(np.stack(o),1.2,f=(20,300,40,320),spalten=4 if len(L)<3 else 8)
