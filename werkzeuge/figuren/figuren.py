from ding import *; from szene import *; import time, strippe
Z=lambda *a:Vector(a)
def rahmen(P,po): return Leib(P,po)
def stoffe(L): return [o for o in L.teile if o.type=='MESH']
def krause():
    neu(); P=form(1,82,.32,.72,.36,.35,extra={'nose/nose-volume-incr':.9,'nose/nose-point-down':.5,'ears/l-ear-scale-incr':.9,'ears/r-ear-scale-incr':.9,'head/head-age-incr':.8,'eyes/l-eye-bag-incr':.9,'eyes/r-eye-bag-incr':.8,'cheek/l-cheek-volume-decr':.4,'mouth/mouth-laugh-lines-in':.5,'neck/neck-double-incr':.5,'stomach/stomach-pregnant-incr':.35})
    po={'spine04':(5,0,0),'spine02':(11,3,0),'spine01':(8,0,0),'neck01':(4,-4,0),'neck02':(-6,0,0),'head':(-14,-6,3),'upperarm01.L':(6,0,-34),'upperarm01.R':(-14,0,30),'lowerarm01.R':(-44,0,2),'lowerarm01.L':(-34,-14,-2),'upperleg01.L':(-5,0,-3),'upperleg01.R':(-3,0,3),'lowerleg01.L':(12,0,0),'lowerleg01.R':(9,0,0)}
    finger(P,po,'R',(46,58,40),26); finger(P,po,'L',(16,24,18)); L=rahmen(P,po)
    me=K.blech('Blech','#8a8370',.45); ru=K.blech('Rost','#5b5a50',.85); rm=K.riemen('Riemen','#33261b'); hz=K.oelzeug('Holz','#4a3220','#2c1d12',.4)
    L.kleid('proxies/outfit_male_casualsuit04.pack',K.textil('Hemd','outfit_male_casualsuit04_solid.jpg',normal='outfit_male_casualsuit04_normal.jpg',ton='#8a7a62',menge=.8))
    L.mantel('Kittel',K.textil('Uniform',farbe='#39404d',ton='#2a2f38',menge=.75,rau=.93,web=420,boden=-.55,abrieb='#7d7f7c'),saum=.36,fall=.10,dick=.016,rest=.10,biege=.5,offen=.03,bilder=66)
    grund(L,'shoes01',K.oelzeug('Schuh','#2b211a','#17120e'))
    nah=stoffe(L); bv=baum(nah,L); br=L.gel('spine02'); hu=(L.gel('upperleg01.L')+L.gel('upperleg01.R'))/2
    # Geldwechsler und Lochzange am Riemen, quer
    c=br+Z(0,0,-.03); p=gurt('Riemen',bv,c,(.72,0,.66),.036,rm,.004,.004,12); t=min((q for q in p if q.y<c.y),key=lambda q:q.z+abs(q.x-.10)*.5); t=min(p,key=lambda q:(q-Z(.12,-.3,hu.z+.10)).length)
    for i in range(4):
        q=t+Z(-.036+.024*i,-.022,0); koerperform('Rohr','zyl',me,(.022,.022,.085),q,(.06,0,0),.003,18); koerperform('Kappe','zyl',ru,(.024,.024,.01),q+Z(0,0,.046),(.06,0,0),.002,18)
    koerperform('Halter','wuerfel',ru,(.105,.012,.05),t+Z(0,-.006,0),(.06,0,0),.004)
    # Schulterstuecke, Knoepfe
    for s,h in((1,'L'),(-1,'R')): 
        q=L.gel(f'upperarm01.{h}').lerp(L.gel('neck01'),.42); hh=baum(nah).ray_cast(q+Z(0,0,.3),Z(0,0,-1))[0] or q; koerperform('Stueck','wuerfel',K.textil('Gold',farbe='#7a6232',ton='#54431f',menge=.6),(.10,.04,.008),hh+Z(0,0,.003),(0,.22*s,0),.002)
    # Gehstock aus einer Haltestange
    f=greife(L); u=Z(f.x-.03,f.y-.05,L.B[:13380,2].min()+.0); koerperform('x','kugel',ru,(.04,.04,.03),u,seg=12); stab('Stock',u,f+Z(.0,.0,.03),.0125,K.blech('Stange','#b59a2e',.45)); rohr('Griff',[f+Z(0,0,.02),f+Z(.005,.0,.055),f+Z(.02,.03,.075),f+Z(.035,.07,.06)],.0125,hz)
    schal(L,K.textil('Schal',farbe='#5c2f2a',ton='#40221f',menge=.55,rau=.96,web=300),3,.017)
    muetze(L,K.textil('Tuch',farbe='#333a46',ton='#262b34',menge=.7,web=420),K.textil('Bd',farbe='#5d4d28',ton='#463a20',menge=.6),K.oelzeug('Lack','#14161a','#0b0c0e',.3,.25),.0,-9,1.3,me)
    # Hoergeraet: altes Mikrofon am linken Ohr
    e=L.gel('head')+L.dreh('head')@Z(.083,.012,.062); koerperform('Hoer','zyl',ru,(.028,.028,.018),e+Z(-.006,0,-.02),(0,math.pi/2,0),.003,20); rohr('Draht',[e+Z(.008,.01,-.01),e+Z(.012,.03,-.06),e+Z(-.02,.045,-.12)],.0022,K.gummi('D','#1a1c1e'))
    L.koerper(K.haut('Haut','skin_old_caucasian_male.jpg',schmutz=1.0)); L.augen('eyes_lightblue.png'); L.brauen(9,'#b5afa3',True); k=L.J['head____head']
    w=lambda g:K.strang('W','#b9b4a8',grau=.4,streu=.2)
    haare(L,'Rand',lambda p:p[2]<k[2]+.115 and p[2]>k[2]+.012 and p[1]>k[1]+.012,15000,.035,w(0),lambda p,n:n*.6+Z(0,.5,-.8),.00018,.08,.5,.8)
    ba=lambda p:p[1]<k[1]+.004 and p[2]<k[2]-.016+.75*max(0,p[1]-k[1]+.055) and p[2]>k[2]-.06
    haare(L,'Bart',ba,22000,lambda q:.022+.03*max(0,1-abs(q[0])/.05),w(0),lambda p,n:n*.7+Z(p.x*2,-.3,-1),.00018,.1,.5,.7)
    haare(L,'Schnauz',lambda p:abs(p[0])<.027 and k[2]+.0<p[2]<k[2]+.012 and p[1]<k[1]-.09,2200,.024,w(0),lambda p,n:Z(p.x*45,-.3,-.6),.0002,.05,.3,.5)
    return L
def vesna():
    neu(); P=form(0,47,.78,.38,.72,.72,extra={'cheek/l-cheek-bones-incr':1,'cheek/r-cheek-bones-incr':1,'cheek/l-cheek-volume-decr':.8,'cheek/r-cheek-volume-decr':.8,'chin/chin-prominent-incr':.5,'chin/chin-width-incr':.4,'nose/nose-hump-incr':.5,'nose/nose-scale-vert-incr':.35,'mouth/mouth-angles-down':.4,'eyebrows/eyebrows-angle-down':.7,'eyes/l-eye-height2-decr':.2,'eyes/r-eye-height2-decr':.3,'torso/torso-vshape-incr':.5})
    po={'spine03':(-4,0,0),'spine02':(-3,-6,1),'neck01':(4,6,0),'head':(4,10,0),'clavicle.R':(0,0,-2),'upperarm01.L':(2,0,-30),'upperarm01.R':(6,0,34),'lowerarm01.R':(-16,0,2),'lowerarm01.L':(-34,0,-2),'upperleg01.L':(-3,6,5),'upperleg01.R':(4,-4,-3),'lowerleg01.R':(4,0,0)}
    finger(P,po,'R',(52,62,42),30); L=rahmen(P,po)
    me=K.blech('Blech','#3a4145',.35); st=K.blech('Stahl','#6d7273',.3,.34); ro=K.blech('Rot','#6d1d1c',.5); rm=K.riemen('Riemen','#1c1613'); gu=K.gummi('Gummi','#101214',.4); sw=K.textil('Neopren',farbe='#2b2c2a',ton='#1b1c1c',menge=.7,rau=.7,web=160)
    L.kleid('proxies/outfit_female_sportsuit01.pack',sw); r=REG
    L.schale('Weste',np.isin(r,[2,3])&(L.A[:,2]>L.J['spine05____head'][2]-.05),.006,sw,.004); hos=np.isin(r,[7,8]); L.schale('Hose',hos,.006,K.oelzeug('Hose','#3a332a','#211d19',.7),.003,rauh=.006)
    L.mantel('Mantel',K.plane('Floss',['#5e1a17','#4a1512','#6b2a1e','#26282b'],gr=4.2,menge=.6,rau=.34),saum=.16,fall=.20,dick=.013,rest=.09,biege=.7,offen=.05,bilder=74,ohne_arm=('L',),aermel=.90)
    grund(L,'shoes03',gu,True,K.oelzeug('Hand','#221a15','#15110e'),.02)
    nah=stoffe(L); bv=baum(nah,L); br=L.gel('spine02'); hu=(L.gel('upperleg01.L')+L.gel('upperleg01.R'))/2
    p=gurt('Guertel',bv,hu+Z(0,0,.085),(0,.05,1),.06,rm,.003,.006,8); fr=min(p,key=lambda q:q.y); koerperform('Schnalle','zyl',st,(.075,.075,.014),fr+Z(0,-.006,0),(math.pi/2,0,0),.003,8); gurt('G2',bv,hu+Z(0,0,.03),(.22,.05,1),.035,rm,.006,.005,8)
    gurt('Brust',bv,br+Z(0,0,0),(-.66,0,.72),.05,rm,.005,.005,12)
    nk=L.gel('neck01'); 
    # Kragen aus Saegezaehnen, liegt um den Hals
    q=ring(nk+Z(0,-.012,-.008),.078,.082,L.dreh('neck01')@Matrix.Rotation(math.radians(16),3,'X'),40); rohr('Kette',q,.006,st,True)
    for i in range(0,40,2):
        d=(q[i]-nk); d.z=0; d.normalize(); koerperform('Zahn','kegel',st,(.017,.005,.036),q[i]+d*.010+Z(0,0,-.018),(d.to_track_quat('Y','Z').to_matrix()@Matrix.Rotation(math.pi-.35,3,'X')),.0008,4)
    # Schulterpanzer rechts, drei Lagen Rumpfblech
    sr=L.J['upperarm01.R____head']; er=L.J['lowerarm01.R____head']; tt=((L.A-sr)@(er-sr))/((er-sr)@(er-sr)); arm=np.isin(r,[4])&(L.A[:,0]<0); ru_=np.isin(r,[2])&(L.A[:,0]<-.085)&(L.A[:,2]>sr[2]-.03)&(((L.A-sr)**2).sum(1)<.13**2)
    L.panzer('S1',(arm|ru_)&(tt<.22)&(L.A[:,2]>sr[2]-.075),.052,ro,.007); L.panzer('S2',arm&(tt>.02)&(tt<.45)&(L.A[:,0]<sr[0]+.03),.042,st,.006); L.panzer('S3',arm&(tt>.3)&(tt<.66),.034,ro,.006)
    # Stahlarm links
    a=L.gel('upperarm01.L'); e=L.gel('lowerarm01.L'); w=L.gel('wrist.L'); h=L.gel('finger3-1.L'); d=(w-e).normalized(); koerperform('Kugel','kugel',st,(.115,.115,.115),a+Z(.012,0,.0),seg=24); rohr('OA',[a,e],.030,me); rohr('OA2',[a+Z(.02,-.036,-.02),e+Z(.01,-.034,.01)],.011,st); rohr('OA3',[a+Z(.02,.036,-.02),e+Z(.01,.034,.01)],.011,st); q=(e-a).to_track_quat('Z','Y').to_matrix(); 
    for t in(.25,.45,.8): koerperform('Ring','zyl',st,(.082,.082,.018),a.lerp(e,t),q,.003,24)
    koerperform('Ellb','zyl',st,(.085,.085,.085),e,(0,math.pi/2,0),.006,24); koerperform('EB','zyl',ro,(.05,.05,.098),e,(0,math.pi/2,0),.004,6); q=(w-e).to_track_quat('Z','Y').to_matrix(); 
    for x,y in((.024,.0),(-.024,.0)): rohr('UA',[e+q@Z(x,y,0),w+q@Z(x*.7,y,0)],.012,me)
    koerperform('UP','wuerfel',ro,(.085,.02,.17),e.lerp(w,.55)+q@Z(0,.032,0),q,.006); koerperform('UZ','zyl',st,(.034,.034,.15),e.lerp(w,.5)+q@Z(0,-.02,0),q,.003,20); koerperform('HG','zyl',st,(.066,.066,.03),w,q,.004,24); koerperform('HP','wuerfel',me,(.075,.036,.075),w+q@Z(0,0,.045),q,.008)
    for i,x in enumerate((-.028,0,.028)):
        g=w+q@Z(x,0,.085); m=g+q@Z(x*.35,.012,.05); s=m+q@Z(0,-.022,.042); rohr('Fi',[g,m],.0095,st); koerperform('Fg','kugel',me,(.023,.023,.023),m,seg=10); koerperform('Fs','kegel',st,(.02,.016,.055),(m+s)/2,(s-m).to_track_quat('Z','Y').to_matrix(),.001,8)
    g=w+q@Z(.045,-.01,.03); m=g+q@Z(.03,-.03,.035); rohr('Da',[g,m,m+q@Z(-.01,-.012,.04)],.009,st); koerperform('Lampe','kugel',K.licht('Rot','#ff3d2e',5),(.013,.013,.013),e.lerp(w,.32)+q@Z(.0,.046,0),seg=10)
    for s in(-1,1): rohr('Schl',[a+Z(.03,.03*s,.03),a.lerp(e,.5)+Z(.05,.045*s,0),e+Z(.045,.03*s,.02),e.lerp(w,.3)+Z(.02,.03*s,.0)],.006,gu)
    # Axt rechts aus einem Ruderblatt
    f=greife(L); u=f+Z(-.02,-.03,-.42); o=f+Z(.01,.03,.36); stab('Stiel',o,u,.0145,K.oelzeug('Holz','#3b291b','#20160e',.5)); 
    for t in(.42,.5,.58): rohr('W',ring(o.lerp(u,t),.017,.017,Matrix.Identity(3),16),.004,rm,True)
    platte('Blatt',[(-.02,-.05),(.10,-.105),(.165,-.05),(.175,.03),(.15,.09),(.05,.055),(-.02,.05)],st,u+Z(-.01,0,.055),Matrix.Rotation(math.radians(-115),3,'Z')@Matrix.Rotation(math.radians(0),3,'X'),.010)
    L.koerper(K.haut('Haut','skin_middleage_caucasian_female.jpg',schmutz=.95),weg=np.where((np.isin(r,[4,5,6]))&(L.A[:,0]>0))[0]); L.augen('eyes_ice.png'); L.brauen(4,'#5c5148',True); k=L.J['head____head']; w=K.strang('W','#b8b4ac',grau=.3,streu=.15); du=K.strang('D','#4a4642',grau=.3)
    ob=lambda p:p[2]>k[2]+.125-.25*max(0,p[1]-k[1]+.03) and p[2]>k[2]+.02
    haare(L,'Kurz',ob,24000,.006,du,lambda p,n:n+Z(0,.4,-.3),.00014); haare(L,'Kamm',lambda p:p[2]>k[2]+.10 and abs(p[0])<.034 and p[1]>k[1]-.075,17000,lambda q:.15,w,lambda p,n:Z(-.55,.75,.30)+n*.35,.00019,.05,.35,1.0,9)
    ey=L.gel('eye.L'); bv=baum([o for o in L.teile if o.name.startswith('Koerper')]); q=[bv.ray_cast(Z(ey.x+.020-.012*t,ey.y-.3,ey.z+.048-.10*t),Z(0,1,0))[0] for t in np.linspace(0,1,16)]
    nm=K.haut('N','skin_middleage_caucasian_female.jpg','#c98a80',schmutz=.2)
    for a_,b_ in((0,6),(10,16)): rohr('Narbe',[x+Z(0,.0011,0) for x in q[a_:b_]],.0019,nm)
    return L
def bolle():
    neu(); P=form(1,49,.7,.85,.60,.45,extra={'nose/nose-volume-incr':.6,'nose/nose-width2-incr':.6,'head/head-round':.6,'head/head-fat-incr':.6,'neck/neck-double-incr':.4,'stomach/stomach-pregnant-incr':.5,'cheek/l-cheek-volume-incr':.5,'cheek/r-cheek-volume-incr':.6,'torso/measure-shoulder-dist-incr':.4})
    po={'spine02':(-3,4,0),'neck01':(4,-3,0),'head':(3,-6,0),'upperarm01.L':(6,0,-31),'upperarm01.R':(-22,0,24),'lowerarm01.R':(-52,0,4),'lowerarm01.L':(-26,-10,-2),'upperleg01.L':(-4,8,4),'upperleg01.R':(2,-6,-4)}
    finger(P,po,'R',(50,60,42),28); finger(P,po,'L',(24,34,26)); L=rahmen(P,po)
    me=K.blech('Blech','#565b57',.6); ge=K.blech('Tonne','#a87a1c',.55); ru=K.blech('Rost','#6b6a5e',.9); rm=K.riemen('Riemen','#2b2018'); gu=K.gummi('Gummi','#1a1c1a')
    L.kleid('proxies/outfit_male_worksuit01.pack',K.textil('Latz','outfit_male_worksuit01_solid.jpg',normal='outfit_male_worksuit01_normal.jpg',ton='#4c4a3c',menge=.8))
    L.mantel('Jacke',K.oelzeug('Oel','#6e5a2a','#4d4022',.65,.36),saum=.44,fall=.07,dick=.018,rest=.09,biege=.8,offen=.035,bilder=62)
    grund(L,'shoes03',gu,True,K.oelzeug('Hand','#4a3423','#2d2119'))
    nah=stoffe(L); bv=baum(nah,L); br=L.gel('spine02'); hu=(L.gel('upperleg01.L')+L.gel('upperleg01.R'))/2
    # Brustplatte aus einer Fahrwassertonne, Schultern aus Reifengummi
    r=REG; n=L.J['neck01____head']; bz=L.J['spine03____head'][2]; vorn=L.A[:,1]<n[1]-.035
    L.panzer('Brust',np.isin(r,[2,3])&vorn&(abs(L.A[:,0])<.150)&(L.A[:,2]>bz-.035)&(L.A[:,2]<n[2]-.055),.038,ge,.007,glaettung=14)
    bv=baum(stoffe(L),L)
    for x,z in((-.11,.135),(.11,.135),(-.12,-.08),(.12,-.08),(0,-.10),(0,.13)):
        h=bv.ray_cast(br+Z(x,-.7,z),Z(0,1,0))[0]
        if h: koerperform('Niet','kugel',ru,(.018,.018,.014),h,seg=8)
    for hh,s_ in(('L',1),('R',-1)):
        sr=L.J[f'upperarm01.{hh}____head']; er=L.J[f'lowerarm01.{hh}____head']; tt=((L.A-sr)@(er-sr))/((er-sr)@(er-sr)); arm=np.isin(r,[4])&(L.A[:,0]*s_>0); ru_=np.isin(r,[2])&(L.A[:,0]*s_>.09)&(L.A[:,2]>sr[2]-.03)&(((L.A-sr)**2).sum(1)<.13**2)
        L.panzer('G1',(arm|ru_)&(tt<.2)&(L.A[:,2]>sr[2]-.075),.05,gu,.010); L.panzer('G2',arm&(tt>.05)&(tt<.42),.043,gu,.010)
    p=gurt('Guertel',bv,hu+Z(0,0,.10),(0,.04,1),.055,rm,.004,.006,10)
    for i,g in((10,(.08,.05,.10)),(33,(.10,.05,.11))): tasche('Tasche',p[i],hu+Z(0,0,.10),g,K.riemen('T','#4a3826'),me)
    # Nebelhorn am Guertel
    q=p[27]; koerperform('Horn','kegel',ge,(.07,.07,.13),q+Z(-.02,-.04,-.08),(math.radians(200),0,0),.003); koerperform('HornT','zyl',ru,(.03,.03,.05),q+Z(-.02,-.04,.0),(0,0,0),.003)
    # Bootshaken
    f=greife(L); bo=L.B[:13380,2].min(); u=Z(f.x-.02,f.y-.02,bo); o=Z(f.x+.02,f.y+.03,bo+2.15); stab('Stange',u,o,.0155,K.oelzeug('Holz','#4d3622','#2a1d12',.5)); koerperform('Huelse','kegel',ru,(.045,.045,.12),o+Z(0,0,-.02),(0,0,0),.003); rohr('Haken',[o,o+Z(0,-.0,.10),o+Z(-.05,-.03,.15),o+Z(-.11,-.05,.10),o+Z(-.10,-.05,.05)],.011,ru); koerperform('Spitze','kegel',ru,(.024,.024,.16),o+Z(0,0,.12),(0,0,0),.002)
    koerperform('Laterne','zyl',me,(.075,.075,.11),o+Z(-.07,-.02,-.20),(0,0,0),.006); koerperform('Flamme','zyl',K.licht('Warm','#ffb04a',7),(.060,.060,.07),o+Z(-.07,-.02,-.20),(0,0,0),.004)
    for i in range(6): w=i*math.pi/3; rohr('Gitter',[o+Z(-.07+.04*math.cos(w),-.02+.04*math.sin(w),-.25),o+Z(-.07+.04*math.cos(w),-.02+.04*math.sin(w),-.15)],.003,ru)
    rohr('Buegel',[o+Z(-.07,-.02,-.145),o+Z(-.045,-.01,-.09),o+Z(0,0,-.07)],.004,ru)
    muetze(L,K.textil('Tuch',farbe='#3a3b34',ton='#2a2b26',menge=.75,web=420),K.textil('Bd',farbe='#22231f',ton='#191a17'),K.oelzeug('Lack','#17181a','#0c0d0e',.4,.3),.004,-5,1.22,ge)
    L.koerper(K.haut('Haut','skin_middleage_caucasian_male.jpg','#f0c0a8',schmutz=1.0)); L.augen('eyes_brownlight.png'); L.brauen(9,'#5a2c14',True); k=L.J['head____head']; w=K.strang('R','#6e3014',grau=.1,streu=.3)
    haare(L,'Rand',lambda p:p[2]<k[2]+.115 and p[2]>k[2]+.012 and p[1]>k[1]+.012,14000,.025,w,lambda p,n:n*.6+Z(0,.5,-.8),.00018,.1,.5,.8)
    ba=lambda p:p[1]<k[1]+.006 and p[2]<k[2]-.014+.75*max(0,p[1]-k[1]+.055) and p[2]>k[2]-.07
    haare(L,'Bart',ba,36000,lambda q:.035+.05*max(0,1-abs(q[0])/.055),w,lambda p,n:n*.9+Z(p.x*3,-.3,-.9),.0002,.22,.5,.7,9)
    haare(L,'Schnauz',lambda p:abs(p[0])<.034 and k[2]+.0<p[2]<k[2]+.012 and p[1]<k[1]-.085,4000,.03,w,lambda p,n:Z(p.x*30,-.4,-.7),.0002,.1,.3,.5)
    return L
def strip():
    L=strippe.baue(); T=strippe.anziehen(L); strippe.ausruestung(L,*T); strippe.kopf(L); return L
if __name__=='__main__':
    for n in sys.argv[1:]:
        t=time.time(); L={'krause':krause,'vesna':vesna,'bolle':bolle,'strippe':strip}[n](); bpy.context.scene['kopf']=list(L.gel('head')); bpy.context.scene['boden']=float(L.B[:13380,2].min()); bpy.ops.wm.save_as_mainfile(filepath=f'/home/claude/figur/aus/{n}.blend'); print(n,'gebaut',time.time()-t,flush=True)
        welt(); flaeche((-1.6,-3,2),(0,0,.1),1.8,190,'#ffe9d0'); flaeche((2.4,1.6,1.4),(0,0,.2),1.2,60,'#8fd6de'); flaeche((-2.0,1.8,1.2),(0,0,.2),1.2,34,'#ffb08a')
        kamera((.9,-4,.5),(0,0,.04),58); male(f'/home/claude/figur/aus/{n}_1.png',700,1000,32)
        k=L.gel('head')+Vector((0,0,.05)); kamera(k+Vector((.18,-1.3,.03)),k+Vector((0,0,-.03)),80); male(f'/home/claude/figur/aus/{n}_k.png',700,700,32); print(n,time.time()-t,flush=True)
