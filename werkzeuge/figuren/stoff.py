import bpy
from pack import A
TX=A+'textures/'
def _hex(h):
    h=h.lstrip('#'); f=lambda c:(c/12.92 if c<=.04045 else ((c+.055)/1.055)**2.4); return tuple(f(int(h[i:i+2],16)/255) for i in(0,2,4))+(1,)
class Mat:
    def __init__(s,name):
        s.m=bpy.data.materials.new(name); s.m.use_nodes=True; s.t=s.m.node_tree; s.n=s.t.nodes; s.l=s.t.links
        s.b=next(n for n in s.n if n.type=='BSDF_PRINCIPLED'); s.h=None
    def add(s,typ,**k):
        n=s.n.new(typ)
        for a,v in k.items():
            if a.startswith('i_'): n.inputs[a[2:].replace('_',' ')].default_value=v
            else: setattr(n,a,v)
        return n
    def link(s,a,b): s.l.new(a,b)
    def bild(s,f,farbe=True):
        i=bpy.data.images.load(TX+f,check_existing=True); i.colorspace_settings.name='sRGB' if farbe else 'Non-Color'
        return s.add('ShaderNodeTexImage',image=i)
    def koord(s): return s.add('ShaderNodeTexCoord').outputs['Object']
    def rausch(s,sk,det=6,rau=.6,verz=0): 
        n=s.add('ShaderNodeTexNoise'); n.inputs['Scale'].default_value=sk; n.inputs['Detail'].default_value=det; n.inputs['Roughness'].default_value=rau; n.inputs['Distortion'].default_value=verz; s.link(s.koord(),n.inputs['Vector']); return n.outputs[0]
    def rampe(s,v,a,b):
        n=s.add('ShaderNodeMapRange',clamp=True); n.inputs['From Min'].default_value=a; n.inputs['From Max'].default_value=b; s.link(v,n.inputs['Value']); return n.outputs[0]
    def rechne(s,op,a,b):
        n=s.add('ShaderNodeMath',operation=op)
        for i,x in enumerate((a,b)):
            if isinstance(x,(int,float)): n.inputs[i].default_value=x
            else: s.link(x,n.inputs[i])
        return n.outputs[0]
    def misch(s,f,a,b,art='MIX'):
        n=s.add('ShaderNodeMix',data_type='RGBA',blend_type=art)
        for i,x in ((0,f),(6,a),(7,b)):
            if isinstance(x,str): x=_hex(x)
            if isinstance(x,(int,float,tuple)): n.inputs[i].default_value=x
            else: s.link(x,n.inputs[i])
        return n.outputs[2]
    def aus(s,farbe=None,rau=None,metall=None,hoehe=None,staerke=.3,tiefe=.002,normal=None,alpha=None):
        for x,k in((farbe,'Base Color'),(rau,'Roughness'),(metall,'Metallic'),(alpha,'Alpha')):
            if x is None: continue
            if isinstance(x,str): x=_hex(x)
            if isinstance(x,(int,float,tuple)): s.b.inputs[k].default_value=x
            else: s.link(x,s.b.inputs[k])
        v=None
        if normal: 
            q=s.add('ShaderNodeNormalMap'); s.link(s.bild(normal,False).outputs[0],q.inputs['Color']); v=q.outputs[0]
        if hoehe is not None:
            q=s.add('ShaderNodeBump'); q.inputs['Strength'].default_value=staerke; q.inputs['Distance'].default_value=tiefe; s.link(hoehe,q.inputs['Height'])
            if v is not None: s.link(v,q.inputs['Normal'])
            v=q.outputs[0]
        if v is not None: s.link(v,s.b.inputs['Normal'])
        return s.m
    def ecken(s,d=.05):
        n=s.add('ShaderNodeAmbientOcclusion',samples=6); n.inputs['Distance'].default_value=d; return n.outputs['AO']
    def kanten(s,a=.52,b=.58): return s.rampe(s.add('ShaderNodeNewGeometry').outputs['Pointiness'],a,b)
    def hoehe(s): 
        q=s.add('ShaderNodeSeparateXYZ'); s.link(s.koord(),q.inputs[0]); return q.outputs[2]
    def dreck(s,c,menge=.6,farbe='#2a2119',boden=-.78):
        """Schmutz in Falten, Flecken und vom Boden herauf"""
        fl=s.rampe(s.rausch(7,8,.7,1),.45,.72); f=s.rechne('MULTIPLY',fl,menge*.7); c=s.misch(f,c,farbe)
        ao=s.rechne('SUBTRACT',1,s.rampe(s.ecken(.045),.35,1)); c=s.misch(s.rechne('MULTIPLY',ao,menge),c,farbe)
        g=s.rechne('SUBTRACT',1,s.rampe(s.rechne('ADD',s.hoehe(),s.rechne('MULTIPLY',s.rausch(14,5),-.35)),boden-.15,boden+.3)); return s.misch(s.rechne('MULTIPLY',g,min(1,menge*1.1)),c,farbe)
def haut(name,bild,ton='#ffffff',rau=.52,schmutz=.35):
    s=Mat(name); t=s.bild(bild); c=s.misch(1.0,t.outputs[0],ton,'MULTIPLY'); g=s.add('ShaderNodeRGBToBW'); s.link(t.outputs[0],g.inputs[0])
    fl=s.rampe(s.rausch(16,9,.75,1.2),.5,.72); c=s.misch(1.0,c,'#e3cdbd','MULTIPLY'); c=s.misch(s.rechne('MULTIPLY',fl,schmutz*.8),c,'#4a3327'); fe=s.rampe(s.rausch(90,4,.7),.6,.72); c=s.misch(s.rechne('MULTIPLY',fe,.35),c,'#7a3b2c'); 
    ao=s.rechne('SUBTRACT',1,s.rampe(s.ecken(.02),.3,1)); c=s.misch(s.rechne('MULTIPLY',ao,.45),c,'#3a1f18')
    s.b.inputs['Subsurface Weight'].default_value=.12; s.b.inputs['Subsurface Radius'].default_value=(.9,.35,.2); s.b.inputs['Subsurface Scale'].default_value=.008
    h=s.rechne('ADD',g.outputs[0],s.rechne('MULTIPLY',s.rausch(520,2),.22)); r=s.rechne('ADD',rau-.12,s.rechne('MULTIPLY',s.rausch(30,4),.25))
    return s.aus(c,r,0,h,.6,.0045)
def textil(name,bild=None,farbe=None,normal=None,menge=.6,rau=.85,web=900,ton=None,metall=0,boden=-.78,abrieb='#8d8270'):
    s=Mat(name)
    c=s.bild(bild).outputs[0] if bild else _hex(farbe)
    if bild and ton: c=s.misch(1.0,c,ton,'MULTIPLY')
    if not bild: c=s.misch(s.rampe(s.rausch(3,6),.3,.7),farbe,ton or farbe)
    c=s.misch(s.rechne('MULTIPLY',s.kanten(),.35),c,abrieb); c=s.dreck(c,menge,boden=boden)
    h=s.rechne('ADD',s.rausch(web,1),s.rechne('MULTIPLY',s.rausch(45,5),1.6))
    return s.aus(c,rau,metall,h,.35,.0016,normal)
def oelzeug(name,farbe,dunkel,menge=.55,rau=.38):
    """Gewachstes, rissiges Oelzeug: matt an Kanten, speckig in der Flaeche"""
    s=Mat(name); c=s.misch(s.rampe(s.rausch(4,8,.65,.8),.35,.7),farbe,dunkel); k=s.kanten(.515,.56); c=s.misch(s.rechne('MULTIPLY',k,.55),c,'#b39a78')
    v=s.add('ShaderNodeTexVoronoi',feature='DISTANCE_TO_EDGE'); v.inputs['Scale'].default_value=55; s.link(s.koord(),v.inputs['Vector']); riss=s.rechne('SUBTRACT',1,s.rampe(v.outputs[0],0,.06))
    m=s.rampe(s.rausch(5,4),.5,.62); riss=s.rechne('MULTIPLY',riss,m); c=s.misch(s.rechne('MULTIPLY',riss,.5),c,'#1a1512'); c=s.dreck(c,menge,'#241d17')
    r=s.rechne('ADD',rau,s.rechne('MULTIPLY',s.rausch(9,6),.4)); h=s.rechne('ADD',s.rechne('MULTIPLY',riss,-.5),s.rechne('MULTIPLY',s.rausch(60,5),.8)); return s.aus(c,r,0,h,.45,.002)
def blech(name,lack='#3f4a4c',rost=.5,rau=.42):
    s=Mat(name); r1=s.rausch(9,9,.72,.6); f=s.rampe(s.rechne('ADD',r1,s.rechne('MULTIPLY',s.kanten(.5,.6),.12)),.62-rost*.25,.66-rost*.22)
    c=s.misch(s.rampe(s.rausch(30,6),.3,.7),'#6a3216','#2c1710'); c=s.misch(f,lack,c); c=s.misch(s.rechne('MULTIPLY',s.kanten(.54,.6),.6),c,'#9a9a92')
    ao=s.rechne('SUBTRACT',1,s.rampe(s.ecken(.03),.3,1)); c=s.misch(s.rechne('MULTIPLY',ao,.8),c,'#120d0a'); m=s.rechne('SUBTRACT',.75,s.rechne('MULTIPLY',f,.7)); ro=s.rechne('ADD',rau,s.rechne('MULTIPLY',f,.45))
    return s.aus(c,ro,m,s.rechne('ADD',s.rechne('MULTIPLY',f,-.6),s.rechne('MULTIPLY',s.rausch(70,6),.5)),.5,.002)
def gummi(name,farbe='#15171a',rau=.5):
    s=Mat(name); return s.aus(s.dreck(_hex(farbe),.45,'#3a3128'),rau,0,s.rausch(80,4),.2,.001)
def licht(name,farbe,kraft=6):
    s=Mat(name); s.b.inputs['Emission Color'].default_value=_hex(farbe); s.b.inputs['Emission Strength'].default_value=kraft; s.b.inputs['Base Color'].default_value=(0.02,.02,.02,1); return s.m
def glas(name,farbe='#0c1618',rau=.08):
    s=Mat(name); s.b.inputs['Coat Weight'].default_value=1; return s.aus(farbe,rau,.2)
def kartenhaar(name,bild,ton='#ffffff',rau=.55,fest=False):
    s=Mat(name); t=s.bild(bild); c=_hex(ton) if fest else s.misch(1.0,t.outputs[0],ton,'MULTIPLY'); return s.aus(c,rau,0,alpha=t.outputs[1])
def strang(name,farbe,rau=.45,grau=0,streu=.35):
    s=Mat(name); s.m['haar']=list(_hex(farbe)[:3])+[grau,streu]; p=next(n for n in s.n if n.type=='BSDF_PRINCIPLED'); s.n.remove(p); h=s.add('ShaderNodeBsdfHairPrincipled'); h.parametrization='COLOR'
    i=s.add('ShaderNodeHairInfo'); c=s.misch(s.rampe(i.outputs['Random'],1-grau,1-grau+.02) if grau else 0.0,farbe,'#a9a49a'); vr=s.rechne('ADD',1-streu,s.rechne('MULTIPLY',s.rechne('FRACT',s.rechne('MULTIPLY',i.outputs['Random'],37.7),0),2*streu)); hs=s.add('ShaderNodeHueSaturation'); s.link(vr,hs.inputs['Value']); s.link(c,hs.inputs['Color']); c=hs.outputs[0]; h.inputs['Roughness'].default_value=rau
    s.link(c,h.inputs['Color']); s.link(h.outputs[0],next(n for n in s.n if n.type=='OUTPUT_MATERIAL').inputs[0]); return s.m
def auge(name,bild):
    s=Mat(name); b=s.bild(bild); return s.aus(s.misch(1.0,b.outputs[0],'#b3ada3','MULTIPLY'),.14,alpha=b.outputs[1])

def plane(name,farben,naht='#1c1713',gr=5.5,menge=.6,rau=.42):
    """Mantel aus vernaehten Planen: grosse Flicken, Naehte, rissige Wachsschicht"""
    s=Mat(name); w=s.rausch(3,3); mk=s.add('ShaderNodeMapping'); mk.inputs['Scale'].default_value=(1,1,.62); s.link(s.koord(),mk.inputs['Vector'])
    vo=s.add('ShaderNodeTexVoronoi',feature='F1',distance='CHEBYCHEV'); vo.inputs['Scale'].default_value=gr; vo.inputs['Randomness'].default_value=.75; s.link(mk.outputs[0],vo.inputs['Vector']); sx=s.add('ShaderNodeSeparateColor'); s.link(vo.outputs['Color'],sx.inputs[0]); z=sx.outputs[0]
    ve=s.add('ShaderNodeTexVoronoi',feature='F2',distance='CHEBYCHEV'); ve.inputs['Scale'].default_value=gr; ve.inputs['Randomness'].default_value=.75; s.link(mk.outputs[0],ve.inputs['Vector']); rand=s.rechne('SUBTRACT',1,s.rampe(s.rechne('SUBTRACT',ve.outputs['Distance'],vo.outputs['Distance']),0,.035))
    c=_hex(farben[0]); 
    for i,f in enumerate(farben[1:]): c=s.misch(s.rampe(z,1-.24*(len(farben)-1-i),1.001-.24*(len(farben)-1-i)),c,f)
    c=s.misch(s.rechne('MULTIPLY',s.rampe(s.rausch(11,7,.7,.7),.42,.7),.45),c,'#2b241d'); c=s.misch(s.rechne('MULTIPLY',s.kanten(.512,.55),.5),c,'#b7a688'); c=s.misch(s.rechne('MULTIPLY',rand,.75),c,naht); c=s.dreck(c,menge,'#221b15')
    r=s.rechne('ADD',rau,s.rechne('MULTIPLY',s.rausch(9,6),.4)); h=s.rechne('ADD',s.rechne('MULTIPLY',rand,.9),s.rechne('MULTIPLY',s.rausch(70,5),.7)); return s.aus(c,r,0,h,.5,.0025)

def riemen(name,farbe='#2a1f18',rau=.6):
    s=Mat(name); c=s.misch(s.rampe(s.rausch(14,7),.35,.7),farbe,'#120e0b'); return s.aus(c,rau,0,s.rausch(90,5),.35,.0015)

# --- Verfall ------------------------------------------------------------------
def _mat(m):
    s=Mat.__new__(Mat); s.m=m; s.t=m.node_tree; s.n=s.t.nodes; s.l=s.t.links; s.b=next(n for n in s.n if n.type=='BSDF_PRINCIPLED'); s.h=None; return s
def _ein(s,k):
    i=s.b.inputs[k]; return i.links[0].from_socket if i.links else (tuple(i.default_value) if hasattr(i.default_value,'__len__') else i.default_value)
def _fleck(s,p,r,zack=.6,sk=18):
    """1 in der Mitte, 0 am Rand, ausgefranst"""
    v=s.add('ShaderNodeVectorMath',operation='DISTANCE'); s.link(s.koord(),v.inputs[0]); v.inputs[1].default_value=p; d=s.rechne('DIVIDE',v.outputs['Value'],r); return s.rechne('SUBTRACT',1,s.rechne('ADD',d,s.rechne('MULTIPLY',s.rechne('SUBTRACT',s.rausch(sk,6,.7),.5),zack*2.2)))
def verfall(m,loch=.4,stellen=(),kante='#a39377',sk=5.2,blut=(),grau=.25,schlamm=.0,boden=-.85):
    """Loecher mit Fransen, ausgeblichene Flaechen, Blut und Schlamm auf ein fertiges Material legen"""
    s=_mat(m); c=_ein(s,'Base Color')
    hs=s.add('ShaderNodeHueSaturation'); hs.inputs['Saturation'].default_value=1-grau; hs.inputs['Value'].default_value=.95
    if isinstance(c,tuple): hs.inputs['Color'].default_value=c
    else: s.link(c,hs.inputs['Color'])
    c=hs.outputs[0]; c=s.misch(s.rechne('MULTIPLY',s.rampe(s.rausch(2.6,7,.72,1.5),.52,.7),.36),c,'#8a8172'); c=s.misch(s.rechne('MULTIPLY',s.rampe(s.rausch(6,9,.78,2.2),.54,.66),.7),c,'#17120e')
    for p,r in blut: f=s.rampe(_fleck(s,p,r,.9,14),0,.18); c=s.misch(s.rechne('MULTIPLY',f,.85),c,'#2e0a07')
    if schlamm:
        h=s.rechne('SUBTRACT',1,s.rampe(s.rechne('ADD',s.hoehe(),s.rechne('MULTIPLY',s.rausch(9,8,.7,1),-.55)),boden-.25,boden+.25)); c=s.misch(s.rechne('MULTIPLY',h,schlamm),c,'#4b3f30')
    f=s.rausch(sk,7,.62,.4); f=s.rechne('MULTIPLY_ADD',f,1) if False else f
    for p,r in stellen: f=s.rechne('MAXIMUM',f,s.rechne('ADD',.56,s.rechne('MULTIPLY',_fleck(s,p,r),.45)))
    mp=s.add('ShaderNodeMapping'); mp.inputs['Scale'].default_value=(1,1,.12); s.link(s.koord(),mp.inputs['Vector']); n=s.add('ShaderNodeTexNoise'); n.inputs['Scale'].default_value=420; n.inputs['Detail'].default_value=1; s.link(mp.outputs[0],n.inputs['Vector'])
    ff=s.rechne('ADD',f,s.rechne('MULTIPLY',s.rechne('SUBTRACT',n.outputs[0],.5),.085)); T=.735-.125*loch
    a=s.rechne('LESS_THAN',ff,T); rim=s.rampe(f,T-.055,T-.01); c=s.misch(s.rechne('MULTIPLY',rim,.75),c,kante); c=s.misch(s.rechne('MULTIPLY',s.rampe(f,T-.13,T-.05),.45),c,'#1a1410')
    s.aus(c,alpha=a); return m
def wunden(m,brand=(),schorf=.5,russ=(),blass=.2,blut=()):
    """Haut nach dem Untergang: fahl, verkrustet, verbrannt, verdreckt"""
    s=_mat(m); c=_ein(s,'Base Color'); hs=s.add('ShaderNodeHueSaturation'); hs.inputs['Saturation'].default_value=1-blass; hs.inputs['Value'].default_value=.92; s.link(c,hs.inputs['Color']); c=hs.outputs[0]
    fl=s.rampe(s.rausch(5,6,.7,1.2),.45,.62); c=s.misch(s.rechne('MULTIPLY',fl,.35),c,'#a5583f')
    c=s.misch(s.rechne('MULTIPLY',s.rampe(s.rausch(11,9,.8,2.4),.5,.62),.62),c,'#2b2018')
    v=s.add('ShaderNodeTexVoronoi',feature='F1'); v.inputs['Scale'].default_value=34; v.inputs['Randomness'].default_value=1; s.link(s.koord(),v.inputs['Vector']); sp=s.rechne('SUBTRACT',1,s.rampe(s.rechne('ADD',v.outputs['Distance'],s.rechne('MULTIPLY',s.rausch(75,6,.8,2),.75)),.5,.6)); wo=s.rampe(s.rausch(7,3),.56-.1*schorf,.6-.08*schorf); sf=s.rechne('MULTIPLY',sp,wo); c=s.misch(s.rechne('MULTIPLY',sf,.8),c,'#5a1f16')
    hoch=s.rechne('MULTIPLY',sf,.8)
    for p,r in brand:
        f=s.rampe(_fleck(s,p,r,.55,26),0,.12); netzw=s.add('ShaderNodeTexVoronoi',feature='DISTANCE_TO_EDGE'); netzw.inputs['Scale'].default_value=48; vz=s.add('ShaderNodeVectorMath',operation='MULTIPLY_ADD'); nn=s.add('ShaderNodeTexNoise'); nn.inputs['Scale'].default_value=60; nn.inputs['Detail'].default_value=5; s.link(s.koord(),nn.inputs['Vector']); s.link(nn.outputs['Color'],vz.inputs[0]); vz.inputs[1].default_value=(.03,.03,.03); s.link(s.koord(),vz.inputs[2]); s.link(vz.outputs[0],netzw.inputs['Vector']); e=s.rampe(netzw.outputs[0],0,.35); q=s.misch(e,'#5a1d16','#a3604d'); q=s.misch(s.rampe(s.rausch(40,6),.45,.65),q,'#7c2f24'); c=s.misch(s.rechne('MULTIPLY',f,.92),c,q); hoch=s.rechne('ADD',hoch,s.rechne('MULTIPLY',f,s.rechne('ADD',s.rechne('MULTIPLY',e,.45),s.rechne('MULTIPLY',s.rausch(75,5),.9))))
    for p,r in russ: f=s.rampe(_fleck(s,p,r,.5,20),0,.6); c=s.misch(s.rechne('MULTIPLY',f,.72),c,'#1d1511')
    for p,r in blut: f=s.rampe(_fleck(s,p,r,.9,24),0,.15); c=s.misch(s.rechne('MULTIPLY',f,.9),c,'#3a0b08')
    alt=_ein(s,'Normal'); b=s.add('ShaderNodeBump'); b.inputs['Strength'].default_value=1; b.inputs['Distance'].default_value=.0022; s.link(hoch,b.inputs['Height'])
    if not isinstance(alt,(tuple,float)): s.link(alt,b.inputs['Normal'])
    s.link(b.outputs[0],s.b.inputs['Normal']); s.link(c,s.b.inputs['Base Color']); return m
def verband(name='Verband',farbe='#9a8c74'):
    s=Mat(name); c=s.misch(s.rampe(s.rausch(9,8,.75,1.5),.42,.62),farbe,'#4a3c2c'); c=s.misch(s.rechne('MULTIPLY',s.rampe(s.rausch(6,6,.7,1),.57,.64),.85),c,'#4a1510'); return s.aus(c,.97,0,s.rechne('ADD',s.rausch(700,1),s.rechne('MULTIPLY',s.rausch(60,5),1.5)),.6,.002)
def klebeband(name='Band',farbe='#6f7270'):
    s=Mat(name); c=s.misch(s.rampe(s.rausch(12,8,.7,1),.45,.62),farbe,'#2c2a27'); return s.aus(c,.42,.25,s.rausch(50,6),.6,.002)
'''Ende'''
