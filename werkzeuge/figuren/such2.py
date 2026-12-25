from figuren2 import *
import itertools,re
s=open('gegner.py').read(); a=s.index("P=form(1,89"); b=s.index("    TO=Z(-.39,-.42,.50)"); z=s[a:b].strip().split('\n'); neu(); exec(z[0]); exec(z[1].strip()); R=[]
for x,y,zz,pol in itertools.product((-.30,-.36,-.42),(-.34,-.42,-.50),(.42,.50,.58),((-.75,.35,-.7),(-1,.0,-.4),(-.5,.7,-.5))):
    q=dict(po); T=Z(x,y,zz); m=[]; greif(P,q,'R',T,Z(-.04,.04,1).normalized(),.0175,pol=pol,still=True,mass=m); i=m[-1]; R.append((round(i['knick']),round(i['dreh']),round(i['beuge']),x,y,zz,pol))
R.sort(key=lambda r:r[0]+max(0,abs(r[1])-50)); print(*R[:5],sep='\n')
