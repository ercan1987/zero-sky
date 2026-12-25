#!/usr/bin/env python3
"""Packt eine gerechnete Stadt in eine Datei karten/<name>.stadt (Kacheln zum Nachladen) und karten/<name>_dinge.webp.
Aufruf: packen_stadt.py <name> <ordner mit den raws> <projektordner> [nur-diese-Kacheln-x0,y0,x1,y1]
Drei Ebenen: A = Daecher zu, B = vorderstes Haus offen, C = auch das Haus dahinter offen.
Jede Kachel: A (Farbe + Kennung), B (Farbe + Hausnummer), T (Tiefe A und B), dazu bei Bedarf C (Farbe + Hausnummer hinter dem ersten) und D (Tiefe C)."""
import numpy as np,cv2,json,os,sys,struct,time
from collections import deque
n,Q,S=sys.argv[1:4];Q+='/';S+='/';T=508;G=2;K=512
w,h=map(int,open(Q+f'{n}_gr.txt').read().split());d=json.load(open(Q+f'{n}.json'));N=d['n'];OFF=d['off']
mm=lambda e,t=np.uint8,c=():np.memmap(Q+f'{n}_{e}.raw',t,'c',shape=(h,w)+c)
A,B,C=mm('A',c=(3,)),mm('B',c=(3,)),mm('C',c=(3,));HA,HB=mm('haus'),mm('hausB');FA=mm('flA');kA,kB,kC=mm('kA',np.uint16),mm('kB',np.uint16),mm('kC',np.uint16);oA,oB,oC=mm('oA'),mm('oB'),mm('oC')
grid=np.fromfile(Q+f'{n}_grid.raw',np.uint8).reshape(N,N).copy();hz=np.fromfile(Q+f'{n}_hz.raw',np.uint8).reshape(N,N);L=np.fromfile(Q+f'{n}_licht.raw',np.float32).reshape(N,N,4)
EM={e:np.fromfile(Q+f'{n}_{e}.raw',np.float32).reshape(h//4,w//4,3)[...,::-1].copy() for e in('emA','emB','emC')}
def glanz(e):
    k=np.ascontiguousarray(EM[e]);return cv2.GaussianBlur(k,(0,0),3)*1.0+cv2.GaussianBlur(k,(0,0),14)*1.7
# --- Austauschbare Kartenteile: Ordner Q/../varianten/<name>/out, dazu varianten.json mit den Bedingungen
VQ=Q.rstrip('/')+'/../varianten/';VJ=json.load(open(VQ+'varianten.json')) if os.path.exists(VQ+'varianten.json') else {}
FELD=[(A,'A',np.uint8,3),(B,'B',np.uint8,3),(C,'C',np.uint8,3),(HA,'haus',np.uint8,0),(HB,'hausB',np.uint8,0),(FA,'flA',np.uint8,0),(kA,'kA',np.uint16,0),(kB,'kB',np.uint16,0),(kC,'kC',np.uint16,0),(oA,'oA',np.uint8,0),(oB,'oB',np.uint8,0),(oC,'oC',np.uint8,0)]
def klebe(name):
    """Ausschnitt einkleben, liefert Rechteck und eine Funktion zum Zuruecksetzen"""
    u,v=VJ[name]['mitte'];q=VQ+name+f'/out/{n}_';cw,ch=map(int,open(q+'gr.txt').read().split());x0=int(u*48+w//2-cw//2);y0=int(v*24+h//2-ch//2);X0,Y0,X1,Y1=max(x0,0),max(y0,0),min(x0+cw,w),min(y0+ch,h);sy,sx=slice(Y0,Y1),slice(X0,X1);cy,cx=slice(Y0-y0,Y1-y0),slice(X0-x0,X1-x0);alt=[]
    for a,e,t,c in FELD:
        b=np.fromfile(q+e+'.raw',t).reshape((ch,cw)+((c,) if c else ()));alt.append((a,np.array(a[sy,sx])));a[sy,sx]=b[cy,cx]
    qy,qx=slice(Y0//4,Y1//4),slice(X0//4,X1//4)
    for e in EM:
        b=np.fromfile(q+e+'.raw',np.float32).reshape(ch//4,cw//4,3)[...,::-1];alt.append((EM[e],EM[e][qy,qx].copy()));EM[e][qy,qx]=b[(Y0-y0)//4:(Y1-y0)//4,(X0-x0)//4:(X1-x0)//4]
    def zurueck():
        for a,b in alt:a[(qy,qx) if a.dtype==np.float32 else (sy,sx)]=b
    return (X0,Y0,X1,Y1),zurueck
for _b in VJ: # Ausbesserungen der Grundfassung
    if _b.startswith('basis'):print(_b,klebe(_b)[0])
gl=[glanz(e) for e in('emA','emB','emC')]
# B und C: Schein der offenen Haeuser dazu, der Rest wie A
def farbe(im,g,x0,y0,x1,y1):
    """Ausschnitt mit Glanz und Schaerfe, Rand gespiegelt"""
    P=8;X0,Y0,X1,Y1=max(x0-P,0),max(y0-P,0),min(x1+P,w),min(y1+P,h);a=np.asarray(im[Y0:Y1,X0:X1])[...,::-1].astype(np.float32)
    mx,my=np.meshgrid((np.arange(X0,X1)+.5)/4-.5,(np.arange(Y0,Y1)+.5)/4-.5);q=cv2.remap(g,mx.astype(np.float32),my.astype(np.float32),cv2.INTER_LINEAR,borderMode=cv2.BORDER_REPLICATE)
    a=255-(255-a)*np.exp(-q*1.1);a=a+(a-cv2.GaussianBlur(a,(0,0),1.0))*.45;a=np.clip(a,0,255)
    a=cv2.copyMakeBorder(a,Y0-(y0-P),(y1+P)-Y1,X0-(x0-P),(x1+P)-X1,cv2.BORDER_REPLICATE);return a[P:-P,P:-P].astype(np.uint8)
def wasser(a,m):
    """grelle Spiegelungen auf dem Wasser daempfen"""
    if not m.any():return a
    f=a[m].astype(np.float32);l=f.max(1);z=np.where(l>105,105+(l-105)*.38,l);a=a.copy();a[m]=(f*(z/np.maximum(l,1))[:,None]).astype(np.uint8);return a
def feld(im,x0,y0,x1,y1):
    a=np.asarray(im[max(y0,0):min(y1,h),max(x0,0):min(x1,w)]);return cv2.copyMakeBorder(a,max(-y0,0),max(y1-h,0),max(-x0,0),max(x1-w,0),cv2.BORDER_REPLICATE)
def tief(k):
    v=(np.minimum(k.astype(np.int32)//10,65000)+(k>0));v[k==0]=0 # 1/20 m, 0 = Boden
    return (v//255).astype(np.uint8),(v%255+1).astype(np.uint8)
def webp(a,q):
    ok,b=cv2.imencode('.webp',a,[cv2.IMWRITE_WEBP_QUALITY,q]);assert ok;return b.tobytes()
def fuelle(a,m):
    """ausserhalb der Maske ruhige Farbe, damit die Kachel klein bleibt"""
    if m.all():return a
    r=cv2.dilate(m.astype(np.uint8),np.ones((17,17),np.uint8))>0;a=a.copy();a[~r]=a[m].mean(0) if m.any() else 0;return a
nx,ny=-(-w//T),-(-h//T);teile=[];tab=[];pos=0;cn=0;t0=time.time();gr=[0]*5
def leg(b,i):
    global pos
    teile.append(b);o=pos;pos+=len(b);gr[i]+=len(b);return [o,len(b)]
def kachel(tx,ty):
    """eine Kachel packen: zehn Zahlen, Lage und Laenge von A, B, T, C, D"""
    global cn
    r=(tx*T-G,ty*T-G,tx*T-G+K,ty*T-G+K);ha=feld(HA,*r);hb=feld(HB,*r);fa=feld(FA,*r);z=[]
    a=wasser(farbe(A,gl[0],*r),fa==255);al=np.where(fa==255,200,np.where(fa>60,100,255)).astype(np.uint8);z+=leg(webp(np.dstack([a,al]),88),0)
    if ha.any():
        b=fuelle(farbe(B,gl[1],*r),ha>0);z+=leg(webp(np.dstack([b,255-ha]),86),1)
    else:z+=[0,0]
    x1,x2=tief(feld(kA,*r));y1,y2=tief(np.where(ha>0,feld(kB,*r),0));z+=leg(webp(np.dstack([y1,x2,x1,y2]),101),2) # BGRA: R=hoch A, G=tief A, B=hoch B, A=tief B
    mc=(hb>0)&(hb!=ha)
    if mc.sum()>40:
        c=fuelle(farbe(C,gl[2],*r),mc);z+=leg(webp(np.dstack([c,255-np.where(mc,hb,0).astype(np.uint8)]),86),3)
        c1,c2=tief(np.where(mc,feld(kC,*r),0));z+=leg(webp(np.dstack([np.zeros_like(c1),c2,c1]),101),4);cn+=1
    else:z+=[0,0,0,0]
    return z

for ty in range(ny):
    for tx in range(nx):tab.append(kachel(tx,ty))
print('kacheln',nx,ny,'mit C',cn,'MB',[round(g/1e6,2) for g in gr],'%.0fs'%(time.time()-t0))
varianten=[]
for name in VJ:
    if name.startswith('basis'):continue
    (x0,y0,x1,y1),zu=klebe(name);gl=[glanz(e) for e in('emA','emB','emC')];ks={}
    for ty in range(max((y0-G)//T,0),min((y1+G)//T+1,ny)):
        for tx in range(max((x0-G)//T,0),min((x1+G)//T+1,nx)):ks[str(ty*nx+tx)]=kachel(tx,ty)
    zu();varianten.append({'n':name,'wenn':VJ[name]['wenn'],'kacheln':ks});print('variante',name,len(ks))
gl=[glanz(e) for e in('emA','emB','emC')]
# grobe Vorschau, solange eine Kachel noch laedt
kl=cv2.resize(np.asarray(A[::2,::2])[...,::-1],(w//8,h//8),interpolation=cv2.INTER_AREA);vor=leg(webp(kl,80),0)
# --- Raster, Erreichbarkeit, Verdeckung
ok=(grid==0)|(grid==2);sx,sy=d['marks']['start'];s=min((abs(i)+abs(j),sx+i,sy+j) for i in range(-6,7) for j in range(-6,7) if ok[sy+j,sx+i])[1:]
insel=np.zeros((N,N),np.uint8);nr=0
def flute(x,y,nr):
    q=deque([(x,y)]);insel[y,x]=nr;c=0
    while q:
        x,y=q.popleft();c+=1
        for a,b in((1,0),(-1,0),(0,1),(0,-1)):
            u,v=x+a,y+b
            if 0<=u<N and 0<=v<N and ok[v,u] and not insel[v,u]:insel[v,u]=nr;q.append((u,v))
    return c
print('erreichbar',flute(*s,1),'von',ok.sum())
for y,x in zip(*np.where(ok)):
    if not insel[y,x]:nr=min(nr+1,250);flute(x,y,nr+1)
deck=np.zeros((N,N),np.uint8)
jj,ii=np.where(ok);X=ii-OFF+.5;Y=jj-OFF+.5
for dy in(96,62,28):
    px=(w/2+(X-Y)*48).astype(int).clip(0,w-1);py=(h/2+(X+Y)*24-dy).astype(int).clip(0,h-1);hh=HA[py,px];k=kA[py,px]/200.-140;v=(kA[py,px]>0)&(k>X+Y+.4)&(hh>0);deck[jj[v],ii[v]]=hh[v]
licht=np.dstack([L[...,0]*100,L[...,1:]*100]).clip(0,255).astype(np.uint8)
# --- Benutzbare Dinge: Umrisse in einen Atlas
P=24;W=2048;x=y=hm=0;atl=[];aus={};marks=d['marks'];gut={(int(a),int(b)) for b,a in zip(*np.where(insel==1))}
for k,name in enumerate(d['dinge']):
    ma=np.asarray(oA)==k+1;mb=(np.asarray(oB)==k+1)&(HA>0);mc=(np.asarray(oC)==k+1)&(HB>0);mu=ma|mb|mc;haus=0
    if mu.sum()<60:print('UNSICHTBAR',name,int(mu.sum()));continue
    # steht es in einem Haus? Fusspunkt im Raster nachsehen
    kk=np.where(mc&~mb,kC,np.where(mb,kB,kA));yy,xx=np.where(mu&(kk>0))
    if len(yy)<5:ci,cj=map(int,marks.get(name,(OFF,OFF)));print('ohne Tiefe',name)
    else:V=np.median(kk[yy,xx])/200.-140;U=(np.median(xx)-w/2)/48;ci,cj=int((V+U)/2+OFF),int((V-U)/2+OFF)
    u=hz[max(cj-1,0):cj+2,max(ci-1,0):ci+2];u=u[u>0];haus=int(hz[cj,ci]) or (int(np.bincount(u).argmax()) if len(u)>=5 else 0)
    if haus:
        mi=(mb&(HA==haus))|(mc&(HB==haus))
        if mi.sum()<60<=ma.sum():haus=0 # steht vor dem Haus, nicht darin
        else:ma=mi
    versteckt=not haus and ma.sum()<60 # Strasse hinter einem Haus: im Spiel erst zu sehen, wenn man danebensteht
    if versteckt:ma=mb|mc;print('hinter Haus',name)
    if ma.sum()<60:print('UNSICHTBAR',name,int(ma.sum()));continue
    ys,xs=np.where(ma);x0,x1,y0,y1=max(xs.min()-P,0),min(xs.max()+P+1,w),max(ys.min()-P,0),min(ys.max()+P+1,h);t=cv2.morphologyEx(ma[y0:y1,x0:x1].astype(np.uint8),cv2.MORPH_CLOSE,np.ones((9,9),np.uint8))
    c,l,st,_=cv2.connectedComponentsWithStats(t)
    for i in range(1,c):
        if st[i,4]<60:t[l==i]=0
    ys,xs=np.where(t)
    dist=cv2.distanceTransform(1-t,cv2.DIST_L2,5);li=np.where(t>0,0,np.clip(4.2-dist,0,1));sc=np.where(t>0,0,np.exp(-dist/8.)*np.clip((P-2-dist)/6,0,1))
    b=np.dstack([sc*255,cv2.GaussianBlur(li.astype(np.float32),(0,0),.7)*255,t*255.]).clip(0,255).astype(np.uint8);fuss=[]
    for cx in range(int(xs.min()),int(xs.max())+1,8):
        r=ys[xs==cx]
        if len(r):a=(x0+cx-w/2)/48;bb=(y0+r.max()-6-h/2)/24;fuss.append(((a+bb)/2+OFF,(bb-a)/2+OFF))
    fuss=np.array(fuss);kand=[g for g in gut if hz[g[1],g[0]]==haus] or gut
    z=min(kand,key=lambda c:(((fuss-np.array([c[0]+.5,c[1]+.5]))**2).sum(1).min()+.0004*((c[0]+.5-fuss[:,0].mean())**2+(c[1]+.5-fuss[:,1].mean())**2)));wt=((fuss-np.array([z[0]+.5,z[1]+.5]))**2).sum(1).min()**.5
    if wt>2.4:print('WEIT WEG',name,round(wt,1))
    marks[name]=list(z);hh,ww=t.shape
    if x+ww>W:x=0;y+=hm;hm=0
    kf=fuss[len(fuss)//2];atl.append((b,x,y));aus[name]={'r':[int(x0),int(y0),ww,hh],'a':[x,y],'k':[int(kf[0]),int(kf[1])],'h':haus,**({'v':1} if versteckt else {})};x+=ww;hm=max(hm,hh)
at=np.zeros((y+hm,W,3),np.uint8)
for b,x,y in atl:at[y:y+b.shape[0],x:x+b.shape[1]]=b
print('dinge',at.shape,{k:v['h'] for k,v in aus.items()})
kopf={'w':w,'h':h,'n':N,'off':OFF,'t':T,'rand':G,'k':K,'nx':nx,'ny':ny,'kacheln':[v for z in tab for v in z],'vor':vor,'varianten':varianten,'grid':leg(grid.tobytes(),0),'hz':leg(hz.tobytes(),0),'insel':leg(insel.tobytes(),0),'deck':leg(deck.tobytes(),0),'licht':leg(licht.tobytes(),0),'atlas':leg(webp(at,101),0),'marken':marks,'dinge':aus,'haus':d['haus']}
kj=json.dumps(kopf,separators=(',',':'),ensure_ascii=False).encode()
with open(S+f'karten/{n}.stadt','wb') as f:
    f.write(b'ZSK1'+struct.pack('<I',len(kj))+kj)
    for b in teile:f.write(b)
print(n,'fertig',round(os.path.getsize(S+f'karten/{n}.stadt')/1e6,1),'MB','%.0fs'%(time.time()-t0))
# Bild fuer Titel und Vorspann: 3200x2000 mit Wasser- und Neonkennung
ca=cv2.resize(np.asarray(A[:, (w-int(h*1.6))//2:(w+int(h*1.6))//2]),(3200,2000),interpolation=cv2.INTER_AREA)[...,::-1].astype(np.float32);g=gl[0];o=(g.shape[1]-int(g.shape[0]*1.6))//2;g=cv2.resize(np.ascontiguousarray(g[:,o:g.shape[1]-o]),(3200,2000));ca=255-(255-ca)*np.exp(-g*1.1);ca=np.clip(ca+(ca-cv2.GaussianBlur(ca,(0,0),1.0))*.45,0,255).astype(np.uint8)
f=cv2.resize(np.asarray(FA[:, (w-int(h*1.6))//2:(w+int(h*1.6))//2]),(3200,2000),interpolation=cv2.INTER_NEAREST);ca=wasser(ca,f==255)
cv2.imwrite(Q+f'{n}_panorama.png',ca);cv2.imwrite(Q+f'{n}_panorama_tiefe.png',np.dstack([f,f*0,f*0]))
