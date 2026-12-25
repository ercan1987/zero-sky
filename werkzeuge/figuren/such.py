from figuren2 import *
import io,contextlib,re,itertools
s=open('figuren2.py').read(); a=s.index("P=form(0,29"); b=s.index("    M=posen(P,po); sh=",a); src=s[a:b]; exec("neu(); "+src.strip().split('\n')[0]); exec(src.strip().split('\n')[1].strip())
M=posen(P,po); sh=Vector(B2((M[BN.index('upperarm01.R')]@np.append(P[BM['joints'][next(b for b in BM['bones'] if b['name']=='upperarm01.R')['head']]].mean(0),1))[None,:3])[0]); auf=sh+Z(.012,0,.088); R=[]
for sg,x,y,z,pol in itertools.product((1,-1),(.0,.045),(-.17,-.22,-.27),(.0,-.04,-.08,-.12),((-.3,-.1,-1),(-.3,-.5,-1),(-.7,-.3,-1))):
    q=dict(po); T=auf+Z(x,y,z); m=[]; greif(P,q,'R',T,(auf-T).normalized()*sg,.015,pol=pol,still=True,mass=m); i=m[-1]; R.append((round(i['knick']),round(i['dreh']),round(i['beuge']),sg,x,y,z,pol))
R.sort(key=lambda r:r[0]+max(0,abs(r[1])-45)); print(*R[:14],sep='\n')
