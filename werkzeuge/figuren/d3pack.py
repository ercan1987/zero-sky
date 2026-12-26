"""Schritt 5: Rohdaten je Figur in eine Binaerdatei, die werkzeuge/strippe3d_import.gd in Godot-Netze verwandelt"""
import numpy as np,json,glob,os,sys,cv2; Z='/home/claude/nach-der-ebbe/strippe3d/'; R='/home/claude/nach-der-ebbe/roh3d/'; os.makedirs(R,exist_ok=True); open(R+'.gdignore','w').close()
sys.path.insert(0,'/home/claude/figur')
for g in sys.argv[1:] or 'mw':
    a=f'/home/claude/figur/d3/aus_{g}/'; J=json.load(open(a+'inhalt.json')); D={os.path.basename(f)[:-4]:dict(np.load(f)) for f in sorted(glob.glob(a+'*.npz'))}; D.update({os.path.basename(f)[:-4]:dict(np.load(f)) for f in sorted(glob.glob(f'/home/claude/figur/d3/aus_{g}_mars/mars_*.npz'))}); RG=D.pop('regler'); BW=D.pop('bewegung'); buf=[]; o=0; K=dict(teile={},haare={},regler={},bewegung={},kopf=J['kopf'],boden=J['boden'])
    def weg(x,t,ru=0):
        global o
        if ru: x=np.round(np.asarray(x,np.float64)*ru)/ru
        b=np.ascontiguousarray(x,t).tobytes(); b+=b'\0'*(-len(b)%4); buf.append(b); r=[o,len(b)]; o+=len(b); return r
    ben=set([J['knochen'].index('head')])
    for n,x in D.items():
        if not n.startswith('haar_'): ben|=set(np.unique(x['ix'][x['w']>0]).tolist())
    ben=sorted(ben); nr=np.zeros(len(J['knochen']),int); nr[ben]=range(len(ben)); K['knochen']=len(ben); K['kopfknochen']=int(nr[J['knochen'].index('head')])
    # Skelett fuer die Haltung: Name, Elternteil (naechstes behaltenes), Gelenk in Ruhelage
    from mensch import BM,B2; import pickle; P_=pickle.load(open(f'/home/claude/figur/d3/{g}.pkl','rb'))['P']; EL_={b['name']:b['parent'] for b in BM['bones']}; na=[J['knochen'][b] for b in ben]
    def elt(n):
        n=EL_[n]
        while n and n not in na: n=EL_[n]
        return na.index(n) if n else -1
    K['namen']=na; K['eltern']=[elt(n) for n in na]; K['gelenke']=[B2(P_[BM['joints'][n+'____head']].mean(0)[None])[0].tolist() for n in na]
    def putzen(n,x):
        """abgerissene Stoffkrumen und ueberdehnte Dreiecke weg, ungenutzte Punkte auch"""
        from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components as cc
        T=x['T']; P=x['P']; M=BW['haken'][0]; q=np.einsum('nk,nkij->nij',x['w'],M[x['ix']]); q=np.einsum('nij,nj->ni',q[...,:3],P)+q[...,3]; ok=(q[:,2]>-.04)&(abs(P).max(1)<2); T=T[ok[T].all(1)]
        if n.startswith(('mantel','hose','fransen')): l=np.max([np.linalg.norm(q[T[:,a]]-q[T[:,b]],axis=1) for a,b in((0,1),(1,2),(2,0))],0); T=T[l<(.09 if n[0]!='h' else .2)]
        if n=='mantel_a':
            _,k=np.unique(np.round(q,4),axis=0,return_inverse=True); k=k.ravel(); m,l=cc(coo_matrix((np.ones(len(T)*2),(np.r_[k[T[:,0]],k[T[:,1]]],np.r_[k[T[:,1]],k[T[:,2]]])),(k.max()+1,)*2),directed=False); z=np.bincount(l[k[T[:,0]]],minlength=m); T=T[z[l[k[T[:,0]]]]>120]
        b=np.unique(T); nr_=np.full(len(P),-1); nr_[b]=range(len(b)); r={k_:(v[b] if len(v)==len(P) and k_!='T' else v) for k_,v in x.items()}; r['T']=nr_[T]; print(n,len(P),'->',len(b)) if len(b)<len(P) else None; return r
    for n,x in D.items():
        if not n.startswith('haar_'): x=putzen(n,x)
        if n.startswith('haar_'):
            N=len(x['P']); kp=x['P'].shape[1]; W=1024//kp*kp; H_=int(np.ceil(N*kp/W)); im=np.zeros((H_*W,4),np.float32); im[:N*kp,:3]=np.round(x['P'].reshape(-1,3)*4096)/4096; im[:N*kp,3]=np.repeat(x['r'],kp)
            W2=512; H2=int(np.ceil(N/W2)); an=np.zeros((H2*W2,4),np.float32); an[:N,:3]=x['an']; q=np.round(np.clip(x['aw'],0,1)*4095); an[:N,3]=q[:,0]*4096+q[:,1]; ex=np.zeros((H2*W2,4),np.float32); ex[:N,0]=x['streu']; ex[:N,1]=x['grau']; ex[:N,2]=x['hoch']
            K['haare'][n[5:]]=dict(n=N,k=kp,p=weg(im,np.float16,0),pg=[W,H_],a=weg(an,np.float32),e=weg(ex,np.float16),ag=[W2,H2]); continue
        n_=len(x['P']); q=np.round(np.clip(x['aw'],0,1)*4095); an=np.concatenate([x['an'].astype(np.float32),(q[:,:1]*4096+q[:,1:2])],1); uv=x['UV'].copy(); uv[:,1]=1-uv[:,1]; rm=x['rm']; u2=np.stack([rm[:,0],rm[:,1]],1)
        if n.endswith('_v') and x['rm'].shape[1]>2: pass
        c=np.concatenate([x['C'],np.clip(x['ao'],0,1)[:,None]],1); T=x['T'][:,[0,2,1]]
        w3=x['w'][:,:3]/x['w'][:,:3].sum(1,keepdims=True); wi=np.round(w3*255).astype(int); wi[:,0]+=255-wi.sum(1); i3=nr[x['ix'][:,:3]]*(wi>0); dq=np.round((np.clip(x['D'],-.05,.05)+.05)/.1*4095).astype(int); pk=np.stack([i3[:,0]+i3[:,1]*256+i3[:,2]*65536,wi[:,0]+wi[:,1]*256+wi[:,2]*65536,dq[:,0]+dq[:,1]*4096,dq[:,2]],1).astype(np.float32)
        K['teile'][n]=dict(n=n_,t=len(T),P=weg(x['P'],np.float32,16384),N=weg(x['N'],np.float32,128),C=weg((c*255+.5).astype(np.uint8),np.uint8),U=weg(uv,np.float32,8192),V=weg(u2,np.float32,64),X=weg(pk,np.float32),A=weg(an,np.float32),T=weg(T,np.int32),kopf=bool(x['an'][0,0]>=0))
    for k in RG:
        if k.endswith('|i'): b=k[:-2]; K['regler'][b]=dict(i=weg(RG[k],np.int32),d=weg(RG[b+'|d'],np.float32,65536),n=weg(RG[b+'|n'],np.float32,128))
    for w in [k for k in BW if '|' not in k]:
        M=BW[w][:,ben]; K['bewegung'][w]=dict(m=weg(M.reshape(len(M),-1,4),np.float32,16384),bilder=len(M),mund=BW[w+'|mund'].tolist() if w+'|mund' in BW else [],farbe=BW[w+'|farbe'].tolist())
    open(R+g+'.bin','wb').write(b''.join(buf)); json.dump(K,open(R+g+'.json','w')); print(g,'%.1f MB'%(o/1e6),'Knochen',len(ben))
    for a,g_ in((a,g),(f'/home/claude/figur/d3/aus_{g}_mars/',g+'_mars')):
      at=cv2.imread(a+'atlas.png',-1)
      if 'mars' in g_: # im Spiel ist das Licht hart: Weiss daempfen, Fugen vertiefen
          x=at[...,:3].astype(np.float32)/255; at[...,:3]=(255*np.clip(x**1.35*.84,0,1)+.5).astype(np.uint8)
      al=at[...,3]>127; b=at[...,:3].copy(); m=~cv2.dilate((b.sum(2)>0).astype(np.uint8),np.ones((3,3))).astype(bool); 
      # Loecher: Farbe vom Rand hineinziehen, damit keine dunklen Saeume entstehen
      f=al.astype(np.float32); q=cv2.blur(b.astype(np.float32)*f[...,None],(15,15))/np.maximum(cv2.blur(f,(15,15)),1e-3)[...,None]; b[~al]=q[~al]; cv2.imwrite(f'{Z}{g_}_atlas.png',np.dstack([b,al.astype(np.uint8)*255])); no=cv2.imread(a+'normal.png'); no[~al]=(255,128,128); cv2.imwrite(f'{Z}{g_}_normal.png',cv2.resize(no,(1024,1024),interpolation=cv2.INTER_AREA))
from mensch import CAT,A
for q,nr_ in enumerate((12,4,9,1)):
    f=next(x for x in CAT['eyebrows'] if x['id']==f'eyebrow{nr_:03}')['material']['diffuse']; im=cv2.imread(A+'textures/'+f,-1); cv2.imwrite(f'{Z}braue{q}.png',cv2.resize(im,(512,512*im.shape[0]//im.shape[1]),interpolation=cv2.INTER_AREA))
