from figuren2 import *
import itertools
s=open('gegner.py').read(); a=s.index("P=form(0,34"); b=s.index("    X=Z(.42,-.86,-.28)"); z=s[a:b].strip().split('\n'); neu(); exec(z[0]); exec(z[1].strip()); R=[]
for X in (Z(.56,-.81,-.15),Z(.70,-.70,-.12),Z(.66,-.70,-.28)):
    X=X.normalized(); tr=X.cross(Z(0,0,1)).normalized(); auf=tr.cross(X).normalized()
    for x,y,zz,kn in itertools.product((-.09,-.15),(-.22,-.27),(.33,.38),(-.3,-.1)):
        TO=Z(x,y,zz); gr_=(auf*math.sqrt(1-kn*kn)+X*kn).normalized(); bR=min((lambda m,q:(greif(P,q,'R',Vector(TO),gr_,.015,pol=pl,still=True,mass=m),(m[-1]['knick']+max(0,abs(m[-1]['dreh'])-60),round(m[-1]['knick']),round(m[-1]['dreh']),pl))[1])([],dict(po)) for pl in((-.8,.7,-.5),(-1,.3,-.2)))
        if bR[0]>34: continue
        for l in(.20,.25):
            LO=TO+auf*.081+X*l; c=[]
            for pl in((.5,.0,-1),(.9,.2,-.6)):
                m=[]; T=Vector(LO); greif(P,dict(po),'L',T,X,.022,pol=pl,still=True,mass=m); i=m[-1]; c.append((i['knick']+max(0,abs(i['dreh'])-110)*.8+(T-LO).length*2000,round(i['knick']),round(i['dreh']),round((T-LO).length,3),pl))
            bL=min(c); R.append((round(bR[0]+bL[0]),tuple(round(v,2) for v in X),x,y,zz,kn,bR[1:],l,bL[1:]))
R.sort(key=lambda r:r[0]); print(*R[:6],sep='\n')
