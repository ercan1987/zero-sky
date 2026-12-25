"""Blutbilder: R = wann die Stelle nass wird (0 zuerst, 1 zuletzt), G = Dicke, B = Deckung. Aufruf: python3 werkzeuge/blut/blut.py bilder/blut.png
Reihe 1: vier Lachen (512). Reihe 2: acht Spritzer (256), zwei Schwaden fuer Wasser (512), vier Strahlen (256)."""
import numpy as np, cv2, sys
rg=np.random.default_rng(11)
def rausch(n,f,okt=4):
    a=np.zeros((n,n),np.float32); g=1.;s=0
    for o in range(okt):
        k=max(2,int(f*2**o)); a+=g*cv2.resize(rg.random((k+3,k+3)).astype(np.float32),(n,n),interpolation=cv2.INTER_CUBIC); s+=g; g*=.5
    return a/s
def netz(n): y,x=np.mgrid[:n,:n].astype(np.float32); return (x-n/2+.5)/(n/2),(y-n/2+.5)/(n/2)
def fertig(t,b=None):
    """t: Ankunft, >1 = nie"""
    d=np.clip((1-t)*2.2,0,1); d=cv2.GaussianBlur(d,(0,0),2); b=np.ones_like(t) if b is None else b
    return np.dstack([np.clip(b*(t<=1.0),0,1),d,np.clip(t,0,1)])  # BGR
def tropfen(t,x,y,cx,cy,r,ab,dehn=(1,0)):
    dx,dy=x-cx,y-cy; l,w=dehn; c,s=np.cos(w),np.sin(w); u=(dx*c+dy*s)/l; v=-dx*s+dy*c; q=np.sqrt(u*u+v*v)/r; m=q<1; t[m]=np.minimum(t[m],ab+(1-ab)*.9*q[m]**3)
def lache(n=512):
    x,y=netz(n); w=np.arctan2(y,x); r=np.sqrt(x*x+y*y); ph=rg.random(6)*6.28
    form=1+.16*np.sin(2*w+ph[0])+.13*np.sin(3*w+ph[1])+.08*np.sin(5*w+ph[2])+.05*np.sin(9*w+ph[3]); t=r/(form*.70)+.62*(rausch(n,5)-.5)+.16*(rausch(n,22)-.5)
    for i in range(3): # Zungen, die in Fugen weglaufen
        a=rg.random()*6.28; L=.55+.3*rg.random(); c,s=np.cos(a),np.sin(a); u=x*c+y*s; v=-x*s+y*c+.05*np.sin(u*9+i); q=np.abs(v)/(.075*(1.15-u/L*.6)+1e-3); m=(u>0)&(u<L)&(q<1); t[m]=np.minimum(t[m],.35+.6*u[m]/L+.12*q[m]**2)
    t=np.maximum(t,.02)
    for i in range(34): a=rg.random()*6.28; d=.55+.38*rg.random(); tropfen(t,x,y,d*np.cos(a),d*np.sin(a),.008+.028*rg.random()**2,.03)
    t[r>.985]=2; return fertig(t)
def spritzer(n=256,k=0):
    x,y=netz(n); t=np.full((n,n),2.,np.float32); g=.10+.16*rg.random()
    if k<6: tropfen(t,x,y,0,0,g,.0); t0=np.sqrt(x*x+y*y)/(g*1.5)+.9*(rausch(n,7)-.5); t=np.where(t0<1,np.minimum(t,np.maximum(t0*.6,.01)),t)
    for i in range(14+int(26*rg.random())):
        a=rg.random()*6.28; d=.12+.78*rg.random()**.8; tropfen(t,x,y,d*np.cos(a),d*np.sin(a),.012+.05*rg.random()**3,.02,(1+2.2*rg.random()*d,a))
    return fertig(t)
def strahl(n=256):
    """spritzt nach +x"""
    x,y=netz(n); t=np.full((n,n),2.,np.float32)
    for i in range(75):
        u=rg.random()**.8; a=(rg.normal()*.20); px=-.92+1.8*u; py=a*(.25+1.1*u); tropfen(t,x,y,px,py,.010+.040*rg.random()**2*(1.1-u*.6),.05*u,(1.6+3.0*u*rg.random(),np.arctan2(py,px+1.1)))
    t[(np.abs(x)>.985)|(np.abs(y)>.985)]=2; return fertig(t)
def schwaden(n=512):
    x,y=netz(n); r=np.sqrt(x*x+y*y); t=r*1.05+.9*(rausch(n,3,5)-.5); b=np.clip((1-t)*1.3,0,1)*(.35+.65*rausch(n,8))*np.clip((.98-r)*6,0,1); o=fertig(np.maximum(t,.02),b); return o
A=np.zeros((1024,2048,3),np.float32)
for i in range(4): A[:512,512*i:512*i+512]=lache()
for i in range(8): A[512+256*(i//4):768+256*(i//4),256*(i%4):256*(i%4)+256]=spritzer(k=i)
A[512:,1024:1536]=schwaden()
for i in range(4): A[512+256*(i//2):768+256*(i//2),1536+256*(i%2):1792+256*(i%2)]=strahl()
A=(np.clip(A,0,1)*255+.5).astype(np.uint8); m=A[...,0]==0; A[m]=(0,0,255); cv2.imwrite(sys.argv[1],A)
