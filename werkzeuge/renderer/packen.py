import numpy as np,cv2,json,os,sys,glob
R='/home/claude/r2/';S='/home/claude/nach-der-ebbe/'
def imp(p,kind,q):
    open(p+'.import','w').write(f'[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://{os.path.relpath(p,S)}"\n\n[params]\n\ncompress/mode={kind}\ncompress/high_quality=false\ncompress/lossy_quality={q}\nmipmaps/generate=false\nprocess/fix_alpha_border=true\nprocess/premult_alpha=false\ndetect_3d/compress_to=0\n')
def dinge(n,d,m,Q):
    # Umrisse der benutzbaren Dinge (Maske, Linie, Schein) in einen Atlas; Zugangsfeld aus dem Raster
    from collections import deque
    o=cv2.imread(Q+f'{n}_obj.pgm',0);g=d['grid'];N=88;ok=lambda i,j:0<=i<N and 0<=j<N and g[j*N+i] in '02'
    sx,sy=m['start'];s=min(((abs(i)+abs(j),sx+i,sy+j) for i in range(-6,7) for j in range(-6,7) if ok(sx+i,sy+j)))[1:]
    q=deque([s]);seen={s}
    while q:
        x,y=q.popleft()
        for a,b in((1,0),(-1,0),(0,1),(0,-1)):
            if ok(x+a,y+b) and (x+a,y+b) not in seen:seen.add((x+a,y+b));q.append((x+a,y+b))
    P=24;W=2560 if n=='tokio_ring' else 2048;x=y=h=0;teile=[];aus={}
    for k,name in enumerate(d['dinge']):
        ma=(o==k+1).astype(np.uint8);ma=cv2.morphologyEx(ma,cv2.MORPH_CLOSE,np.ones((9,9),np.uint8))
        c,l,st,_=cv2.connectedComponentsWithStats(ma);
        for i in range(1,c):
            if st[i,4]<60:ma[l==i]=0
        if not ma.any():print("UNSICHTBAR",n,name);continue
        ys,xs=np.where(ma);x0,x1,y0,y1=max(xs.min()-P,0),min(xs.max()+P+1,3200),max(ys.min()-P,0),min(ys.max()+P+1,2000);t=ma[y0:y1,x0:x1]
        dist=cv2.distanceTransform(1-t,cv2.DIST_L2,5);li=np.where(t>0,0,np.clip(4.2-dist,0,1));sc=np.where(t>0,0,np.exp(-dist/8.)*np.clip((P-2-dist)/6,0,1))
        b=np.dstack([sc*255,cv2.GaussianBlur(li.astype(np.float32),(0,0),.7)*255,t*255]).clip(0,255).astype(np.uint8)
        # Fusspunkt je Spalte -> Feld auf dem Boden
        fuss=[]
        for cx in range(int(xs.min()),int(xs.max())+1,8):
            r=ys[xs==cx]
            if len(r):a=(cx-1600)/48;bb=(r.max()-6-1000)/24;fuss.append(((a+bb)/2+44,(bb-a)/2+44))
        fuss=np.array(fuss);z=min(seen,key=lambda c:(((fuss-np.array([c[0]+.5,c[1]+.5]))**2).sum(1).min()+.0004*((c[0]+.5-fuss[:,0].mean())**2+(c[1]+.5-fuss[:,1].mean())**2)))
        wt=((fuss-np.array([z[0]+.5,z[1]+.5]))**2).sum(1).min()**.5
        if wt>2.2:print('WEIT WEG',n,name,round(wt,1))
        m[name]=list(z);hh,ww=t.shape
        if x+ww>W:x=0;y+=h;h=0
        teile.append((b,x,y));kf=fuss[len(fuss)//2];aus[name]={'r':[int(x0),int(y0),ww,hh],'a':[x,y],'k':[int(kf[0]),int(kf[1])]};x+=ww;h=max(h,hh)
    A=np.zeros((y+h,W,3),np.uint8)
    for b,x,y in teile:A[y:y+b.shape[0],x:x+b.shape[1]]=b
    cv2.imwrite(S+f'karten/{n}_dinge.png',A);imp(S+f'karten/{n}_dinge.png',0,1.0);print(n,'dinge',A.shape,list(aus));return aus
def karten():
    for n in ('alex','quadriga','oberbaum','kuppel','teufelsberg'):
        im=cv2.imread(R+f'out/{n}.ppm').astype(np.float32);em=np.fromfile(R+f'out/{n}_em.raw',np.float32).reshape(2000,3200,3)[...,::-1]
        k=cv2.resize(em,(800,500),interpolation=cv2.INTER_AREA);g=cv2.GaussianBlur(k,(0,0),3)*1.0+cv2.GaussianBlur(k,(0,0),14)*1.7
        g=cv2.resize(np.ascontiguousarray(g),(3200,2000));im=255-(255-im)*np.exp(-g*1.1);bl=cv2.GaussianBlur(im,(0,0),1.0);im=np.clip(im+(im-bl)*.45,0,255)
        cv2.imwrite(S+f'karten/{n}.png',im.astype(np.uint8));imp(S+f'karten/{n}.png',1,0.9)
        t=cv2.imread(R+f'out/{n}_key.ppm');cv2.imwrite(S+f'karten/{n}_tiefe.png',t);imp(S+f'karten/{n}_tiefe.png',0,1.0)
        daten(n)
def daten(n,Q=None):
    if 1:
        d=json.load(open((Q or R+'out/')+f'{n}.json'));m=d['marks']
        dg=dinge(n,d,m,Q or R+'out/')
        json.dump({**{k:d[k] for k in('w','h','off','n','grid','light')},'dinge':dg},open(S+f'karten/{n}.json','w'),separators=(',',':'))
        o=['[gd_scene load_steps=2 format=3]','',f'[ext_resource type="Texture2D" path="res://karten/{n}.png" id="1"]','',f'[node name="{n.capitalize()}" type="Node2D"]','','[node name="Bild" type="Sprite2D" parent="."]','texture = ExtResource("1")','centered = false','','[node name="Marken" type="Node2D" parent="."]','']
        for a,(i,j) in m.items():
            x,y=i-44+.5,j-44+.5;o+=[f'[node name="{a}" type="Marker2D" parent="Marken"]',f'position = Vector2({1600+(x-y)*48:g}, {1000+(x+y)*24:g})','gizmo_extents = 26.0','']
        open(S+f'szenen/karten/{n}.tscn','w').write('\n'.join(o))
def probe():
    for n in ('alex','quadriga','oberbaum','kuppel','teufelsberg'):daten(n,R+'outo/')
NF=[4,8,5,1,6]
def figuren():
    for p in sorted(glob.glob(R+'spr/*.raw')):
        n=os.path.basename(p)[:-4];d=np.fromfile(p,np.uint8).reshape(-1,240,260,4);full=len(d)==192
        if not full and len(d)!=96:print('unvollstaendig',n,len(d));continue
        d=d.copy();x=np.arange(260);r=np.clip((258-x)/70.,0,1);r=r*r*(3-2*r);y=np.arange(240);r2=np.clip((238-y)/14.,0,1);sch=d[...,3]<205;w=(r[None,None,:]*r2[None,:,None]);d[...,3]=np.where(sch,d[...,3]*w,d[...,3]).astype(np.uint8)
        fr=[]
        for f in d:
            a=f[...,3]>6;ys=np.where(a.any(1))[0];xs=np.where(a.any(0))[0];fr.append((xs[0],ys[0],xs[-1]+1,ys[-1]+1))
        order=sorted(range(len(d)),key=lambda i:-(fr[i][3]-fr[i][1]));W=3400 if n.startswith("drohne") else 2048;x=y=h=0;pos={}
        for i in order:
            w,hh=fr[i][2]-fr[i][0]+2,fr[i][3]-fr[i][1]+2
            if x+w>W:x=0;y+=h;h=0
            pos[i]=(x,y);x+=w;h=max(h,hh)
        H=y+h;at=np.zeros((H,W,4),np.uint8);out=[]
        for i in range(len(d)):
            a,b,c,e=fr[i];X,Y=pos[i];at[Y:Y+e-b,X:X+c-a]=d[i][b:e,a:c];out.append([int(v) for v in(X,Y,c-a,e-b,a-130,b-172)])
        an={};o=0
        for k in range(5 if full else 2):an[str(k)]=o;o+=NF[k]*8
        cv2.imwrite(S+f'figuren/{n}.png',at[...,[2,1,0,3]]);imp(S+f'figuren/{n}.png',1,0.86);json.dump({'an':an,'f':out},open(S+f'figuren/{n}.json','w'),separators=(',',':'));print(n,W,H)
def rest():
    for p in glob.glob(R+'t/p_*.ppm'):
        n=os.path.basename(p)[2:-4];im=cv2.imread(p);cv2.imwrite(S+f'portraits/{n}.png',im);imp(S+f'portraits/{n}.png',1,0.9)
    for p in glob.glob(R+'t/i_*.raw'):
        n=os.path.basename(p)[2:-4];im=np.fromfile(p,np.uint8).reshape(128,128,4);cv2.imwrite(S+f'icons/{n}.png',im[...,[2,1,0,3]]);imp(S+f'icons/{n}.png',0,1)
    im=cv2.imread(R+'t/p_strippe.ppm');cv2.imwrite(S+'icons/app.png',cv2.resize(im,(256,256),interpolation=cv2.INTER_AREA));imp(S+'icons/app.png',0,1)
# --- Die Welt: Staedte als webp, damit das Repo klein bleibt
WELT=("newyork","london","paris","istanbul","kairo","dubai","mumbai","shanghai","tokio","rio","tokio_markt","tokio_ring","see","newyork_coney","london_sperrwerk","paris_spiegel","istanbul_insel","kairo_alexandria","dubai_eis","mumbai_werft","shanghai_garten","rio_wald")
def webp(p,im,q=95,kind=1,iq=.9):cv2.imwrite(p,im,[cv2.IMWRITE_WEBP_QUALITY,q]);imp(p,kind,iq)
def welt(nur=None):
    for n in (nur or WELT):
        if not os.path.exists(R+f'outw/{n}.json'):continue
        im=cv2.imread(R+f'outw/{n}.ppm').astype(np.float32)
        if im.shape[1]!=3200:print('nur Vorschau',n);continue
        em=np.fromfile(R+f'outw/{n}_em.raw',np.float32).reshape(2000,3200,3)[...,::-1]
        k=cv2.resize(np.ascontiguousarray(em),(800,500),interpolation=cv2.INTER_AREA);g=cv2.GaussianBlur(k,(0,0),3)*1.0+cv2.GaussianBlur(k,(0,0),14)*1.7
        g=cv2.resize(g,(3200,2000));im=255-(255-im)*np.exp(-g*1.1);bl=cv2.GaussianBlur(im,(0,0),1.0);im=np.clip(im+(im-bl)*.45,0,255).astype(np.uint8)
        webp(S+f'karten/{n}.webp',im);webp(S+f'karten/{n}_tiefe.webp',cv2.imread(R+f'outw/{n}_key.ppm'),101,0,1.0)
        daten(n,R+'outw/');os.remove(S+f'karten/{n}_dinge.png.import');d=cv2.imread(S+f'karten/{n}_dinge.png');os.remove(S+f'karten/{n}_dinge.png');webp(S+f'karten/{n}_dinge.webp',d,101,0,1.0)
        t=open(S+f'szenen/karten/{n}.tscn').read().replace(f'karten/{n}.png',f'karten/{n}.webp');open(S+f'szenen/karten/{n}.tscn','w').write(t)
        a=json.load(open(S+f'karten/{n}.json'))['dinge']
        for ding,por in {'kairo':[('sphinx','sphinx')],'newyork_coney':[('orgel','ny_orgel'),('hebel','ny_hebel'),('traeger','ny_traeger')],'london_sperrwerk':[('tor6','ld_tor'),('gezeiten','ld_gezeiten'),('funk','ld_funk')],'paris_spiegel':[('spiegel','ps_spiegel_'),('vitrine','ps_vitrine'),('grammophon','ps_grammophon'),('beete','ps_beete')],'istanbul_insel':[('tank','is_tank'),('liegen','is_liegen'),('napf','is_napf')],'kairo_alexandria':[('regal','ka_regal'),('karren','ka_karren'),('linse','ka_linse'),('brett','ka_brett')],'dubai_eis':[('riss','du_riss'),('bohrkern','du_bohrkern'),('ladung','du_ladung'),('kessel','du_kessel')],'mumbai_werft':[('klappe','mu_klappe'),('winde','mu_winde'),('tafel','mu_tafel'),('dosen','mu_dosen')],'shanghai_garten':[('tisch','sh_tisch'),('becken','sh_becken'),('kartei','sh_kartei'),('bild','sh_bild')],'rio_wald':[('pegel','ri_pegel'),('setzlinge','ri_setzlinge'),('meiler','ri_meiler'),('seile','ri_seile')],'tokio':[('automat','tk_automat'),],'tokio_markt':[('kern','tk_kern'),('buero','tk_buero'),('wanne','tk_wanne'),('kessel','tk_kessel')],'tokio_ring':[('weiche','tk_weiche'),('liegen','tk_liegen'),('grab','tk_grab')],'dubai':[('kapseln','du_kapseln')],'newyork':[('tafel','ny_tafel')],'london':[('pumpe','ld_pumpe')],'paris':[('ofen','ps_ofen'),('aufzug','ps_aufzug')],'istanbul':[('schloss','is_schloss')],'mumbai':[('dabba','mu_dabba'),('kasten','mu_kasten')],'shanghai':[('server','sh_server'),('werkbank','sh_werkbank')],'rio':[('motor','ri_motor'),('boxen','ri_boxen'),('gondel','ri_gondel')]}.get(n,[]):
            x,y,w,h=a[ding]['r'];cx,cy=x+w//2,y+h//2
            r=max(w,h)//2+4
            if ding=='sphinx':r=int(r*.62);cx+=int(w*.12);cy-=int(h*.12)
            r=min(r,cy,cx,2000-cy,3200-cx);webp(S+f'portraits/{por}.webp',cv2.resize(im[cy-r:cy+r,cx-r:cx+r],(360,360),interpolation=cv2.INTER_AREA if r>180 else cv2.INTER_CUBIC))
def weltfiguren():
    global R
    import shutil
    alt=R
    for p in sorted(glob.glob(R+'sprw/*.raw')):
        n=os.path.basename(p)[:-4]
        if n in ('pip_4','zehn_0'):continue # Begleiter bleiben png im Hauptpaket
        if os.path.exists(S+f'figuren/{n}.webp') and os.path.getmtime(S+f'figuren/{n}.webp')>os.path.getmtime(p):continue
        os.makedirs(R+'einz/spr',exist_ok=True)
        for q in glob.glob(R+'einz/spr/*'):os.remove(q)
        os.symlink(p,R+f'einz/spr/{n}.raw');R=alt+'einz/';figuren();R=alt
        im=cv2.imread(S+f'figuren/{n}.png',-1);os.remove(S+f'figuren/{n}.png');os.remove(S+f'figuren/{n}.png.import');webp(S+f'figuren/{n}.webp',im,95,1,.86)
def weltrest():
    for n in (n for n in (open(R+'neu.txt').read()+' '+open(R+'neu10.txt').read()+' '+open(R+'neu11.txt').read()).split()+['ismail'] if n not in ('pip','zehn')):webp(S+f'portraits/{n}.webp',cv2.imread(R+f't/p_{n}.ppm'))
    for neu,alt,dh in(('klinge2','messer',75),('haken2','haken',-60),('beil2','axt',-120),('nagler2','nagler',60),('harpune2','harpune',70),('pistole2','pistole',-70)):
        im=cv2.imread(S+f'icons/{alt}.png',-1);h=cv2.cvtColor(im[...,:3],cv2.COLOR_BGR2HSV);h[...,0]=(h[...,0].astype(int)+dh//2)%180;h[...,1]=np.clip(h[...,1].astype(int)+40,0,255);im[...,:3]=cv2.cvtColor(h,cv2.COLOR_HSV2BGR);cv2.imwrite(S+f'icons/{neu}.png',im);imp(S+f'icons/{neu}.png',0,1)
for a in sys.argv[1:]:globals()[a]()
