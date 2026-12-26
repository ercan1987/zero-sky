#!/usr/bin/env python3
"""Setzt einen neu gerechneten Ausschnitt in eine fertige Stadtdatei ein, ohne die ganze Stadt neu zu rechnen.
flicken_stadt.py <stadt> U V <ordner mit out: mit> <ordner: ohne> <ordner: grob (8 1)> <datei.stadt> <ding>
Verglichen werden zwei Fassungen desselben Ausschnitts (mit und ohne das Neue). Nur wo sie sich unterscheiden, aendern sich die Kacheln."""
import numpy as np,cv2,json,sys,struct
from collections import deque
n,U,V,mit,ohne,grob,datei=sys.argv[1:8];U,V=float(U),float(V);DING=sys.argv[8]
b=open(datei,'rb').read();L=struct.unpack('<I',b[4:8])[0];k=json.loads(b[8:8+L]);o0=8+L;w,h,T,G,K,nx,ny=[k[x] for x in('w','h','t','rand','k','nx','ny')];blob=lambda r:b[o0+r[0]:o0+r[0]+r[1]];bild=lambda r:cv2.imdecode(np.frombuffer(blob(r),np.uint8),-1)
def lies(q):
    q+=f'/out/{n}_';cw,ch=map(int,open(q+'gr.txt').read().split());R=lambda e,t=np.uint8,c=():np.fromfile(q+e+'.raw',t).reshape((ch,cw)+c)
    D={e:R(e,c=(3,)) for e in'ABC'};D.update({e:R(e) for e in('haus','hausB','flA','oA','oB','oC')});D.update({e:R(e,np.uint16) for e in('kA','kB','kC')})
    for e in('emA','emB','emC'):D[e]=np.ascontiguousarray(np.fromfile(q+e+'.raw',np.float32).reshape(ch//4,cw//4,3)[...,::-1])
    return D,cw,ch
M,cw,ch=lies(mit);O,_,_=lies(ohne);x0=int(U*48+w//2-cw//2);y0=int(V*24+h//2-ch//2);print('Ausschnitt',x0,y0,cw,ch)
def farbe(D,e):
    k_=D['em'+e];g=cv2.GaussianBlur(k_,(0,0),3)+cv2.GaussianBlur(k_,(0,0),14)*1.7;a=D[e][...,::-1].astype(np.float32);mx,my=np.meshgrid((np.arange(cw)+.5)/4-.5,(np.arange(ch)+.5)/4-.5);q=cv2.remap(g,mx.astype(np.float32),my.astype(np.float32),cv2.INTER_LINEAR,borderMode=cv2.BORDER_REPLICATE);a=255-(255-a)*np.exp(-q*1.1);a=a+(a-cv2.GaussianBlur(a,(0,0),1.0))*.45;return np.clip(a,0,255)
def tief(k_):
    v=(np.minimum(k_.astype(np.int32)//10,65000)+(k_>0));v[k_==0]=0;return (v//255).astype(np.uint8),(v%255+1).astype(np.uint8)
webp=lambda a,q:cv2.imencode('.webp',a,[cv2.IMWRITE_WEBP_QUALITY,q])[1].tobytes()
F={e:(farbe(M,e),farbe(O,e)) for e in'ABC'}
W={}
for e in'ABC':
    d=np.abs(F[e][0]-F[e][1]).max(2);hart=cv2.morphologyEx((d>7).astype(np.uint8),cv2.MORPH_OPEN,np.ones((3,3)));hart=cv2.dilate(hart,np.ones((9,9)));W[e]=np.clip(cv2.GaussianBlur(hart.astype(np.float32),(0,0),5)*1.6,0,1)
    r=np.ones((ch,cw),np.float32);r[:24]=0;r[-24:]=0;r[:,:24]=0;r[:,-24:]=0;W[e]*=cv2.GaussianBlur(r,(0,0),7);print(e,'geaendert %.3f'%(W[e]>.02).mean())
kn={e:(M[e]!=O[e]) for e in('kA','kB','kC','haus','hausB')};neu={}
def leg(d): neu.setdefault('d',[]).append(d);r=[len(b)-o0+neu.get('l',0),len(d)];neu['l']=neu.get('l',0)+len(d);return r
nk=0
for ty in range(ny):
    for tx in range(nx):
        X,Y=tx*T-G,ty*T-G;ax,ay,bx,by=max(X,x0),max(Y,y0),min(X+K,x0+cw),min(Y+K,y0+ch)
        if ax>=bx or ay>=by:continue
        s=(slice(ay-Y,by-Y),slice(ax-X,bx-X));q=(slice(ay-y0,by-y0),slice(ax-x0,bx-x0));i=(ty*nx+tx)*10;z=k['kacheln'][i:i+10];an=False
        ha=M['haus'][q];mc=(M['hausB'][q]>0)&(M['hausB'][q]!=ha)
        for e,j,guete in(('A',0,88),('B',2,86),('C',6,86)):
            if not (W[e][q]>.02).any() and not (e=='A' and (M['flA'][q]!=O['flA'][q]).any()):continue
            if z[j+1]==0:
                if e=='A' or (e=='B' and ha.any()) or (e=='C' and mc.sum()>40 and (W['C'][q][mc]>.02).any()):print('FEHLT',tx,ty,e)
                continue
            a=bild(z[j:j+2]);m=W[e][q][...,None]
            if a.shape[2]==3:a=np.dstack([a,np.full(a.shape[:2],255,np.uint8)])
            v=a[s].astype(np.float32);v[...,:3]=v[...,:3]*(1-m)+F[e][0][q]*m
            if e=='A':f=M['flA'][q];c=M['flA'][q]!=O['flA'][q];v[...,3][c]=np.where(f==255,200,np.where(f>60,100,255))[c]
            a[s]=np.clip(v+.5,0,255).astype(np.uint8);z[j:j+2]=leg(webp(a,guete+4));an=True
        cA,cB=kn['kA'][q],kn['kB'][q]
        if cA.any() or cB.any():
            t=bild(z[4:6]);x1,x2=tief(M['kA'][q]);y1,y2=tief(np.where(ha>0,M['kB'][q],0));v=t[s]
            for c_,a_,m in((0,y1,cB),(1,x2,cA),(2,x1,cA),(3,y2,cB)):v[...,c_][m]=a_[m]
            t[s]=v;z[4:6]=leg(webp(t,101));an=True
        if (kn['kC'][q]&mc).any() and z[9]:
            t=bild(z[8:10]);c1,c2=tief(np.where(mc,M['kC'][q],0));m=kn['kC'][q]&mc;v=t[s];v[...,1][m]=c2[m];v[...,2][m]=c1[m];t[s]=v;z[8:10]=leg(webp(t,101));an=True
        k['kacheln'][i:i+10]=z;nk+=an
print('Kacheln neu',nk)
# Raster
N=k['n'];g=grob+f'/out/{n}_';ng=np.fromfile(g+'grid.raw',np.uint8).reshape(N,N);nh=np.fromfile(g+'hz.raw',np.uint8).reshape(N,N);nl=np.fromfile(g+'licht.raw',np.float32).reshape(N,N,4);J=json.load(open(g[:-1]+'.json'));OFF=k['off']
ag=np.frombuffer(blob(k['grid']),np.uint8).reshape(N,N);d=ag!=ng;yy,xx=np.where(d);print('Raster anders',d.sum(),(xx.min()-OFF,xx.max()-OFF,yy.min()-OFF,yy.max()-OFF) if d.any() else '');assert np.frombuffer(blob(k['hz']),np.uint8).reshape(N,N).tolist()==nh.tolist()
nah=np.zeros((N,N),bool);mx,my=map(int,J['marks'][DING]);nah[max(my-12,0):my+8,max(mx-12,0):mx+8]=True;print('ausserhalb',(d&~nah).sum());grid=np.where(nah,ng,ag).astype(np.uint8);k['grid']=leg(grid.tobytes())
ok=(grid==0)|(grid==2);ai=np.frombuffer(blob(k['insel']),np.uint8).reshape(N,N).copy();ai[~ok]=0;st=[(x,y) for y,x in zip(*np.where((ai==1)))];se=np.zeros((N,N),bool);q=deque([st[0]]);se[st[0][1],st[0][0]]=1
while q:
    x,y=q.popleft()
    for a,c in((1,0),(-1,0),(0,1),(0,-1)):
        u,v=x+a,y+c
        if 0<=u<N and 0<=v<N and ok[v,u] and not se[v,u]:se[v,u]=1;q.append((u,v))
print('Hauptflaeche',(ai==1).sum(),'->',se.sum());ai[(ai==1)&~se]=2;ai[se]=1;k['insel']=leg(ai.tobytes())
li=np.frombuffer(blob(k['licht']),np.uint8).reshape(N,N,4).copy();l2=np.dstack([nl[...,0]*100,nl[...,1:]*100]).clip(0,255).astype(np.uint8);li[nah]=l2[nah];k['licht']=leg(li.tobytes())
for m,v in J['marks'].items():
    if m not in k['marken']:k['marken'][m]=v;print('Marke',m,v)
# das neue Ding in den Atlas
nr=J['dinge'].index(DING)+1;ma=(M['oA']==nr);print('Umriss',ma.sum());P=24;ys,xs=np.where(ma);a0,a1,c0,c1=xs.min()-P,xs.max()+P+1,ys.min()-P,ys.max()+P+1;t=cv2.morphologyEx(ma[c0:c1,a0:a1].astype(np.uint8),cv2.MORPH_CLOSE,np.ones((9,9),np.uint8));c,l,st_,_=cv2.connectedComponentsWithStats(t)
for i in range(1,c):
    if st_[i,4]<60:t[l==i]=0
di=cv2.distanceTransform(1-t,cv2.DIST_L2,5);lin=np.where(t>0,0,np.clip(4.2-di,0,1));sc=np.where(t>0,0,np.exp(-di/8.)*np.clip((P-2-di)/6,0,1));bi=np.dstack([sc*255,cv2.GaussianBlur(lin.astype(np.float32),(0,0),.7)*255,t*255.]).clip(0,255).astype(np.uint8)
at=bild(k['atlas']);H=at.shape[0];hh,ww=t.shape;at=np.vstack([at,np.zeros((hh,at.shape[1],3),np.uint8)]);at[H:H+hh,:ww]=bi;k['atlas']=leg(webp(at,101));mk=k['marken'][DING]
gx,gy=x0+a0,y0+c0;ka=np.median(M['kA'][ma&(M['kA']>0)])/200.-140;uu=(gx+ww/2-w/2)/48;k['dinge'][DING]={'r':[int(gx),int(gy),int(ww),int(hh)],'a':[0,int(H)],'k':[int((ka+uu)/2+OFF),int((ka-uu)/2+OFF)],'h':0};print(k['dinge'][DING],mk)
# neu schreiben, unbenutzte Stuecke fallen weg
ganz=b[o0:]+b''.join(neu['d']);teile=[];pos=0
def um(r):
    global pos
    if r[1]==0:return [0,0]
    d=ganz[r[0]:r[0]+r[1]];teile.append(d);z=[pos,r[1]];pos+=r[1];return z
kk=k['kacheln'];k['kacheln']=[v for i in range(0,len(kk),2) for v in um(kk[i:i+2])]
for e in('vor','grid','hz','insel','deck','licht','atlas'):k[e]=um(k[e])
for v in k.get('varianten',[]):v['kacheln']={a:[y for i in range(0,10,2) for y in um(z[i:i+2])] for a,z in v['kacheln'].items()}
kj=json.dumps(k,separators=(',',':'),ensure_ascii=False).encode()
open(datei+'.neu','wb').write(b'ZSK1'+struct.pack('<I',len(kj))+kj+b''.join(teile));print('geschrieben %.1f MB'%((len(kj)+pos)/1e6))
np.savez_compressed('/tmp/flick.npz',f=F['A'][0].astype(np.uint8),w=W['A'],x0=x0,y0=y0)
