import json,numpy as np,sys
from collections import deque
n=sys.argv[1];d=json.load(open(f'out/{n}.json'));N=d['n'];g=np.fromfile(f'out/{n}_grid.raw',np.uint8).reshape(N,N);h=np.fromfile(f'out/{n}_hz.raw',np.uint8).reshape(N,N)
m=d['marks'];s=tuple(m['start']);q=deque([s]);se={s}
while q:
    x,y=q.popleft()
    for a,b in((1,0),(-1,0),(0,1),(0,-1)):
        X,Y=x+a,y+b
        if 0<=X<N and 0<=Y<N and g[Y,X] in(0,2) and (X,Y) not in se:se.add((X,Y));q.append((X,Y))
print('erreichbar',len(se),'frei',int((g==0).sum()))
for k,(x,y) in m.items():
    r=min((max(abs(a-x),abs(b-y)),a,b) for a,b in se) if (x,y) not in se else (0,x,y)
    if r[0]>0:print('MARKE',k,(x-118,y-118),'g',g[y,x],'naechstes',r[0],r[1]-118,r[2]-118)
for k,v in d['haus'].items():
    if v[5]:
        c=(h==int(k));fr=int((c&(g==0)).sum());er=sum(1 for(x,y)in se if h[y,x]==int(k));print(k,v[0],'frei',fr,'erreichbar',er)
