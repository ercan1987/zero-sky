"""Zweite Reihe der Berliner fuer den grossen Alexanderplatz: Wirtin, Prediger, Amtmann, Antiquarin, Ringansager, Lehrerin, Nudelkoch, Baeckerin, Schaufensterpuppe und vier Passanten"""
from berlin import *; import berlin as B_
AS={'eyes/l-eye-bag-incr':.6,'eyes/r-eye-bag-incr':.6}
STAND={'spine02':(4,-4,0),'neck01':(5,0,0),'head':(-5,6,0),'upperleg01.L':(-5,6,4),'upperleg01.R':(3,-5,-3),'lowerleg01.L':(9,0,0)}
def lampe(p,r,farbe='#ffd890',kraft=4): koerperform('Birnf','zyl',altblech('Fas','#8a6a2c',.35,.35),(r*1.1,r*1.1,r*1.2),p-Z(0,0,r*1.1),None,.001,12); koerperform('Birne','kugel',K.licht('Bir'+farbe,farbe,kraft),(r*2,r*2,r*2.3),p,seg=14)
def guertel(c,h=.09,b=.05):
    nah=stoffe(c.L); c.bv=baum(nah,c.L); return gurt('Guertel',c.bv,c.hu+Z(0,0,h),(0,.05,1),b,c.rm,.004,.006,8)
def raus(c,p,h=.09): v=p-c.hu-Z(0,0,h); v.z=0; v.normalize(); return v
def schuerze(c,farbe,dunkel,saum=.34,stoff=False,bl=()):
    m=K.verfall(K.textil('Schuerze',farbe=farbe,ton=dunkel,menge=.95,rau=.96,web=240) if stoff else K.oelzeug('Schuerze',farbe,dunkel,.9,.5),.55,[(c.hu+Z(.1,-.2,-.2),.06)],kante='#b8a888',schlamm=.5,boden=c.bo+.45,blut=list(bl))
    return c.L.mantel('Schuerze',m,saum=saum,fall=.07,dick=.022,zack=.035,rest=.10,biege=1.4,bilder=60,aermel=.0,ohne_arm=('L','R'),achsel=.155,schlitz=False,hals=.0,offen=0,wand=.0035,risse=((20,.10),(330,.14),(170,.45),(190,.45),(180,.5)))
def rosa(waffe=None):
    c=anfang(0,53,.55,.70,.50,.44,{**AS,'cheek/l-cheek-volume-incr':.4,'cheek/r-cheek-volume-incr':.4,'neck/neck-double-incr':.3,'mouth/mouth-scale-horiz-incr':.4,'nose/nose-width2-incr':.3},{'spine02':(2,-6,0),'neck01':(4,0,0),'head':(-6,8,3),'upperleg01.L':(-4,8,6),'upperleg01.R':(3,-8,-5),'lowerleg01.L':(8,0,0)},(.36,-.14,.05)); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'toigo_halter_dress_midi','#8a2430',.45,[(hu+Z(-.1,-.15,-.2),.05)]); schuerze(c,'#5a3a26','#2c1a10',.40,bl=[(br+Z(.05,-.18,-.12),.06)]); grund(L,'shoes03',c.gu); p=guertel(c)
    tuch=K.verfall(K.textil('Lappen',farbe='#6e6552',ton='#4a4234',menge=1,rau=.97,web=220),.4); a=p[14]; v=raus(c,a); koerperform('Lappen','wuerfel',tuch,(.09,.014,.20),a+v*.03-Z(0,0,.12),(0,.08,0),.012)
    for i in(30,36,42): a=p[i]; v=raus(c,a); koerperform('Flasche','zyl',K.glas('Fl%d'%i,('#3a5a2a','#6a3a1a','#2a4a5a')[(i//6)%3],.1),(.05,.05,.13),a+v*.04-Z(0,0,.05),None,.012,18); koerperform('Hals','zyl',K.glas('Fl%d'%i,('#3a5a2a','#6a3a1a','#2a4a5a')[(i//6)%3],.1),(.022,.022,.06),a+v*.04+Z(0,0,.04),None,.004,14)
    schal(L,K.verfall(K.textil('Boa',farbe='#7a2f4a',ton='#4a1a2c',menge=.95,rau=.98,web=90),.5,kante='#b06a80'),3,.026)
    for s in(-1,1): koerperform('Ohrring','kugel',K.licht('Rosa','#ff5a9a',3),(.014,.014,.014),c.kf(s*.083,.0,.005),seg=10); rohr('Ohrdraht',[c.kf(s*.080,.0,.03),c.kf(s*.083,.0,.01)],.0015,c.ms)
    def s_(a,b_):
        k=c.k; straehnen(c,'#6a1f16',lambda p:p[2]>k[2]+.098-.45*max(0,p[1]-k[1]+.03) and p[2]>k[2]-.01,30000,.075,lambda p,n:Z(-p.x*1.5,1.1,-.10),kraus=.06,fallen=.35,norm=.05,bueschel=0,grau=.18,dick=.0003); kn=c.kf(0,.095,.150); w=K.strang('Kn','#6a1f16',.85,grau=.2,streu=.4); o=koerperform('Knoten','kugel',K.textil('Kb',farbe='#5a1a12',ton='#3a100a',menge=.6),(.12,.11,.09),kn,seg=20); monster.fell(o,15000,.05,w,None,(.6,.2,.3),.0004,.6)
        for i in range(3): rohr('Nadel',[kn+Z(-.08+.05*i,-.05,.05),kn+Z(.03*i-.02,.07,-.03)],.0025,c.st)
    return ende_(c,'skin_middleage_caucasian_female.jpg','#dfc0a8','eyes_green.png',6,'#4a1f16',[],.35,True,.05,((-.10,.02,.09,.09,0,10),),[(*arm(c,'R',.80,.98),4,'vb')],[],1000,s_)
def lumen(waffe=None):
    c=anfang(1,61,.35,.06,.80,.42,{'cheek/l-cheek-volume-decr':1,'cheek/r-cheek-volume-decr':1,'head/head-oval':.5,'nose/nose-scale-vert-incr':.6,'eyes/l-eye-scale-incr':.6,'eyes/r-eye-scale-incr':.6,'neck/neck-scale-horiz-decr':.5},{'spine03':(3,0,0),'spine02':(0,0,0),'neck01':(-4,0,0),'head':(-12,0,0),'upperleg01.L':(-3,3,2),'upperleg01.R':(2,-3,-2),'lowerleg01.L':(5,0,0)},(.38,-.22,.16),(-.38,-.22,.16)); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'male_casualsuit04','#8a8268',.5); hose(c,['#6a6450','#57523f','#77705a','#4a4636'])
    st=K.verfall(K.textil('Robe',farbe='#b8aa7c',ton='#857848',menge=1,rau=.96,web=300),.7,[(hu+Z(.12,-.1,-.3),.07),(br+Z(-.12,-.1,-.12),.05)],kante='#d8caa0',grau=.15,schlamm=.9,boden=c.bo+.5); ma=L.mantel('Robe',st,saum=.12,fall=.16,dick=.022,rest=.12,biege=.5,bilder=64,aermel={'L':.95,'R':.95},zack=.05,offen=.0,schlitz=False,wand=.004,risse=((40,.14),(95,.2),(160,.12),(215,.22),(275,.14),(330,.12)))
    grund(L,'shoes01',c.gu); p=guertel(c,.10,.03); q,_=umlauf(c.bv,hu+Z(0,0,.10),(0,.05,1),.010,90,glaett=6); seil(q,.010,c.G['hanf'],True)
    # Strahlenkranz aus alten Gluehbirnen, sitzt am Kopf
    m=c.kf(0,.075,.115)
    rohr('Kranz',[m+c.R@Z(.165*math.cos(w),0,.165*math.sin(w)) for w in np.linspace(0,2*math.pi,48,endpoint=False)],.0055,c.ms,True); rohr('Kranz',[m+c.R@Z(.128*math.cos(w),.0,.128*math.sin(w)) for w in np.linspace(0,2*math.pi,44,endpoint=False)],.004,c.ru,True)
    for i in range(12):
        w=i*math.pi/6; d=Z(math.cos(w),0,math.sin(w)); rohr('Kranz',[m+c.R@(d*.128),m+c.R@(d*.215)],.004,c.ms); koerperform('Kranzfas','zyl',c.ms,(.016,.016,.022),m+c.R@(d*.212),(c.R@d).to_track_quat('Z','Y').to_matrix(),.001,12); koerperform('Kranzlicht','kugel',K.licht('Kr%d'%(i%4!=2),('#3a3020','#ffdf9a')[i%4!=2],(.2,4)[i%4!=2]),(.026,.026,.030),m+c.R@(d*.236),seg=12)
    rohr('Kranz',[m+c.R@Z(0,0,-.128),c.kf(0,.10,-.04)],.005,c.ru)
    for i in range(9): w=math.pi*(1.15+.7*i/8); a=br+Z(.115*math.cos(w),-.17+.02*abs(i-4)/4,.10+.17*math.sin(w)+.02); lampe(a,.011,'#ffcf80',2.4 if i%3 else .3)
    koerperform('Auge','zyl',c.ms,(.09,.09,.010),br+Z(0,-.205,-.12),(math.pi/2,0,0),.002,30); koerperform('Augl','kugel',K.licht('Au','#fff0c0',2.5),(.034,.012,.034),br+Z(0,-.212,-.12),seg=16)
    return ende_(c,'skin_old_caucasian_male.jpg','#e2cfbd','eyes_ice.png',2,'#b0a890',[((.0,-.10,.09),.03)],.3,True,.5,(),[(*arm(c,'L',.86,1.02),5,'vb'),(*arm(c,'R',.86,1.02),5,'vb')],[ma],900)
def quast(waffe=None):
    c=anfang(1,66,.30,.14,.50,.44,{**AS,'head/head-triangular':.4,'cheek/l-cheek-volume-decr':.8,'cheek/r-cheek-volume-decr':.8,'nose/nose-hump-incr':.7,'mouth/mouth-angles-down':.5},{'spine03':(5,0,0),'spine02':(6,0,0),'neck01':(8,0,0),'head':(-8,0,0),'upperleg01.L':(-2,2,1),'upperleg01.R':(2,-2,-1),'lowerleg01.L':(5,0,0)},(.28,-.16,.10)); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'toigo_male_double-breasted_suit','#77736a',.75,[(br+Z(.12,-.12,-.05),.05),(c.kr+Z(0,-.07,0),.06),(g('lowerarm01.L')+Z(.03,.03,0),.05)]); grund(L,'shoes01',K.oelzeug('Schuh','#2a2622','#141210',.9,.5)); p=guertel(c,.07,.04)
    for i in range(7): a=p[6+3*i]; v=raus(c,a,.07); koerperform('Stempel','zyl',(c.ms,c.ru)[i%2],(.026,.026,.05),a+v*.022-Z(0,0,.05),None,.003,14); koerperform('Knauf','kugel',K.textil('Holz',farbe='#5a2f1a',ton='#3a1c0e',menge=.5),(.026,.026,.030),a+v*.022-Z(0,0,.01),seg=12)
    c.G['sch']=K.verfall(K.textil('Schoner',farbe='#23221f',ton='#121110',menge=.9,rau=.9,web=300),0)
    Rb=c.Rb; D=br+Rb@Z(0,.20,-.02); koerperform('Akten','wuerfel',K.verfall(K.textil('Pappe',farbe='#6e5a3a',ton='#4a3a22',menge=.95,rau=.95,web=60),.3),(.30,.13,.36),D,Rb,.010)
    for i in range(9): koerperform('Blaetter','wuerfel',K.verfall(K.textil('Papier',farbe='#b9b094',ton='#8a805f',menge=.95,rau=.97,web=30),.3,kante='#8a805f'),(.24+.03*rng.random(),.010,.10+.05*rng.random()),D+Rb@Z(rng.normal(0,.01),-.05+.0125*i,.20),Rb@Matrix.Rotation(rng.normal(0,.10),3,'Y'),.001)
    for s in(-1,1): traeger('Traeger',c.bv,br+Z(s*.10,0,.05),(1,0,0),.034,c.rm,br.z-.05)
    brille(L,c.ms,K.glas('Lese','#9ab0b0',.05),False,r=.017); koerperform('Schlips','wuerfel',K.verfall(K.textil('Schlips',farbe='#3a4a3a',ton='#223022',menge=.9),.4),(.05,.012,.26),br+Z(.0,-.165,-.04),(-.05,.04,0),.006)
    return ende_(c,'skin_old_caucasian_male.jpg','#dccbbb','eyes_grey.png',11,'#8a857a',[],.3,True,.35,((-.11,.04,.08,.09,0,8),),[(c.kl+Z(0,0,.0),c.kl+Z(0,0,.06),3,'kb'),(*arm(c,'L',.45,.86),7,'sch'),(*arm(c,'R',.45,.86),7,'sch')],[],600,lambda a,b_: straehnen(c,'#8f8a7e',lambda p:p[2]>c.k[2]+.02 and p[2]<c.k[2]+.125 and p[1]>c.k[1]-.03,8000,.045,lambda p,n:Z(p.x*3,.6,-.5)+n*.2,grau=.6,bueschel=60))
def addo(waffe=None):
    c=anfang(0,74,.30,.34,.32,.42,{**AS,'head/head-age-incr':.8,'cheek/l-cheek-volume-decr':.5,'cheek/r-cheek-volume-decr':.5,'nose/nose-width2-incr':.5},{'spine03':(8,0,0),'spine02':(12,3,0),'neck01':(10,0,0),'head':(-18,-6,0),'upperleg01.L':(-6,4,3),'upperleg01.R':(2,-3,-2),'lowerleg01.L':(14,0,0),'lowerleg01.R':(5,0,0)},(.27,-.20,.12)); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'female_casualsuit02','#5a4a5a',.4); hose(c,['#3a3040','#2e2834','#4a3c44','#242028'])
    ma=mantel(c,'Mantel',['#5a2f4a','#46263c','#6a4a2c','#3c2a40'],saum=.26,fall=.13,dick=.028,aermel={'L':.86,'R':.86},offen=.04,rest=.13,biege=.5); grund(L,'shoes01',K.oelzeug('Schuh','#3a2c22','#1c140e',.9,.6)); p=guertel(c,.10,.05); far=['#6a1f1a','#1f3a4a','#5a4a1f','#2f4a2a','#4a2a4a','#7a5a2a']
    for i in range(8): # Buecher rundum am Guertel und auf dem Ruecken
        a=p[5+int(8.2*i)%len(p)]; v=raus(c,a,.1); q=v.to_track_quat('Y','Z').to_matrix(); koerperform('Buch','wuerfel',K.oelzeug('B%d'%(i%6),far[i%6],'#1a120c',.7,.6),(.075,.030,.115),a+v*.035-Z(0,0,.07),q,.003); koerperform('Schnitt','wuerfel',K.textil('Schnitt',farbe='#b8a67c',ton='#8a7850',menge=.8,web=40),(.070,.022,.119),a+v*.036-Z(0,0,.071),q,.001)
    Rb=c.Rb; D=br+Rb@Z(0,.20,-.05)
    for i in range(7): koerperform('Stapel','wuerfel',K.oelzeug('B%d'%(i%6),far[(i*5+2)%6],'#1a120c',.7,.6),(.24+.03*(i%3),.17,.042),D+Rb@Z(rng.normal(0,.010),0,-.15+.045*i),Rb@Matrix.Rotation(rng.normal(0,.09),3,'Z'),.003)
    for s in(-1,1): rohr('Schnur',[D+Rb@Z(s*.07,-.10,-.18),D+Rb@Z(s*.07,.095,-.18),D+Rb@Z(s*.07,.095,.16),D+Rb@Z(s*.07,-.10,.16)],.004,c.G['hanf'],True); traeger('Traeger',c.bv,br+Z(s*.09,0,.05),(1,0,0),.034,c.rm,br.z-.05)
    brille(L,c.ms,K.glas('Lese','#a0b8b0',.05),False,r=.021); e=brille(L,c.ru,K.glas('Lupe2','#5a7a70',.05),True,r=.020); schal(L,K.verfall(K.textil('Tuch',farbe='#8a6a2a',ton='#5a4216',menge=.95,web=200),.3),2,.022)
    tu=K.verfall(K.textil('Kopftuch',farbe='#7a3a1c',ton='#4a2010',menge=1,rau=.95,web=150),.4,kante='#c08a50'); o=koerperform('Turban','kugel',tu,(.196,.232,.150),c.kf(0,.016,.140),c.R@Matrix.Rotation(-.15,3,'X'),seg=36); rauh(o,.016,.05)
    for i in range(3): rohr('Turbanw',ring(c.kf(0,.006,.090+.022*i),.092+.004*(i%2),.112,c.R@Matrix.Rotation(-.14-.1*i,3,'X'),40,.006,i*2.),.016,tu,True)
    return ende_(c,'skin_old_african_female.jpg','#c0a68e','eyes_darkbrown.png',6,'#4a4640',[],.3,True,.05,((-.11,-.05,.09,.10,1,8),),[(*arm(c,'R',.84,1.0),4,'vb')],[ma],900)
def jupp(waffe=None):
    c=anfang(1,49,.80,.55,.62,.40,{**AS,'head/head-square':.4,'nose/nose-width2-incr':.6,'nose/nose-hump-incr':.6,'chin/chin-width-incr':.6,'neck/neck-scale-horiz-incr':.4},{'spine02':(-3,8,0),'neck01':(0,0,0),'head':(-4,-8,-3),'upperleg01.L':(-5,10,7),'upperleg01.R':(4,-10,-7),'lowerleg01.L':(9,0,0)},(.42,-.16,.05),(-.34,-.26,.20)); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'toigo_suit_with_dinner_jacket','#a8741c',.85,[(br+Z(-.14,-.10,-.02),.06),(c.kl+Z(0,-.07,.0),.07),(g('lowerarm01.R')+Z(-.03,.03,0),.05)]); grund(L,'shoes03',c.gu,True); p=guertel(c,.08,.07); koerperform('Pokal','zyl',c.ms,(.13,.13,.018),hu+Z(0,-.235,.08),(math.pi/2,0,0),.004,30); koerperform('Stern','zyl',c.st,(.08,.08,.024),hu+Z(0,-.238,.08),(math.pi/2,0,0),.003,5)
    G_=altblech('Flitter','#c79a2c',.15,.22)
    for i in range(110):
        w=rng.uniform(-1.2,1.2); z=rng.uniform(-.22,.16); a=c.bv.ray_cast(br+Z(math.sin(w)*.6,-math.cos(w)*.6,z),Z(-math.sin(w),math.cos(w),0))
        if a[0] is not None: koerperform('Flitter','zyl',G_,(.014,.014,.003),a[0]+a[1]*.002,a[1].to_track_quat('Z','Y').to_matrix(),0,8)
    h=greife(L,'R'); d=Z(.12,-.55,.80).normalized(); stab('Mikro',h-d*.06,h+d*.09,.013,c.gs); koerperform('Mikrokopf','kugel',c.st,(.052,.052,.058),h+d*.115,seg=20); koerperform('Mikroring','zyl',c.ms,(.056,.056,.010),h+d*.105,d.to_track_quat('Z','Y').to_matrix(),.001,24); rohr('Mikrokabel',[Z(*x) for x in lauf([h-d*.06,h-d*.14+Z(0,.05,-.05),hu+Z(-.18,-.12,.10)],16)],.005,c.gs)
    L.kleid('proxies/hat_fedora01.pack',K.verfall(K.textil('Hut',farbe='#6a4a1c',ton='#3a2810',menge=1,rau=.95,web=260),.5,kante='#b08a4a')); schal(L,K.verfall(K.textil('Fliege',farbe='#6a1f1a',ton='#3c0f0c',menge=.95),.2),1,.016)
    return ende_(c,'skin_middleage_caucasian_male.jpg','#d9b79e','eyes_blue.png',12,'#3a2416',[((-.05,-.07,.03),.022)],.6,True,.05,((-.12,-.14,.08,.09,1,10),),[(*arm(c,'L',.80,.98),5,'vb')],[],600,lambda a,b_: haare(L,'Schnauz',lambda p:p[1]<c.k[1]-.075 and c.k[2]-.036<p[2]<c.k[2]-.020 and abs(p[0]-c.k[0])<.036,6500,.042,K.strang('Sn','#2c1a10',.6,grau=.2),lambda p,n:Z((p.x-c.k[0])*60,-.25,-.35),.00022,.2,.6))
def nour(waffe=None):
    c=anfang(0,35,.40,.22,.50,.52,{'cheek/l-cheek-bones-incr':.5,'cheek/r-cheek-bones-incr':.5,'eyes/l-eye-scale-incr':.3,'eyes/r-eye-scale-incr':.3,'nose/nose-hump-incr':.3},{'spine02':(3,4,0),'neck01':(4,0,0),'head':(-3,-8,-4),'upperleg01.L':(-3,3,2),'upperleg01.R':(2,-3,-2),'lowerleg01.L':(7,0,0)},(.28,-.16,.10)); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'female_casualsuit02','#5d6a6a',.4); hose(c,['#34404a','#2a333c','#4a4438','#20282e'],loch=.8)
    st=K.verfall(K.textil('Strick',farbe='#a8762a',ton='#7a5218',menge=.95,rau=.98,web=160),.8,[(g('lowerarm01.L')+Z(.04,.03,0),.05),(br+Z(-.10,-.15,-.15),.05)],kante='#d0a868',schlamm=.3,boden=c.bo+.5); ma=L.mantel('Strickjacke',st,saum=.34,fall=.10,dick=.028,rest=.14,biege=.4,bilder=60,aermel={'L':.90,'R':.90},zack=.03,offen=.05,wand=.006,risse=((60,.08),(200,.12),(300,.08)))
    grund(L,'shoes03',c.gu); nah=stoffe(L); bv=baum(nah,L); gurt('Quer',bv,br,(.55,0,.80),.040,c.rm,.004,.005,12); q=c.Rb; m=hu+Z(.22,.02,.02); koerperform('Ranzen','wuerfel',K.oelzeug('Ranzen','#6a3a1c','#3a1e0e',.8,.5),(.10,.26,.20),m,None,.014); koerperform('Klappe','wuerfel',K.oelzeug('Ranzen','#6a3a1c','#3a1e0e',.8,.5),(.115,.27,.09),m+Z(.004,0,.06),None,.010); koerperform('Schnalle','wuerfel',c.ms,(.010,.03,.03),m+Z(.060,-.06,.01),None,.002)
    for i in range(3): koerperform('Heft','wuerfel',K.textil('H%d'%i,farbe=('#b8ae90','#4a6a7a','#8a4a3a')[i],ton='#5a5040',menge=.8),(.014,.20,.16),m+Z(-.025+.022*i,0,.06),(0,.04*i,0),.002)
    # Kopftuch: Kappe, Falten am Hals, ein Ende ueber der Schulter
    tu=K.verfall(K.textil('Tuch',farbe='#3f6a72',ton='#26454c',menge=.95,rau=.95,web=300),.25,kante='#8ab0b4'); k=c.ko&(L.A[:,2]>c.k[2]-.12)
    def frei(p): return (p[:,1]>c.k[1]-.055)|(p[:,2]>c.k[2]+.118)
    kopf=(np.isin(c.r,[0,1]) if (np.isin(c.r,[0,1])&k).sum()>200 else np.ones(len(c.r),bool))&k&frei(L.A); o=L.schale('Kopftuch',kopf,.016,tu,.004,rauh=.008); schal(L,tu,4,.024,rx=.088,ry=.092,hoch=.012); schal(L,tu,2,.024,rx=.12,ry=.11,hoch=-.05)
    koerperform('Kreide','wuerfel',K.textil('Kr',farbe='#e0dccf',ton='#b0aa98',menge=.3),(.012,.012,.05),br+Z(.09,-.16,.0),(0,.2,0),.002); koerperform('Tafelk','wuerfel',c.gs,(.05,.02,.06),br+Z(.09,-.155,-.03),(0,.1,0),.003)
    return ende_(c,'skin_young_caucasian_female2.jpg','#cfae92','eyes_brown.png',7,'#1c130c',[],.25,True,.0,((-.10,-.05,.08,.09,2,8),),[(*arm(c,'L',.94,1.04),2,'vb')],[ma],700)
def kalle(waffe=None):
    c=anfang(1,46,.60,.78,.40,.38,{**AS,'cheek/l-cheek-volume-incr':.5,'cheek/r-cheek-volume-incr':.5,'neck/neck-double-incr':.4,'stomach/stomach-pregnant-incr':.5,'head/head-round':.5},{'spine02':(-2,-5,0),'neck01':(6,0,0),'head':(-6,6,0),'upperleg01.L':(-3,9,6),'upperleg01.R':(3,-9,-6),'lowerleg01.L':(7,0,0)},(.42,-.15,.05)); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'male_casualsuit02','#7a8070',.7,[(br+Z(.12,-.15,.05),.05)]); hose(c,['#3a3f3a','#2c302c','#4a4632','#242723']); schuerze(c,'#a89a80','#7a6c50',.36,True,[(br+Z(-.05,-.2,-.15),.08),(hu+Z(.08,-.2,-.05),.06)]); grund(L,'shoes03',c.gu,True); p=guertel(c)
    a=p[12]; v=raus(c,a); koerperform('Kelle','zyl',c.st,(.11,.11,.05),a+v*.06-Z(0,0,.20),None,.02,24); rohr('Kellenstiel',[a+v*.05-Z(0,0,.18),a+v*.035+Z(0,0,.07)],.006,c.st)
    for i in range(5): a=p[34]+Z(.012*i,0,0); v=raus(c,p[34]); rohr('Staebchen',[a+v*.02-Z(0,0,.10),a+v*.03+Z(.004*i,0,.10)],.0035,K.textil('Hz',farbe='#8a5a2a',ton='#5a3816',menge=.5))
    nk=g('neck01'); koerperform('Handtuch','wuerfel',K.verfall(K.textil('Htuch',farbe='#9a3a2a',ton='#6a221a',menge=.95,web=200),.4),(.10,.05,.26),br+Z(.13,-.165,.02),(-.1,.05,0),.014)
    tu=K.verfall(K.textil('Stirnband',farbe='#b8ae94',ton='#8a7c5c',menge=.95,web=200),.3); [rohr('Stirnband',ring(c.kf(0,.004,.092+.016*i),.086,.106,c.R@Matrix.Rotation(-.12,3,'X'),40,.004,i*2.),.011,tu,True) for i in range(2)]; koerperform('Knotenb','kugel',tu,(.035,.03,.03),c.kf(0,.118,.085),seg=14)
    return ende_(c,'skin_middleage_asian_male.jpg','#d6b696','eyes_darkbrown.png',6,'#17110d',[((.06,-.05,.0),.02),(tuple(g('lowerarm01.R').lerp(g('wrist.R'),.4))+(0,),.05)],.4,True,.0,(),[(*arm(c,'L',.70,.90),4,'vb')],[],600,lambda a,b_: schopf(c,'#17120e',.05,12000,.100,grau=.2))
def wanda(waffe=None):
    c=anfang(0,41,.85,.62,.62,.42,{'cheek/l-cheek-volume-incr':.4,'cheek/r-cheek-volume-incr':.4,'head/head-round':.4,'eyes/l-eye-bag-incr':.4,'eyes/r-eye-bag-incr':.4},{'spine02':(0,5,0),'neck01':(3,0,0),'head':(-3,-7,0),'upperleg01.L':(-3,7,5),'upperleg01.R':(3,-8,-5),'lowerleg01.L':(7,0,0)},(.40,-.15,.05)); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'female_casualsuit02','#8a7a68',.5); hose(c,['#5a4a3a','#463a2e','#6a5a40','#3a3026']); schuerze(c,'#b8ae98','#8c8068',.30,True); grund(L,'shoes03',c.gu,True); p=guertel(c); a=p[16]; v=raus(c,a); rohr('Nudelh',[a+v*.05+Z(.0,0,-.16),a+v*.05+Z(0,0,.10)],.024,K.textil('Hz',farbe='#8a5a2a',ton='#5a3816',menge=.6)); rohr('Griffe',[a+v*.05+Z(.0,0,-.21),a+v*.05+Z(0,0,.15)],.010,c.ru)
    mehl=K.textil('Mehl',farbe='#ddd6c6',ton='#c0b8a4',menge=.6,rau=1,web=60)
    tu=K.verfall(K.textil('Tuch',farbe='#a8412c',ton='#74261a',menge=1,rau=.95,web=160),.4,kante='#d88a68'); o=koerperform('Kopftuch','kugel',tu,(.190,.226,.150),c.kf(0,.014,.128),c.R@Matrix.Rotation(-.12,3,'X'),seg=36); rauh(o,.010,.05); koerperform('Tuchknoten','kugel',tu,(.05,.035,.035),c.kf(0,.125,.06),seg=14)
    for s in(-1,1): rohr('Zipfel',[c.kf(0,.125,.06),c.kf(s*.03,.15,.02),c.kf(s*.045,.15,-.03)],.012,tu)
    return ende_(c,'skin_young_caucasian_female.jpg','#e6cdbb','eyes_lightblue.png',4,'#7a5a3a',[],.15,False,.15,((-.11,.0,.09,.10,0,8),),[],[],600,lambda a,b_: straehnen(c,'#8a6a40',lambda p:p[2]>c.k[2]+.03 and p[2]<c.k[2]+.12 and (p[1]>c.k[1]+.03 or abs(p[0]-c.k[0])>.055),6000,.07,lambda p,n:Z(p.x*4,.1,-.8)+n*.3,bueschel=50))
def puppe(waffe=None):
    c=anfang(0,24,.45,.08,.72,.60,{},{'spine02':(0,10,0),'neck01':(0,0,0),'head':(0,-14,6),'upperleg01.L':(-6,6,3),'upperleg01.R':(4,-8,-4),'lowerleg01.L':(4,0,0)},(.40,-.22,.18),(-.30,-.10,.02)); br,hu,g=c.br,c.hu,c.g; L=c.L
    pl=K.verfall(K.oelzeug('Kunststoff','#c9c3b4','#8f8672',.35,.32),0,schlamm=.5,boden=c.bo+.4); anzug(c,'aethelraed_flapper_dress','#6a3f7a',.12,[(hu+Z(.1,-.14,-.16),.07),(hu+Z(-.12,-.12,-.30),.08)]); L.koerper(pl,drunter=.012)
    ei=koerperform('Gesicht','kugel',pl,(.166,.212,.262),c.kf(0,-.012,.052),c.R,seg=48)
    for q,r_ in ((g('neck01'),.062),): rohr('Naht',ring(q+Z(0,0,.02),r_,r_,L.dreh('neck01'),30),.004,c.gs,True)
    for h in 'LR':
        for a,b,r_ in ((g(f'upperarm01.{h}'),g(f'lowerarm01.{h}'),.040),(g(f'lowerarm01.{h}'),g(f'wrist.{h}'),.026)): d=(b-a).normalized(); rohr('Naht',ring(b,r_,r_,d.to_track_quat('Z','Y').to_matrix(),26),.004,c.gs,True)
        a=g(f'lowerleg01.{h}'); rohr('Naht',ring(a,.062,.062,None or Matrix.Identity(3),28),.0045,c.gs,True)
    koerperform('Optik','zyl',c.ru,(.040,.040,.014),c.kf(.032,-.108,.070),c.R@Matrix.Rotation(math.pi/2+.1,3,'X'),.002,22); koerperform('Glut','kugel',K.licht('Glut','#ff3a5a',6),(.020,.012,.020),c.kf(.032,-.117,.070),seg=12)
    sch=K.verfall(K.textil('Preis',farbe='#c8b040',ton='#8a7420',menge=.7,web=40),.2); koerperform('Preisschild','wuerfel',sch,(.075,.004,.05),g('wrist.L')+Z(.01,-.045,-.07),(0,.3,0),.002); rohr('Faden',[g('wrist.L')+Z(0,-.02,.0),g('wrist.L')+Z(.01,-.045,-.045)],.001,c.G['hanf'])
    def bob(a,b_): straehnen(c,'#17131a',lambda p:p[2]>c.k[2]+.02 and p[1]>c.k[1]-.05,26000,.16,lambda p,n:Z(p.x*2.5,.1,-1)+n*.15,kraus=.03,fallen=1.,norm=.4,bueschel=0,grau=.02,dick=.0003)
    for i in range(4): a=c.kf(-.02-.012*i,-.112+.004*i,.10-.026*i); b=c.kf(-.032-.010*i,-.110+.005*i,.076-.026*i); rohr('Sprung',[a,b],.0016,c.gs)
    bv,alle=huelle(L); bob(bv,alle); return L
def muhme(waffe=None):
    c=anfang(0,69,.35,.40,.28,.42,{**AS,'head/head-age-incr':.7,'head/head-round':.4},{'spine03':(10,0,0),'spine02':(16,-3,0),'neck01':(12,0,0),'head':(-24,5,0),'upperleg01.L':(-10,4,3),'upperleg01.R':(2,-4,-3),'lowerleg01.L':(18,0,0),'lowerleg01.R':(8,0,0)},(.30,-.20,.08)); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'female_casualsuit02','#5a5a4c',.5); hose(c,['#46423a','#36332c','#554a36','#2a2823']); ma=mantel(c,'Steppjacke',['#4a5a3a','#3a482f','#5a5232','#6a4a2a'],saum=.42,fall=.06,dick=.040,aermel=1.0,offen=.02,muster=7.,biege=1.6); grund(L,'shoes03',c.gu,True); p=guertel(c,.10,.04)
    Rb=c.Rb; D=br+Rb@Z(0,.25,.02); b=koerperform('Buendel','kugel',K.verfall(K.plane('Bd',['#7a4a2a','#5a5a3a','#6a3a2a','#4a4a4a'],gr=5.,menge=.9,rau=.95),.6),(.46,.34,.44),D,Rb,seg=40); rauh(b,.05,.12)
    for i in range(4): rohr('Buschnur',[D+Rb@(Matrix.Rotation(i*.8,3,'Z')@Z(.235*math.cos(w),0,.225*math.sin(w))) for w in np.linspace(0,2*math.pi,40,endpoint=False)],.007,c.G['hanf'],True)
    koerperform('Topf','zyl',c.ru,(.15,.15,.10),D+Rb@Z(-.20,.05,-.20),Rb,.008,26); koerperform('Kessel','kugel',c.ms,(.13,.13,.11),D+Rb@Z(.20,.06,-.19),Rb,seg=22)
    for s in(-1,1): traeger('Traeger',c.bv,br+Z(s*.10,0,.05),(1,0,0),.045,c.rm,br.z-.05)
    tu=K.verfall(K.textil('Tuch',farbe='#8a4a5a',ton='#5a2a38',menge=1,rau=.95,web=150),.4,kante='#c08a98'); o=koerperform('Kopftuch','kugel',tu,(.186,.222,.170),c.kf(0,.010,.112),c.R,seg=36); rauh(o,.010,.05); schal(L,tu,2,.020)
    return ende_(c,'skin_old_asian_female.jpg','#d2b89c','eyes_darkbrown.png',4,'#6b6356',[],.3,True,.05,((-.11,-.05,.09,.10,2,8),),[(*arm(c,'L',.9,1.02),3,'vb')],[ma],900)
def goere(waffe=None):
    c=anfang(0,22,.45,.12,.56,.56,{'cheek/l-cheek-volume-decr':.5,'cheek/r-cheek-volume-decr':.5,**AS},{'spine02':(-2,10,0),'neck01':(4,0,0),'head':(-4,-10,-6),'upperleg01.L':(-4,8,6),'upperleg01.R':(4,-4,-3),'lowerleg01.L':(12,0,0)},(.32,-.14,.06)); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'female_sportsuit01','#4a4a52',.7); hose(c,['#1e2024','#2a2426','#17181b','#34282a'],rechts=.22,loch=1.); ma=mantel(c,'Lederjacke',None,mat=K.verfall(K.oelzeug('Leder','#26221f','#100e0c',.8,.42),.6,[(br+Z(.13,-.1,-.1),.05)],kante='#7a5a3a',grau=.05),saum=.60,fall=.03,dick=.018,aermel={'L':1.0,'R':.0},ohne_arm=('R',),achsel=.150,offen=.12); grund(L,'shoes03',c.gu,True); p=guertel(c,.07,.05)
    for i in range(0,len(p),3): a=p[i]; v=raus(c,a,.07); koerperform('Niete','kugel',c.st,(.014,.014,.014),a+v*.010,seg=8)
    rohr('Kette',[Z(*x) for x in lauf([p[8],hu+Z(.17,-.16,-.06),p[20]],18)],.006,c.st); schal(L,K.verfall(K.textil('Hals',farbe='#a8324a',ton='#6a1a2c',menge=.95),.4),2,.017); koerperform('Ohr','wuerfel',c.me,(.016,.05,.06),c.kf(.090,.0,.05),c.R,.004); koerperform('Glimm','wuerfel',K.licht('Pi','#ff4ad0',4),(.004,.03,.010),c.kf(.100,.0,.06),c.R)
    def iro(a,b_): k=c.k; straehnen(c,'#c23a8a',lambda p:abs(p[0]-k[0])<.026 and p[2]>k[2]+.095-.9*max(0,p[1]-k[1]) and p[2]>k[2]+.02,14000,lambda p:.115+.03*noise.noise(Vector(p)*30),lambda p,n:Z((p.x-k[0])*2,.35,1.)+n*.6,kraus=.03,fallen=.05,norm=.9,bueschel=70,grau=.0,dick=.0003); haare(L,'Stoppel',lambda p:p[2]>k[2]+.05 and p[1]>k[1]-.045,9000,.006,K.strang('St','#2a2024',.8),lambda p,n:n,.00016)
    return ende_(c,'skin_young_caucasian_female.jpg','#e2ccc0','eyes_ice.png',8,'#2a1a20',[((.05,-.07,.02),.018)],.4,True,.35,((-.10,-.15,.07,.08,0,10),),[(*arm(c,'R',.50,.95),7,'vb'),(c.kl+Z(0,0,.0),c.kl+Z(0,0,.07),4,'kb')],[ma],500,iro)
def kurier(waffe=None):
    c=anfang(1,27,.60,.12,.66,.52,{**AS},{'spine02':(6,-5,0),'neck01':(4,0,0),'head':(-6,8,0),'upperleg01.L':(-8,4,3),'upperleg01.R':(5,-3,-2),'lowerleg01.L':(14,0,0)},(.34,-.18,.08)); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'male_casualsuit04','#4a505a',.6); hose(c,['#2f3a44','#242c34','#3f3a30','#1c2228']); ma=L.mantel('Regenjacke',K.verfall(K.oelzeug('Oel','#c2561c','#6a2a0c',.6,.4),.5,[(br+Z(-.14,-.1,-.1),.06)],kante='#e8a060',grau=.05,schlamm=.5,boden=c.bo+.6),saum=.46,fall=.09,dick=.030,rest=.12,biege=.7,bilder=60,aermel=1.0,zack=.03,offen=.02,wand=.004,risse=((60,.10),(200,.14),(310,.10))); grund(L,'shoes03',c.gu,True); p=guertel(c)
    nah=stoffe(L); bv=baum(nah,L); gurt('Quer',bv,br,(.60,0,.78),.055,c.rm,.004,.006,12); Rb=c.Rb; D=br+Rb@Z(.02,.21,-.05); koerperform('Kiste','wuerfel',c.me,(.34,.22,.36),D,Rb,.018); koerperform('Streif','wuerfel',c.ge,(.345,.225,.05),D+Rb@Z(0,0,.06),Rb,.004); koerperform('Leuchte','wuerfel',K.licht('Rueck','#ff3a2a',3),(.10,.010,.018),D+Rb@Z(0,.115,-.10),Rb,.002)
    o=koerperform('Kapuze','kugel',K.oelzeug('Oel','#c2561c','#6a2a0c',.6,.4),(.23,.20,.17),g('neck01')+Z(0,.075,.02),c.Rb,seg=30); rauh(o,.018,.05); brille(L,c.gs,K.glas('Br','#2a1a0a',.1)); schal(L,K.verfall(K.textil('Hals',farbe='#2f3a3a',ton='#1a2222',menge=.95),.2),2,.018)
    return ende_(c,'skin_young_african_male.jpg','#c4aa94','eyes_darkbrown.png',6,'#17110d',[],.3,True,.0,(),[(*arm(c,'L',.96,1.05),2,'vb'),(c.kr+Z(0,0,.0),c.kr+Z(0,0,.07),4,'kb')],[ma],500,lambda a,b_: haare(L,'Locken',lambda p:p[2]>c.k[2]+.06-.3*max(0,p[1]-c.k[1]) and p[1]>c.k[1]-.07 and p[2]>c.k[2]+.02,16000,.035,K.strang('L','#14100d',.9),lambda p,n:n,.00025,1.2,.6))
def pelzmann(waffe=None):
    c=anfang(1,63,.55,.88,.60,.36,{**AS,'cheek/l-cheek-volume-incr':.4,'cheek/r-cheek-volume-incr':.4,'neck/neck-double-incr':.6,'nose/nose-volume-incr':.7,'stomach/stomach-pregnant-incr':.4},{'spine02':(-3,4,0),'neck01':(3,0,0),'head':(-3,-5,0),'upperleg01.L':(-4,10,8),'upperleg01.R':(3,-10,-8),'lowerleg01.L':(8,0,0)},(.46,-.12,.04)); br,hu,g=c.br,c.hu,c.g; L=c.L
    anzug(c,'male_casualsuit04','#7a7464',.6); hose(c,['#4a3a5a','#3a2e46','#5a4a4a','#2c2434']); ma=mantel(c,'Pelz',None,mat=K.verfall(K.textil('Fell',farbe='#5a4632',ton='#352819',menge=1,rau=1,web=40),.5,[(br+Z(.15,-.1,-.2),.06)],kante='#8a7050'),saum=.24,fall=.12,dick=.044,aermel=1.0,offen=.10,rest=.13,biege=.8); grund(L,'shoes03',c.gu,True); p=guertel(c,.09,.06)
    koerperform('Uhr','zyl',c.ms,(.06,.06,.016),br+Z(.03,-.24,-.18),(math.pi/2,0,0),.003,24); rohr('Uhrk',[Z(*x) for x in lauf([br+Z(.03,-.24,-.15),br+Z(.09,-.24,-.12),br+Z(.14,-.18,-.02)],14)],.0025,c.ms)
    mu=K.verfall(K.textil('Fellm',farbe='#463626',ton='#281c12',menge=1,rau=1,web=40),.2); o=koerperform('Muetze','kugel',mu,(.216,.250,.150),c.kf(0,.006,.140),c.R,seg=36); rauh(o,.012,.04)
    for s in(-1,1): koerperform('Klappe','kugel',mu,(.05,.11,.15),c.kf(s*.098,.012,.045),c.R,seg=20)
    def bart(a,b_): monster.fell(o,16000,.022,K.strang('Fm','#4a3826',.9,grau=.2,streu=.5),None,(.3,.1,-.2),.0004,.6); haare(L,'Bart',lambda p:p[1]<c.k[1]+.004 and p[2]<c.k[2]-.012+.75*max(0,p[1]-c.k[1]+.055) and p[2]>c.k[2]-.09,12000,.075,K.strang('B','#8a8478',.85,grau=.6),lambda p,n:n*.4+Z(0,-.1,-1.),.0002,.4,.9)
    return ende_(c,'skin_old_caucasian_male.jpg','#dcb8a4','eyes_blue.png',12,'#8a8478',[],.4,True,.0,(),[(*arm(c,'R',.94,1.03),2,'vb')],[ma],600,bart)
ALLE=('rosa','lumen','quast','addo','jupp','nour','kalle','wanda','puppe','muhme','goere','kurier','pelzmann')
