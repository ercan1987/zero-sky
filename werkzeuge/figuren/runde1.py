from schau import *; from spiel import *
S=[('strippe_stange',dict(art='stoss')),('strippe_axt',dict(art='hieb')),('strippe_nadler',dict(art='schuss',beid=1)),('strippe_harpune',dict(art='schuss',beid=1,blitzfarbe=(.5,1,1))),('strippe_pistole',dict(art='schuss',pistole=1,dreh=0,blitzfarbe=(1,.6,.3)))]; o=[]
for n,st in S:
    p=Puppe(f'puppen/{n}.npz')
    for a,f,D,k in folge(p,st):
        if (a,f) not in((0,0),(1,0),(1,4),(2,2),(2,3),(2,5),(4,7)): continue
        bl=k.pop('blitz',0); P,HP,m=p.stelle(D,**k); q=entwickeln(blitz(P,p.T,p.F,HP,p.HF,p.boden,(1 if a!=1 else 0,))); o.append((leuchten(q,None,m,st.get('blitzfarbe',(1,.86,.55)),p.boden,(1,)) if bl else q)[0])
tafel(np.stack(o),1.15,f=(30,310,40,320),spalten=7)
