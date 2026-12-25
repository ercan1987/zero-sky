"""sichtbar.py <stadt>: welche Dinge sieht man in der groben Uebersicht in keiner Lage?"""
import numpy as np,json,sys
for n in sys.argv[1:]:
    w,h=map(int,open(f'out/{n}_gr.txt').read().split());d=json.load(open(f'out/{n}.json'));r=lambda e:np.fromfile(f'out/{n}_{e}.raw',np.uint8).reshape(h,w)
    A,B,C,HA,HB=r('oA'),r('oB'),r('oC'),r('haus'),r('hausB');print(n,[(x,int(((A==k+1)|((B==k+1)&(HA>0))|((C==k+1)&(HB>0))).sum())) for k,x in enumerate(d['dinge']) if ((A==k+1)|((B==k+1)&(HA>0))|((C==k+1)&(HB>0))).sum()<4])
