"""python3 unsicht.py stadt... : Gegenstaende, die in der groben Karte (kaum) zu sehen sind"""
import json,numpy as np,sys
for n in sys.argv[1:]:
    d=json.load(open(f'out/{n}.json'));w,h=map(int,open(f'out/{n}_gr.txt').read().split());g=lambda k:np.fromfile(f'out/{n}_{k}.raw',np.uint8).reshape(h,w)
    HA,HB=g('haus'),g('hausB');o=[g('oA'),g('oB'),g('oC')];r=[]
    for i,x in enumerate(d['dinge']):
        c=[int((o[0]==i+1).sum()),int(((o[1]==i+1)&(HA>0)).sum()),int(((o[2]==i+1)&(HB>0)).sum())]
        if sum(c)<=2: r.append((x,d['marks'].get(x),c))
    print(n,len(d['dinge']),r)
