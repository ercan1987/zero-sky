"""Bilder fuer den Vorspann: python3 marsbild.py tiefhall|schwarm [breite] [proben]"""
import sys,bpy,bmesh,math,numpy as np; from mathutils import Vector,Matrix,noise
was=sys.argv[1]; B=int(sys.argv[2]) if len(sys.argv)>2 else 480; PR=int(sys.argv[3]) if len(sys.argv)>3 else 24
rng=np.random.default_rng(4); Z=lambda *a:Vector(a)
if was=='tiefhall': bpy.ops.wm.open_mainfile(filepath='/home/claude/figur/d3/m3.blend')
else: bpy.ops.wm.read_factory_settings(use_empty=True)
SCHATTEN=[]
sc=bpy.context.scene; hx=lambda h:tuple(((int(h[i:i+2],16)/255)**2.2) for i in(1,3,5))+(1,)
def mat(n,f,r=.6,m=0,em=0,f2=None,sk=4,bump=0,bs=8):
    x=bpy.data.materials.new(n); x.use_nodes=True; t=x.node_tree; b=next(q for q in t.nodes if q.type=='BSDF_PRINCIPLED'); b.inputs['Base Color'].default_value=hx(f); b.inputs['Roughness'].default_value=r; b.inputs['Metallic'].default_value=m
    if em: b.inputs['Emission Color'].default_value=hx(f); b.inputs['Emission Strength'].default_value=em
    k=t.nodes.new('ShaderNodeTexCoord').outputs['Object']
    if f2:
        no=t.nodes.new('ShaderNodeTexNoise'); no.inputs['Scale'].default_value=sk; no.inputs['Detail'].default_value=9; no.inputs['Roughness'].default_value=.65; t.links.new(k,no.inputs['Vector']); mr=t.nodes.new('ShaderNodeMapRange'); mr.inputs[1].default_value=.38; mr.inputs[2].default_value=.66; t.links.new(no.outputs[0],mr.inputs[0]); mi=t.nodes.new('ShaderNodeMix'); mi.data_type='RGBA'; mi.inputs[6].default_value=hx(f); mi.inputs[7].default_value=hx(f2); t.links.new(mr.outputs[0],mi.inputs[0]); t.links.new(mi.outputs[2],b.inputs['Base Color']); x['farbe']=1
    if bump:
        n2=t.nodes.new('ShaderNodeTexNoise'); n2.inputs['Scale'].default_value=bs; n2.inputs['Detail'].default_value=10; n2.inputs['Roughness'].default_value=.7; t.links.new(k,n2.inputs['Vector']); bu=t.nodes.new('ShaderNodeBump'); bu.inputs['Strength'].default_value=bump; bu.inputs['Distance'].default_value=.15; t.links.new(n2.outputs[0],bu.inputs['Height']); t.links.new(bu.outputs[0],b.inputs['Normal'])
    return x
def obj(n,me,m=None):
    o=bpy.data.objects.new(n,me); sc.collection.objects.link(o); 
    if m: me.materials.append(m)
    return o
def koerper(art,gr,ort,m,dreh=None,fase=0,seg=24):
    b=bmesh.new()
    if art=='w': bmesh.ops.create_cube(b,size=1)
    elif art=='z': bmesh.ops.create_cone(b,cap_ends=True,segments=seg,radius1=.5,radius2=.5,depth=1)
    elif art=='c': bmesh.ops.create_cone(b,cap_ends=True,segments=seg,radius1=.5,radius2=.28,depth=1)
    else: bmesh.ops.create_uvsphere(b,u_segments=seg,v_segments=seg//2,radius=.5)
    for v in b.verts: v.co=Vector(a*g for a,g in zip(v.co,gr))
    me=bpy.data.meshes.new('k'); b.to_mesh(me); b.free(); o=obj('k',me,m); o.location=ort
    if dreh is not None: o.rotation_euler=dreh.to_euler() if hasattr(dreh,'to_euler') else dreh
    if fase: q=o.modifiers.new('b','BEVEL'); q.width=fase; q.segments=3
    me.polygons.foreach_set('use_smooth',[True]*len(me.polygons)); me.set_sharp_from_angle(angle=math.radians(35)); return o
def kabel(ps,r,m):
    c=bpy.data.curves.new('c','CURVE'); c.dimensions='3D'; c.bevel_depth=r; s=c.splines.new('POLY'); s.points.add(len(ps)-1)
    for p,q in zip(s.points,ps): p.co=(*q,1)
    o=obj('c',c); c.materials.append(m); return o
def licht(ort,ziel,gr,kraft,f):
    l=bpy.data.lights.new('l','AREA'); l.size=gr; l.energy=kraft; l.color=hx(f)[:3]; o=obj('l',l); o.location=ort; o.rotation_euler=(Vector(ziel)-Vector(ort)).to_track_quat('-Z','Y').to_euler(); return o
def kamera(ort,ziel,mm): c=bpy.data.cameras.new('c'); c.lens=mm; c.clip_end=2000; o=obj('cam',c); o.location=ort; o.rotation_euler=(Vector(ziel)-Vector(ort)).to_track_quat('-Z','Y').to_euler(); sc.camera=o; return c
def welt(f,k): w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=hx(f); w.node_tree.nodes['Background'].inputs[1].default_value=k; return w
if was=='tiefhall':
    # Held von hinten, ohne Seil und Waffe
    held=[o for o in sc.objects if o.type in('MESH','CURVE','CURVES')]; BO=min((o.matrix_world@Vector(c)).z for o in held if o.type=='MESH' for c in o.bound_box if o.name.startswith('MSohle')); wur=obj('H',None) if False else bpy.data.objects.new('H',None); sc.collection.objects.link(wur)
    for o in list(held):
        if o.name.startswith(('MSeil','MHaken')) or o.get('teil')=='haken': bpy.data.objects.remove(o); continue
        w=o.matrix_world.copy(); o.parent=wur; o.matrix_world=w
    wur.location=(2.55,6.6,-BO+.02); wur.rotation_euler=(0,0,math.radians(168))
    for o in list(sc.objects):
        if o.type=='LIGHT': bpy.data.objects.remove(o)
    fels=mat('fels','#5a2f20',.95,0,0,'#2e1811',.35,.55,1.1); weiss=mat('weiss','#bdb6a6',.5,0,0,'#8f887a',1.2,.15,6); grau=mat('grau','#33393c',.6,0,0,'#22272a',2,.2,9); warm=mat('warm','#ffb565',.5,0,7); kalt=mat('kalt','#ffe2f2',.5,0,16); rot=mat('rot','#b8401f',.5); blatt=mat('blatt','#5d7a2c',.8,0,0,'#a89a3e',3); erde=mat('erde','#3a2a20',1,0,0,'#5a4636',5); boden=mat('boden','#6a5a4e',.75,0,0,'#46382f',.8,.35,3); stahl=mat('stahl','#7d8386',.4,.8)
    # Roehre
    nu,nv=150,170; V=[];F=[]
    for j in range(nv):
        y=-6+j*.95
        for i in range(nu):
            a=2*math.pi*i/nu; r=1+.10*noise.noise(Vector((math.cos(a)*2,math.sin(a)*2,y*.09)))*2+.05*noise.noise(Vector((math.cos(a)*6,math.sin(a)*6,y*.4)))*2+.02*math.sin(a*26+math.sin(y*.2)); kx=3*math.sin(y*.035); V.append((kx+15*r*math.cos(a),y,max(5.0+11.5*r*math.sin(a),-.3)))
    for j in range(nv-1):
        for i in range(nu): a=j*nu+i; b=j*nu+(i+1)%nu; F.append((a,b,b+nu,a+nu))
    me=bpy.data.meshes.new('r'); me.from_pydata(V,[],F); me.polygons.foreach_set('use_smooth',[True]*len(F)); obj('r',me,fels)
    # gemalte Wolken: Farbe oben in den Fels gemischt
    t=fels.node_tree; b=next(q for q in t.nodes if q.type=='BSDF_PRINCIPLED'); alt=b.inputs['Base Color'].links[0].from_socket; k=t.nodes.new('ShaderNodeTexCoord').outputs['Object']; sp=t.nodes.new('ShaderNodeSeparateXYZ'); t.links.new(k,sp.inputs[0])
    def N(typ,**kw): n=t.nodes.new(typ); [setattr(n,a,v) for a,v in kw.items()]; return n
    def rampe(s,a,c): n=N('ShaderNodeMapRange'); n.inputs[1].default_value=a; n.inputs[2].default_value=c; t.links.new(s,n.inputs[0]); return n.outputs[0]
    def mal(a,c): n=N('ShaderNodeMath',operation='MULTIPLY'); [t.links.new(x,n.inputs[i]) if not isinstance(x,float) else setattr(n.inputs[i],'default_value',x) for i,x in enumerate((a,c))]; return n.outputs[0]
    def rau(sk,d=8,st=(1,1,1),verz=0): m=N('ShaderNodeMapping'); m.inputs['Scale'].default_value=st; t.links.new(k,m.inputs['Vector']); n=N('ShaderNodeTexNoise'); n.inputs['Scale'].default_value=sk; n.inputs['Detail'].default_value=d; n.inputs['Distortion'].default_value=verz; t.links.new(m.outputs[0],n.inputs['Vector']); return n.outputs[0]
    def mi(f,a,c): n=N('ShaderNodeMix',data_type='RGBA'); t.links.new(f,n.inputs[0]); [t.links.new(x,n.inputs[i]) if not isinstance(x,str) else setattr(n.inputs[i],'default_value',hx(x)) for i,x in((6,a),(7,c))]; return n.outputs[2]
    farbe=mal(rampe(sp.outputs[2],9.4,11.6),rampe(rau(.45,12),.66,.60)); wol=rampe(rau(.13,5,(1,.42,1),.15),.47,.60); blau=mi(wol,'#5a9cc0','#efe9da'); t.links.new(mi(farbe,alt,blau),b.inputs['Base Color'])
    kx=lambda y:3*math.sin(y*.035)
    me=bpy.data.meshes.new('b'); q=[(kx(y)+s*12,y,.0) for y in np.linspace(-6,150,80) for s in(-1,1)]; me.from_pydata(q,[],[(2*i,2*i+1,2*i+3,2*i+2) for i in range(79)]); obj('b',me,boden)
    # Gartenterrassen
    for s in(-1,1):
        for st in range(3):
            for i in range(17):
                y=9+i*6.2+st*1.1; x=kx(y)+s*(5.0+st*2.2); z=.55+st*1.25; w=math.atan2(kx(y+1)-kx(y-1),2); D=Matrix.Rotation(-w,3,'Z'); koerper('w',(1.7,5.2,.5),(x,y,z-.1),weiss,D,.06); koerper('w',(1.5,5.0,.1),(x,y,z+.15),erde,D); koerper('w',(1.9,.12,z),(x,y-2.4,z/2-.1),grau,D); koerper('w',(.10,5.0,.05),(x,y,z+1.28),kalt,D); koerper('w',(.26,5.1,.06),(x,y,z+1.33),grau,D)
                for e in(-2.4,2.4): koerper('z',(.05,.05,1.3),(x+s*.6,y+e,z+.7),stahl)
                leer=rng.random()<.42; anz=0 if leer else int(rng.integers(10,34))
                for _ in range(anz if y<75 else anz//3):
                    px,py=x+rng.uniform(-.62,.62),y+rng.uniform(-2.3,2.3); h=rng.uniform(.10,.42)
                    for _k in range(3): a=rng.random()*6.3; koerper('k',(.05,.16,h),(px+.05*math.cos(a),py+.05*math.sin(a),z+.2+h*.4),blatt,Matrix.Rotation(a,3,'Z')@Matrix.Rotation(rng.uniform(.2,.7),3,'X'),seg=6)
    # Wohnkapseln in der Wand
    for s in(-1,1):
        for i in range(15):
            for st in range(3):
                y=14+i*8.2+rng.uniform(-1,1); x=kx(y)+s*(12.6-st*.55+rng.uniform(-.2,.2)); z=5.0+st*2.55+rng.uniform(-.2,.2); D=Matrix.Rotation(math.radians(90),3,'Y'); koerper('z',(2.3,2.6,3.2),(x,y,z),weiss,D,.12,20); koerper('z',(1.5,1.7,.12),(x-s*1.62,y,z),grau,D,.02,20)
                if rng.random()<.78: koerper('z',(1.25,1.45,.14),(x-s*1.64,y,z),warm if rng.random()<.8 else kalt,D,.02,20)
                koerper('w',(1.2,3.0,.08),(x-s*2.0,y,z-1.25),grau)
        kabel([(kx(y)+s*(9.7),y,4.2+.3*math.sin(y*.5)) for y in np.linspace(2,130,70)],.16,stahl); kabel([(kx(y)+s*(9.4),y,4.7+.25*math.sin(y*.4+1)) for y in np.linspace(2,130,70)],.09,rot)
    # Stege quer
    for y in(34,62,94):
        koerper('w',(19,1.6,.14),(kx(y),y,6.3),grau); [koerper('w',(19,.05,.05),(kx(y),y+e,7.3),stahl) for e in(-.8,.8)]; [koerper('w',(.05,.05,1),(kx(y)+a,y-.8,6.8),stahl) for a in np.linspace(-9,9,19)]
    # Leute auf dem Weg, klein und fern
    KO=bpy.data.collections.new('Leute')
    for o in [wur]+list(wur.children): KO.objects.link(o)
    for i in range(17):
        y=rng.uniform(13,64); x=kx(y)+rng.choice((-1,1))*rng.uniform(.5,3.6); w=rng.uniform(0,6.28); q=.93+rng.random()*.12; e=bpy.data.objects.new('I',None); e.instance_type='COLLECTION'; e.instance_collection=KO; sc.collection.objects.link(e); M=Matrix.Translation((x,y,0))@Matrix.Rotation(w,4,'Z')@Matrix.Scale(q,4)@Matrix.Translation((-wur.location.x,-wur.location.y,0)); e.matrix_world=M
    for i in range(0): koerper('k',(.42,.3,1.15),(x,y,.95),weiss if i%3 else grau,seg=12); koerper('k',(.23,.24,.27),(x,y,1.62),mat('h','#8a6a55'),seg=10); [koerper('k',(.16,.18,.85),(x+e,y,.42),grau,seg=8) for e in(-.1,.1)]
    welt('#c08a70',.05); [licht((kx(y),y,10.2),(kx(y),y,0),5,700,'#ffd9b8') for y in(18,44,74,108)]; [licht((kx(y)+s*5.5,y,8.0),(kx(y)-s*1.5,y+4,16),3.0,900,'#ffe9d2') for y in (6,22,40,62,90,120) for s in(-1,1)]; licht((5.5,2.2,5.5),(2.4,6.6,1.0),1.6,190,'#ffe6cf'); licht((-1.0,9.5,2.6),(2.5,6.6,1.2),1.2,120,'#ffd2ea')
    kamera((.2,-.6,2.15),(.9,24,4.35),25); hoch=B*10//16
else:
    erd=bpy.data.materials.new('erd'); erd.use_nodes=True; t=erd.node_tree; b=next(q for q in t.nodes if q.type=='BSDF_PRINCIPLED'); k=t.nodes.new('ShaderNodeTexCoord').outputs['Object']
    def N(typ,**kw): n=t.nodes.new(typ); [setattr(n,a,v) for a,v in kw.items()]; return n
    def L(a,c): t.links.new(a,c)
    def ma(op,a,c=0.): n=N('ShaderNodeMath',operation=op); [L(x,n.inputs[i]) if not isinstance(x,(int,float)) else setattr(n.inputs[i],'default_value',x) for i,x in enumerate((a,c))]; return n.outputs[0]
    def rau(sk,d,v,st=(1,1,1)): m=N('ShaderNodeMapping'); m.inputs['Scale'].default_value=st; L(k,m.inputs['Vector']); n=N('ShaderNodeTexNoise'); n.inputs['Scale'].default_value=sk; n.inputs['Detail'].default_value=d; n.inputs['Roughness'].default_value=.62; n.inputs['Distortion'].default_value=v; L(m.outputs[0],n.inputs['Vector']); return n.outputs[0]
    def ra(s,a,c): n=N('ShaderNodeMapRange'); n.inputs[1].default_value=a; n.inputs[2].default_value=c; L(s,n.inputs[0]); return n.outputs[0]
    def mi(f,a,c): n=N('ShaderNodeMix',data_type='RGBA'); L(f,n.inputs[0]); [L(x,n.inputs[i]) if not isinstance(x,str) else setattr(n.inputs[i],'default_value',hx(x)) for i,x in((6,a),(7,c))]; return n.outputs[2]
    c=mi(ra(rau(.16,14,1.6,(1,1,1.8)),.36,.64),'#4c4a48','#b2a99c'); c=mi(ma('MULTIPLY',ra(rau(.5,12,2.2,(1,1,2.6)),.52,.7),.6),c,'#6b5a4c'); L(c,b.inputs['Base Color']); b.inputs['Roughness'].default_value=.95
    bu=N('ShaderNodeBump'); bu.inputs['Strength'].default_value=.6; bu.inputs['Distance'].default_value=.25; L(rau(.55,14,1.5,(1,1,2)),bu.inputs['Height']); L(bu.outputs[0],b.inputs['Normal'])
    # der Schwarm: Lichter in Reih und Glied, in Feldern, mit Luecken
    se=N('ShaderNodeSeparateXYZ'); L(k,se.inputs[0]); lon=ma('ARCTAN2',se.outputs[1],se.outputs[0]); lat=ma('ARCSINE',ma('DIVIDE',se.outputs[2],20.)); AN=540.
    pu=ma('MULTIPLY',ra(ma('SINE',ma('MULTIPLY',lon,AN)),.86,.98),ra(ma('SINE',ma('MULTIPLY',lat,AN)),.86,.98)); fel=ra(rau(.20,3,.4),.47,.56); em=ma('MULTIPLY',ma('MULTIPLY',pu,fel),ma('ADD',.15,ma('MULTIPLY',ra(rau(2.5,2,0),.45,.7),1.)))
    b.inputs['Emission Color'].default_value=(.62,.86,1,1); L(ma('MULTIPLY',em,7.),b.inputs['Emission Strength'])
    e=koerper('k',(40,40,40),(9,58,-15),erd,(.35,.2,.4),seg=192)
    atm=bpy.data.materials.new('a'); atm.use_nodes=True; t=atm.node_tree; t.nodes.clear(); ou=t.nodes.new('ShaderNodeOutputMaterial'); lw=t.nodes.new('ShaderNodeLayerWeight'); lw.inputs[0].default_value=.22; emi=t.nodes.new('ShaderNodeEmission'); emi.inputs[0].default_value=(.45,.55,.62,1); emi.inputs[1].default_value=.55; tr=t.nodes.new('ShaderNodeBsdfTransparent'); mx=t.nodes.new('ShaderNodeMixShader'); p=t.nodes.new('ShaderNodeMath'); p.operation='POWER'; p.inputs[1].default_value=3.; t.links.new(lw.outputs[1],p.inputs[0]); t.links.new(p.outputs[0],mx.inputs[0]); t.links.new(tr.outputs[0],mx.inputs[1]); t.links.new(emi.outputs[0],mx.inputs[2]); t.links.new(mx.outputs[0],ou.inputs[0]); koerper('k',(40.7,40.7,40.7),(9,58,-15),atm,seg=128)
    we=mat('we','#cfc9bb',.45,0,0,'#a8a294',2.5,.1,8); gr=mat('gr','#2c3134',.5,.2); ro=mat('ro','#c2462b',.45); st=mat('st','#8b8f90',.3,.9); wa=mat('wa','#ffc27a',.5,0,12); so=mat('so','#16202e',.25,.3); gl=mat('gl','#8fd8ff',.5,0,30)
    def schiff(ort,gr_,D):
        W=bpy.data.objects.new('S',None); sc.collection.objects.link(W); vor={o.name for o in sc.objects}; RX=Matrix.Rotation(math.radians(90),3,'X')
        koerper('z',(1.0,1.0,5.2),(0,0,0),we,RX,.08,40); koerper('z',(1.03,1.03,.30),(0,-1.5,0),ro,RX,.01,40); koerper('z',(1.03,1.03,.10),(0,-1.95,0),ro,RX,.01,40); koerper('k',(1.0,1.3,1.0),(0,-2.6,0),we,seg=32); koerper('z',(.75,.75,.2),(0,-3.02,0),gr,RX,.03,28)
        for y in(-.6,.9): koerper('z',(1.1,1.1,.16),(0,y,0),gr,RX,.02,40)
        for a in range(4):
            w=math.radians(45+90*a); d=Z(math.cos(w),0,math.sin(w)); koerper('z',(.16,.16,.9),d*.85+Z(0,.15,0),st,d.to_track_quat('Z','Y').to_matrix()); q=koerper('c',(1.05,1.05,1.05),d*1.42+Z(0,.15,0),we,RX.inverted(),.06,32); koerper('z',(1.09,1.09,.10),d*1.42+Z(0,-.12,0),ro,RX,.01,32); koerper('z',(1.12,1.12,.14),d*1.42+Z(0,.66,0),gr,RX,.03,32)
        koerper('w',(.12,1.3,.12),(0,3.1,0),st); [koerper('k',(.95,.95,.95),(math.cos(a)*.62,3.0,math.sin(a)*.62),st,seg=28) for a in(0,2.09,4.19)]; [koerper('c',(.62,.62,.7),(math.cos(a)*.5,4.0,math.sin(a)*.5),gr,RX,0,28) for a in(0,2.09,4.19)]
        for s in(-1,1): koerper('w',(3.4,1.15,.03),(s*2.75,1.9,0),so); [koerper('w',(.03,1.17,.045),(s*(1.2+j*.62),1.9,0),st) for j in range(6)]; koerper('w',(.7,.06,.06),(s*.8,1.9,0),st)
        for i in range(9): a=i*.7; koerper('k',(.09,.09,.09),(math.cos(a)*.51,-1.0+.22*(i%3),math.sin(a)*.51),wa,seg=8)
        for o in list(sc.objects):
            if o.name not in vor and o is not W: o.parent=W; o.visible_shadow=False
        W.location=ort; W.scale=(gr_,)*3; W.rotation_euler=D
    schiff((-3.3,15.2,1.7),1.0,(math.radians(-24),math.radians(28),math.radians(158))); schiff((3.6,25,3.9),.9,(math.radians(-20),math.radians(-35),math.radians(166))); schiff((-.2,37,6.6),.9,(math.radians(-18),math.radians(80),math.radians(172)))
    w=welt('#000000',1); t=w.node_tree; k=t.nodes.new('ShaderNodeTexCoord').outputs['Generated']; vo=t.nodes.new('ShaderNodeTexVoronoi'); vo.inputs['Scale'].default_value=260; t.links.new(k,vo.inputs['Vector']); r=t.nodes.new('ShaderNodeMapRange'); r.inputs[1].default_value=.055; r.inputs[2].default_value=.0; t.links.new(vo.outputs[0],r.inputs[0]); se=t.nodes.new('ShaderNodeSeparateColor'); t.links.new(vo.outputs[1],se.inputs[0]); m=t.nodes.new('ShaderNodeMath'); m.operation='POWER'; m.inputs[1].default_value=9; t.links.new(se.outputs[0],m.inputs[0]); m2=t.nodes.new('ShaderNodeMath'); m2.operation='MULTIPLY'; t.links.new(r.outputs[0],m2.inputs[0]); t.links.new(m.outputs[0],m2.inputs[1]); m3=t.nodes.new('ShaderNodeMath'); m3.operation='MULTIPLY'; m3.inputs[1].default_value=9; t.links.new(m2.outputs[0],m3.inputs[0]); bg=t.nodes['Background']; bg.inputs[0].default_value=(.85,.92,1,1); t.links.new(m3.outputs[0],bg.inputs[1])
    s=bpy.data.lights.new('s','SUN'); s.energy=4.2; s.angle=.01; s.color=(1,.93,.84); o=obj('s',s); o.rotation_euler=Vector((1.0,.62,-.42)).to_track_quat('-Z','Y').to_euler(); licht((3,4,-3),(-3,15,2),6,420,'#b9ccd8'); licht((9,14,2),(3.6,25,4),6,420,'#b9ccd8')
    kamera((0,0,3.2),(1.2,40,1.0),32); hoch=B*10//16
sc.render.engine='CYCLES'; sc.cycles.device='CPU'; sc.cycles.samples=PR; sc.cycles.use_adaptive_sampling=True; sc.cycles.max_bounces=6
try: sc.cycles.use_denoising=True; sc.cycles.denoiser='OPENIMAGEDENOISE'
except Exception as e: print('ohne Entrauschen',e)
sc.render.resolution_x=B; sc.render.resolution_y=hoch; sc.render.resolution_percentage=100; sc.render.film_transparent=False; sc.view_settings.view_transform='AgX'; sc.view_settings.look='AgX - Medium High Contrast'; sc.view_settings.exposure=.72 if was=='tiefhall' else .2; sc.render.image_settings.file_format='PNG'; sc.render.image_settings.color_mode='RGB'; sc.render.filepath=f'/home/claude/figur/vorspann/{was}.png'; bpy.ops.render.render(write_still=True)
