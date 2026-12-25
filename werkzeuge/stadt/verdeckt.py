import numpy as np,json
w,h=map(int,open('out/alex_gr.txt').read().split());H=np.fromfile('out/alex_haus.raw',np.uint8).reshape(h,w);hz=np.fromfile('out/alex_hz.raw',np.uint8).reshape(236,236);g=np.fromfile('out/alex_grid.raw',np.uint8).reshape(236,236)
kB=np.fromfile('out/alex_kB.raw',np.uint16).reshape(h,w);kA=np.fromfile('out/alex_kA.raw',np.uint16).reshape(h,w)
d=json.load(open('out/alex.json'));s=10240/w
for k,v in d['haus'].items():
    k=int(k)
    if not v[5]:continue
    js,is_=np.where((hz==k)&((g==0)|(g==2)));x=is_-118+.5;y=js-118+.5;px=((5120+(x-y)*48)/s).astype(int);py=((3072+(x+y)*24-40)/s).astype(int);py=py.clip(0,h-1);px=px.clip(0,w-1)
    q=H[py,px];from collections import Counter;c=Counter(q.tolist());f=sum(n for a,n in c.items() if a not in(0,k))/len(q);print(k,v[0],len(q),'fremd %.2f'%f,[(d['haus'][str(a)][0],n) for a,n in c.most_common(4) if a not in(0,k)])
