"""python3 erreich.py stadt... : Marken, die man vom Start aus nicht erreicht (auch schraeg)"""
import json,numpy as np,sys
from collections import deque
for n in sys.argv[1:]:
    d=json.load(open(f'out/{n}.json'));N=d['n'];g=np.fromfile(f'out/{n}_grid.raw',np.uint8).reshape(N,N);ok=(g==0)|(g==2)
    q=deque();S=set();x,y=d['marks']['start']
    for a in range(-3,4):
        for b in range(-3,4):
            if ok[y+b,x+a]:q.append((x+a,y+b));S.add((x+a,y+b));break
        if S:break
    while q:
        x,y=q.popleft()
        for a in(-1,0,1):
            for b in(-1,0,1):
                u=(x+a,y+b)
                if ok[u[1],u[0]] and u not in S:S.add(u);q.append(u)
    print(n,len(S),[k for k,v in d['marks'].items() if not any((v[0]+a,v[1]+b) in S for a in(-1,0,1) for b in(-1,0,1))])
