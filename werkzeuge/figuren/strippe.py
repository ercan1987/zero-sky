from ding import *; from szene import *; import time
def baue():
    neu(); P=form(1,34,.62,.42,.55,.6,extra={'nose/nose-hump-incr':.6,'nose/nose-scale-vert-incr':.3,'head/head-rectangular':.5,'cheek/l-cheek-volume-decr':.7,'cheek/r-cheek-volume-decr':.55,'chin/chin-prominent-incr':.3,'eyes/l-eye-height2-incr':.5,'eyes/r-eye-height2-incr':.45,'mouth/mouth-scale-horiz-incr':.3})
    po={'clavicle.L':(0,0,-4),'clavicle.R':(0,0,1),'upperarm01.L':(8,0,-37),'upperarm01.R':(-4,0,33),'lowerarm01.R':(-52,10,8),'lowerarm01.L':(-22,0,-4),'upperleg01.L':(-7,0,0),'upperleg01.R':(5,0,2),'lowerleg01.L':(10,0,0),'spine02':(3,4,0),'neck01':(-4,-6,0),'head':(3,-8,-2)}
    finger(P,po,'L'); finger(P,po,'R',(30,42,30),20); return Leib(P,po)
def anziehen(L):
    r=REG; ml=K.oelzeug('Leder','#33251b','#211913'); me=K.blech('Blech','#4b5552',.55); ru=K.blech('Rost','#6b6a5e',.85); gu=K.gummi('Gummi','#17191a'); kab=K.gummi('Kabel','#8a4a1c',.45); kab2=K.gummi('Kabel2','#20262a',.45)
    L.kleid('proxies/outfit_male_worksuit01.pack',K.textil('Latz','outfit_male_worksuit01_solid.jpg',normal='outfit_male_worksuit01_normal.jpg',ton='#5d5042',menge=.8))
    ma=L.mantel('Mantel',K.plane('Plane',['#7f4322','#633a25','#4f4c42','#2f444a']),saum=.27,fall=.15,dick=.014,rest=.09,biege=.6,bilder=70)
    knie=L.J['lowerleg01.L____head'][2]; fuss=L.J['foot.L____head'][2]
    L.kleid('proxies/shoes_shoes03.pack',gu); st=np.isin(r,[7,8])&(L.A[:,2]<knie-.03)&(L.A[:,2]>fuss-.02); L.schale('Schaft',st,.026,gu,.004,rauh=.01); 
    hand=np.isin(r,[6]); 
    for h in 'LR': hand|=np.isin(r,[5])&(((L.A-L.J[f'wrist.{h}____head'])**2).sum(1)<.055**2)
    L.schale('Handschuh',hand&(np.arange(len(r))<13380),.0025,ml,.002); return ma,ml,me,ru,gu,kab,kab2
def ausruestung(L,ma,ml,me,ru,gu,kab,kab2):
    nah=[o for o in L.teile if o.type=='MESH']; bv=baum(nah,L); rm=K.riemen('Riemen'); br=L.gel('spine02'); hu=(L.gel('upperleg01.L')+L.gel('upperleg01.R'))/2
    # Guertel mit Taschen
    c=hu+Vector((0,0,.07)); p=gurt('Guertel',bv,c,(0,.06,1),.045,rm,.003,.005,6); 
    for i,g in((6,(.075,.045,.10)),(14,(.055,.04,.08)),(30,(.09,.05,.12)),(40,(.06,.04,.09))): tasche('Tasche',p[i],c,g,K.riemen('T','#3a2c20'),me)
    koerperform('Schnalle','wuerfel',ru,(.06,.012,.05),min(p,key=lambda q:q.y)+Vector((0,-.004,0)),(0,0,0),.004)
    # Kabelrolle quer ueber der Brust
    bv2=baum(nah+[o for o in bpy.data.objects if o.name.startswith('Guertel')],L)
    for i in range(6):
        q,_=umlauf(bv2,br+Vector((.0,0,-.02+.006*i)),(.62+.02*(i%3),0,.72),.012+.011*(i%2)+.003*i,80,glaett=14); q=[a+Vector((noise.noise(a*9+Vector((i,0,0)))*.012,0,noise.noise(a*7+Vector((0,i,0)))*.016)) for a in q]; rohr('Kabel',q,.0085 if i%3 else .0065,kab if i%2 else kab2,True)
    # Trommel auf dem Ruecken: das Zeichen der Strippe
    Rb=L.dreh('spine02'); m=br+Rb@Vector((0,.27,.06)); q=Rb@Matrix.Rotation(math.radians(90),3,'Y')
    for s in(-1,1):
        koerperform('Scheibe','zyl',ru,(.36,.36,.014),m+Rb@Vector((s*.115,0,0)),q,.003,40)
        for k in range(6): w=k*math.pi/3; koerperform('Bo','kugel',me,(.02,.02,.02),m+Rb@Vector((s*.124,.14*math.cos(w),.14*math.sin(w))),q,seg=10)
        koerperform('Nabe','zyl',me,(.08,.08,.05),m+Rb@Vector((s*.13,0,0)),q,.004)
    for j in range(3):
        for i in range(11-j): rohr('Wickel',ring(m+Rb@Vector((-.092+.0092*j+i*.0185,0,0)),.10+j*.017,.10+j*.017,q,40,.002,i),.0095,kab if j<2 or i%4 else kab2,True)
    koerperform('Trag','wuerfel',me,(.2,.03,.30),br+Rb@Vector((0,.135,.04)),Rb,.006)
    for s in(-1,1): gurt('Trage',bv2,br+Vector((s*.105,0,.05)),(1,0,0),.034,rm,.004,.004,10)
    # Unterarm links: eingebaute Pruefdose
    a=L.gel('lowerarm01.L'); e=L.gel('wrist.L'); d=(e-a).normalized(); bvm=baum([ma]); 
    for t,b in((.50,.03),(.72,.03)): gurt('Schelle',bvm,a.lerp(e,t),d,b,rm,.002,.006,2,40,.12)
    au=(Vector((1,-.55,.1))-d*Vector((1,-.55,.1)).dot(d)).normalized(); h=bvm.ray_cast(a.lerp(e,.61)+au*.3,-au)[0] or a.lerp(e,.61)+au*.06; R=Matrix((d.cross(au),d,au)).transposed(); koerperform('Dose','wuerfel',me,(.062,.10,.03),h+au*.012,R,.005); koerperform('Schirm','wuerfel',K.licht('LichtC','#37d6cf',3.5),(.04,.05,.004),h+au*.028+d*-.012,R,.001); 
    for k in range(3): koerperform('Buchse','zyl',ru,(.011,.011,.012),h+au*.03+d*.033+d.cross(au)*(-.016+.016*k),R,seg=12)
    sch=L.gel('upperarm01.L'); rohr('Leitung',[h+d*-.05+au*.01,a+au*.09+Vector((0,0,.02)),sch+Vector((.06,-.07,-.05)),sch+Vector((-.05,-.09,.03)),L.gel('neck01')+Vector((.055,-.02,.03))],.005,kab2)
    schal(L,K.textil('Schal',farbe='#3d4a45',ton='#27302e',menge=.6,rau=.95,web=500),3,.019)
    gb=K.glas('Glas','#1a2a2c'); brille(L,ru,gb); k=L.gel('head')
def kopf(L,haut=True):
    L.koerper(K.haut('Haut','skin_middleage_caucasian_male.jpg',schmutz=.8)); L.augen('eyes_grey.png'); L.brauen(8,'#5a4636')
    k=L.J['head____head']; ob=lambda p:p[2]>k[2]+.135-.25*max(0,p[1]-k[1]+.03) and p[2]>k[2]+.02
    ue=lambda p:p[2]>k[2]+.142 and abs(p[0])<.05
    haare(L,'Kurz',lambda p:ob(p),26000,.011,K.strang('Haar','#2b211a',grau=.12),lambda p,n:n*.6+Vector((0,.5,-.5)),.00016,streu=.4)
    haare(L,'Oben',ue,9000,.055,K.strang('Haar2','#2f4a49',grau=.1),lambda p,n:Vector((.5,.55,.25))+n*.5,.00018,.15,.4,.9)
    ba=lambda p:p[1]<k[1]-.0 and p[2]<k[2]-.004+.55*max(0,p[1]-k[1]+.055) and p[2]>k[2]-.085 and not(abs(p[0])<.028 and p[2]>k[2]-.018 and p[2]<k[2]+.004)
    haare(L,'Bart',ba,15000,.007,K.strang('Bart','#33261c',grau=.25),lambda p,n:n*.7+Vector((0,-.1,-.8)),.00014,streu=.5)
def lichter():
    welt(); flaeche((-1.6,-3,2),(0,0,.1),1.6,170,'#ffe6c8'); flaeche((2.4,1.4,1.2),(0,0,.2),1,90,'#38d8e8'); flaeche((-1.8,1.6,1),(0,0,.2),1,50,'#ff4d9a')
if __name__=='__main__':
    t=time.time(); L=baue(); T=anziehen(L); print('Kleid',time.time()-t); ausruestung(L,*T); kopf(L); bpy.ops.wm.save_as_mainfile(filepath='/home/claude/figur/aus/strippe.blend'); lichter()
    kamera((.9,-4,.5),(0,0,-.02),62); male('/home/claude/figur/aus/s1.png',700,1000,40)
    kamera((-2.6,3.1,1.0),(0,0,-.02),62); male('/home/claude/figur/aus/s1h.png',700,1000,40)
    k=L.gel('head')+Vector((0,0,.06)); kamera(k+Vector((.18,-1.25,.03)),k+Vector((0,0,-.03)),85); male('/home/claude/figur/aus/s1k.png',800,800,48); print(time.time()-t)
