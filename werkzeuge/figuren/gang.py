from hand import *; from ding import *; from szene import *
V=lambda *a:Vector(a)
def weich(K,t):
    """Zwischen Stuetzpunkten (t,wert) glatt ueberblenden"""
    for (a,x),(b,y) in zip(K,K[1:]):
        if a<=t<=b: u=(t-a)/(b-a); u=u*u*(3-2*u); return np.asarray(x,float)*(1-u)+np.asarray(y,float)*u
    return np.asarray(K[-1][1],float)
def beine(po,ph,w=1.):
    """Gehzyklus: ph 0..1"""
    for h,o in(('L',0),('R',.5)):
        p=(ph+o)%1; hu=22*w*math.cos(2*math.pi*p)-2; kn=8+(46*w*math.sin(math.pi*(p-.5)/.5)**1.0 if p>.5 else 8*w*math.sin(math.pi*p/.5)); fu=-hu*.35-(10 if .45<p<.62 else 0)*w
        po[f'upperleg01.{h}']=(-hu,0,(-3 if h=='L' else 3)); po[f'lowerleg01.{h}']=(kn,0,0); po[f'foot.{h}']=(fu-kn*.35,0,0)
LEUTE=dict(axt=dict(f=dict(ge=0,alter=51,mus=.7,gew=.2,gr=.72,prop=.62),haut='skin_middleage_caucasian_female.jpg',kl='male_worksuit01',ton='#5a4b40'),stock=dict(f=dict(ge=1,alter=86,mus=.22,gew=.46,gr=.36,prop=.35),haut='skin_old_caucasian_male.jpg',kl='male_casualsuit04',ton='#7a6c58'),stange=dict(f=dict(ge=1,alter=54,mus=.62,gew=.62,gr=.6,prop=.42),haut='skin_middleage_caucasian_male.jpg',kl='male_worksuit01',ton='#5e5b4a'))
def bild(art,n,N,merk,aus):
    neu(); D=LEUTE[art]; P=form(**D['f']); bz=B2(P)[:13380,2].min(); t=n/N; po={}; mass=merk.setdefault('m',[]); z=merk.get('G'); dz=0
    if art=='axt':
        dr=weich([(0,-8),(.38,-34),(.60,26),(.70,32),(1,-8)],t); be=weich([(0,3),(.38,-6),(.60,16),(.70,18),(1,3)],t)
        po.update({'spine03':(be*.5,dr*.35,0),'spine02':(be*.5,dr*.35,0),'spine01':(0,dr*.2,0),'neck01':(0,-dr*.4,0),'upperleg01.L':(-14,0,4),'upperleg01.R':(12,0,-4),'lowerleg01.L':(16,0,0),'lowerleg01.R':(10,0,0)})
        TO=V(*weich([(0,(-.33,-.27,.20)),(.38,(-.40,.0,.78)),(.50,(-.30,-.34,.70)),(.58,(-.16,-.64,.34)),(.70,(-.10,-.52,.10)),(1,(-.33,-.27,.20))],t)); wi=math.radians(float(weich([(0,-14),(.38,128),(.64,-22),(.72,-32),(1,-14)],t))); sx=float(weich([(0,-.05),(.38,.12),(.70,.32),(1,-.05)],t)); TA=V(sx,-math.cos(wi),math.sin(wi)).normalized(); r=.0145; pol=weich([(0,(-.5,.8,-.4)),(.38,(-.75,-.35,-.6)),(.50,(-.85,-.1,-.6)),(.60,(-.7,.35,-.7)),(1,(-.5,.8,-.4))],t); hin=None
        ho=(.30,-.16+.06*math.sin(2*math.pi*t),.10)
    elif art=='stock':
        beine(po,t,.55); po.update({'spine04':(5,0,0),'spine02':(11,3*math.sin(2*math.pi*t),0),'spine01':(8,0,0),'neck01':(4,0,0),'head':(-14,0,0)}); dz=.008*math.cos(4*math.pi*t)
        # Stock steht am Boden, solange das linke Bein vorgeht, und wandert dabei nach hinten
        p=(t+.5)%1; lang=.765
        if p<.62: ty=weich([(0,-.44),(.62,-.10)],p); tz=0
        else: ty=weich([(.62,-.10),(1,-.44)],p); tz=.07*math.sin(math.pi*(p-.62)/.38)
        spitze=V(-.31,float(ty),bz-dz+tz); hy=float(weich([(0,-.29),(.62,-.21),(1,-.29)],p)); ha=V(-.275,hy,0); ha.z=spitze.z+math.sqrt(max(.1,lang**2-(ha.x-spitze.x)**2-(ha.y-spitze.y)**2)); TO=ha; ax=(TO-spitze).normalized(); TA=V(.08,-1,0); TA=(TA-ax*TA.dot(ax)).normalized(); r=.0135; pol=(-.6,.8,-.2); hin=(0,0,-1); merk['spitze']=spitze
        ho=(.27,-.14-.10*math.cos(2*math.pi*t),bz+.80)
    else:
        he=weich([(0,0),(.35,.13),(.5,0),(.62,.012),(.72,0),(1,0)],t); po.update({'spine02':(-3+float(he)*30,4,0),'head':(3,-6,0),'upperleg01.L':(-4,8,4),'upperleg01.R':(2,-6,-4)}); TA=V(-.03,.03,1).normalized(); TO=V(-.36,-.40,.50+float(he)); r=.0155; pol=(-.75,.35,-.7); hin=None; ho=(.36,-.10,.06)
    o0=TO.copy(); TA2=greif(P,po,'R',TO,TA,r,pol=pol,hin=hin,still=True,zuvor=z,mass=mass,kipp=28 if art=='axt' else 0); TA=TA2 if art=='axt' else TA; merk['G']=po['wrist.R']; merk.setdefault('weg',[]).append((TO-o0).length); haengen(P,po,'L',ho)
    if os.environ.get('NUR'):
        dd=0 if z is None else math.degrees(math.acos(np.clip((np.trace(po['wrist.R']@z.T)-1)/2,-1,1))); print(n,'Sprung %.0f'%dd,'Achse',[round(x,2) for x in TA],'Handgelenk %.0f Drehung %.0f Ellbogen %.0f'%(mass[-1]['knick'],mass[-1]['dreh'],mass[-1]['beuge'])); return
    M=posen(P,po); T=[Teil(f"proxies/outfit_{D['kl']}.pack",P),Teil('proxies/shoes_shoes03.pack',P)]; W=haut(P,W0,M); k=koerpernetz(W,np.concatenate([q.weg for q in T])); k.data.materials.append(K.haut('H',D['haut'])); obs=[k]
    for q,m in zip(T,(K.textil('S',f"outfit_{D['kl']}_solid.jpg" if os.path.exists(A+f"textures/outfit_{D['kl']}_solid.jpg") else f"outfit_{D['kl']}.jpg",ton=D['ton'],menge=.8),K.gummi('G','#2a2622',.8))): o=netz('k',B2(haut(q.P,q.W,M)),q.fs,q.fv,q.fu,q.uv); o.data.materials.append(m); obs.append(o)
    ei=Teil('proxies/eyes_high-poly.pack',P); o=netz('a',B2(haut(ei.P,ei.W,M)),ei.fs,ei.fv,ei.fu,ei.uv); o.data.materials.append(K.auge('A','eyes_grey.png')); obs.append(o)
    for q in obs: mod(q,'SUBSURF',levels=1,render_levels=1)
    st=K.blech('St','#7a7d7a',.5); hz=K.oelzeug('Ho','#6a4a2c','#3a2716',.5,.5)
    if art=='axt':
        rohr('s',[TO-TA*.22,TO,TO+TA*.40],r,hz); Gh=po['wrist.R']; H=Hand(P,'R'); f=Gh@H.d; f=V(f[0],-f[2],f[1]); ob=(f-TA*f.dot(TA)).normalized(); q_=Matrix((ob,TA.cross(ob),TA)).transposed(); platte('B',[(-.03,-.035),(.05,-.05),(.135,-.10),(.165,-.03),(.168,.04),(.14,.09),(.05,.04),(-.03,.035)],st,TO+TA*.355,q_,.011)
    elif art=='stock':
        v=TO+TA*.045; rohr('g',[TO-TA*.075,TO,TO+TA*.06],r,hz); rohr('s',[v,(v+merk['spitze'])/2,merk['spitze']],.0125,K.blech('Y','#b59a2e',.4))
    else: u=TO+TA*((bz+float(he)-TO.z)/TA.z); rohr('s',[u,TO,u+TA*2.1],r,hz); rohr('h',[u+TA*2.02,u+TA*2.04+V(-.07,0,0),u+TA*1.96+V(-.075,0,0)],.004,st); koerperform('L','zyl',st,(.075,.075,.11),u+TA*1.92+V(-.075,0,0))
    e=bpy.data.objects.new('E',None); bpy.context.scene.collection.objects.link(e)
    for q in list(bpy.context.scene.objects):
        if q is not e and q.parent is None: q.parent=e
    e.location.z=dz; bo=bpy.data.meshes.new('b'); bo.from_pydata([(-6,-6,bz),(6,-6,bz),(6,6,bz),(-6,6,bz)],[],[(0,1,2,3)]); b=obj('Boden',bo); m=K.Mat('Bo'); b.data.materials.append(m.aus('#3b464e',.9))
    welt('#7f8f9a',.7); flaeche((-1.8,-3,2.6),(0,0,.1),1.6,190,'#ffe9d0'); flaeche((2.4,1.4,1.8),(0,0,.2),1.2,70,'#9fd4de')
    c={'axt':((-1.9,-3.3,.7),(0,-.12,.10)),'stock':((-3.3,-1.9,.6),(0,-.12,-.02)),'stange':((-1.7,-3.4,.7),(-.08,-.1,.14))}[art]; kamera(c[0],c[1],50); male(f'/home/claude/figur/aus/gang/{art}_{n:02}.png',400,480,14)
    wo=(L_:=B2(np.stack([(M[BN.index('finger3-1.R')]@np.append(jo(P,'finger3-1.R'),1))[:3]])))[0]; c2=Vector(wo); c2.z+=dz; w=Vector({'axt':(-1,-.75,.35),'stock':(-1,-.6,.3),'stange':(-.4,-1,.25)}[art]).normalized(); bpy.data.objects.remove(b); kamera(c2+w*.62,c2,55); male(f'/home/claude/figur/aus/gang/{art}_n{n:02}.png',400,300,12)
if __name__=='__main__':
    os.makedirs('/home/claude/figur/aus/gang',exist_ok=True); art,N=sys.argv[1],int(sys.argv[2]); merk={}; F=range(N) if len(sys.argv)<4 else [int(x) for x in sys.argv[3].split(',')]
    for n in F: bild(art,n,N,merk,None)
    print(art,'Handgelenk max %.0f'%max(i['knick'] for i in merk['m']),'Drehung max %.0f'%max(abs(i['dreh']) for i in merk['m']),'Streckung max %.2f'%max(i['streck'] for i in merk['m']),'Verschiebung max %.3f m'%max(merk['weg']))
