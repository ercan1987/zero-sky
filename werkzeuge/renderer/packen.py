import numpy as np,cv2,json,os,sys,glob
R='/home/claude/r2/';S='/home/claude/nach-der-ebbe/'
def imp(p,kind,q):
    open(p+'.import','w').write(f'[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://{os.path.relpath(p,S)}"\n\n[params]\n\ncompress/mode={kind}\ncompress/high_quality=false\ncompress/lossy_quality={q}\nmipmaps/generate=false\nprocess/fix_alpha_border=true\nprocess/premult_alpha=false\ndetect_3d/compress_to=0\n')
def karten():
    os.makedirs(S+'szenen/karten',exist_ok=True)
    for n in ('alex','quadriga','oberbaum','kuppel','teufelsberg'):
        im=cv2.imread(R+f'out/{n}.ppm').astype(np.float32);em=np.fromfile(R+f'out/{n}_em.raw',np.float32).reshape(2000,3200,3)[...,::-1]
        k=cv2.resize(em,(800,500),interpolation=cv2.INTER_AREA);g=cv2.GaussianBlur(k,(0,0),3)*1.0+cv2.GaussianBlur(k,(0,0),14)*1.7
        g=cv2.resize(np.ascontiguousarray(g),(3200,2000));im=255-(255-im)*np.exp(-g*1.1);bl=cv2.GaussianBlur(im,(0,0),1.0);im=np.clip(im+(im-bl)*.45,0,255)
        cv2.imwrite(S+f'karten/{n}.png',im.astype(np.uint8));imp(S+f'karten/{n}.png',1,0.9)
        t=cv2.imread(R+f'out/{n}_key.ppm');cv2.imwrite(S+f'karten/{n}_tiefe.png',t);imp(S+f'karten/{n}_tiefe.png',0,1.0)
        d=json.load(open(R+f'out/{n}.json'));m=d['marks']
        if n=='kuppel':m['regler']=[int(9.4)+44,int(9.2)+44]
        json.dump({k:d[k] for k in('w','h','off','n','grid','light')},open(S+f'karten/{n}.json','w'),separators=(',',':'))
        o=['[gd_scene load_steps=2 format=3]','',f'[ext_resource type="Texture2D" path="res://karten/{n}.png" id="1"]','',f'[node name="{n.capitalize()}" type="Node2D"]','','[node name="Bild" type="Sprite2D" parent="."]','texture = ExtResource("1")','centered = false','','[node name="Marken" type="Node2D" parent="."]','']
        for a,(i,j) in m.items():
            x,y=i-44+.5,j-44+.5;o+=[f'[node name="{a}" type="Marker2D" parent="Marken"]',f'position = Vector2({1600+(x-y)*48:g}, {1000+(x+y)*24:g})','gizmo_extents = 26.0','']
        open(S+f'szenen/karten/{n}.tscn','w').write('\n'.join(o))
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
for a in sys.argv[1:]:globals()[a]()
