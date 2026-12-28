"""Pfuetzen fuer das Spiel: Die Stadtprogramme sagen selbst, welche Felder nass gemalt sind (NASS=1, siehe nass() in lauf.h).
Schreibt karten/pfuetzen.json. Aufruf: python3 nass.py [Schwelle]
Dubai ist so trocken gemalt, dass man dort keine Pfuetze erkennt. Dort gibt es keine."""
import subprocess as sp,os,sys,numpy as np,cv2,json,base64,zlib
h=os.path.dirname(os.path.abspath(__file__)); N=236; S=int(sys.argv[1]) if len(sys.argv)>1 else 105; T='/tmp/nassfelder'; os.makedirs(T+'/out',exist_ok=True); aus={'n':N}
for n in 'alex newyork london paris istanbul kairo dubai mumbai shanghai tokio rio'.split():
    f=f'{T}/out/{n}_nass.raw'
    if not os.path.exists(f):
        sp.run(['gcc','-O3','-march=native','-ffast-math','-w','-o',f'{T}/{n}',f'{h}/{"berlin" if n=="alex" else n}.c','-lm','-lpthread'],check=True); r=sp.run([f'{T}/{n}','8','1'],cwd=T,env={**os.environ,'NASS':'1'},stderr=sp.PIPE,text=True)
        if not os.path.exists(f): print(n,'fehlt',r.stderr[-200:]); continue
    a=np.fromfile(f,np.uint8).reshape(N,N); m=(a>(S if a.max()>120 else 66 if a.max()>90 else 999)).astype(np.uint8); k,l,st,_=cv2.connectedComponentsWithStats(m,connectivity=4)
    for i in range(1,k):
        if st[i,4]<4: m[l==i]=0                       # kleine Flecken zaehlen nicht
    b=np.packbits(m.ravel(),bitorder='little').tobytes(); aus[n]=base64.b64encode(zlib.compress(b,9)).decode(); print(n,a.max(),'nass %.1f %%'%(m.mean()*100))
json.dump(aus,open(h+'/../../karten/pfuetzen.json','w'))
