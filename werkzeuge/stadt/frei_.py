"""python3 frei_.py stadt x y [nr]: naechste sichtbare freie Bodenstellen zu einem Ort (grobe Karte)"""
import json,numpy as np,sys
n=sys.argv[1];d=json.load(open(f'out/{n}.json'));w,h=map(int,open(f'out/{n}_gr.txt').read().split());N=d['n'];OFF=d['off'];s=w/ (10240/48.) # Punkte je U
g=lambda k,t=np.uint8:np.fromfile(f'out/{n}_{k}.raw',t).reshape(h,w)
kA,kB,kC,HA,HB=g('kA',np.uint16)/200.-140,g('kB',np.uint16)/200.-140,g('kC',np.uint16)/200.-140,g('haus'),g('hausB');gr=np.fromfile(f'out/{n}_grid.raw',np.uint8).reshape(N,N);hz=np.fromfile(f'out/{n}_hz.raw',np.uint8).reshape(N,N)
def sicht(x,y):
    i,j=int(np.floor(x+OFF)),int(np.floor(y+OFF))
    if not(0<=i<N and 0<=j<N):return 0,0
    q=hz[j,i];U,V=x-y,x+y;px,py=int(w/2+U*s),int(h/2+V*s/2);
    if not(0<=px<w and 0<=py<h):return 0,q
    k=kB if q and HA[py,px]==q else kC if q and HB[py,px]==q else kA
    if q and HA[py,px]!=q and HB[py,px]!=q:return 0,q
    return int(abs(k[py,px]-V)<.45 or k[py,px]<-139.9),q
a=list(map(float,sys.argv[2:]))
for X,Y in zip(a[::2],a[1::2]):
    q0=hz[int(np.floor(Y+OFF)),int(np.floor(X+OFF))];r=[]
    for x in np.arange(X-14,X+14.1,.5):
        for y in np.arange(Y-14,Y+14.1,.5):
            i,j=int(np.floor(x+OFF)),int(np.floor(y+OFF))
            if not(0<=i<N and 0<=j<N) or gr[j,i] not in(0,2) or hz[j,i]!=q0:continue
            v=sum(sicht(x+u,y+t)[0] for u in(-.7,0,.7) for t in(-.7,0,.7))
            if v>=8:r.append((np.hypot(x-X,y-Y),x,y,v))
    r.sort();print((X,Y),'haus',q0,'selbst',sicht(X,Y),[(round(b,1),c,e) for b,c,e,f in r[::max(1,len(r)//40)][:7]])
