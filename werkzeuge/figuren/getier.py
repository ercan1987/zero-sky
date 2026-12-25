"""Tiere der grossen Staedte. python3 getier.py bau kaiman | satz kaiman | probe kaiman"""
import sys
if sys.argv[1:2]==["bau"]: from monster import *; import monster as MO
def kaiman_bau():
    pass
    neu(); ha=chitin('Haut','#3a4230','#171c14','#7c8262',.5,.55); hb=chitin('Bauch','#8a8260','#5a5238','#b8b088',.55,.2); zn=K.textil('Zahn',farbe='#c8bc98',ton='#7a6a44',menge=.7,rau=.5); gu=K.gummi('Gs','#1b1c1b',.7); ro=K.verfall(K.oelzeug('Band','#c03a6a','#5e1430',.7,.4),.2); ms=altblech('Messing','#a88a3c',.25,.3); st=altblech('Stahl','#7a7f7c',.45,.35); ma=K.gummi('Maul','#7a3a3a',.4); boden=0.
    zm=.27
    def panzer(p0,p1,w0,h0,w1,h1,n,seg,hoch=.05): # Reihen von Hoeckern auf dem Ruecken
        for i in range(n):
            t=(i+.5)/n; c=[a+(b-a)*t for a,b in zip(p0,p1)]; w=w0+(w1-w0)*t; h=h0+(h1-h0)*t
            for j in(-2,-1,0,1,2):
                a=j*.42; q=Matrix.Rotation(a,3,'Y'); d=q@Z(0,0,1); g=.075*(1-.12*abs(j))*(w/.25)**.6; o=koerperform('Hoecker','kegel',ha,(g,g*1.25,g*(.75 if j else .95)),Z(c[0]+math.sin(a)*w*.93,c[1]+(.03 if j%2 else 0),c[2]+math.cos(a)*h*.98),q,.004,7); o['k']=seg
    o=wurst('Leib',[(0,-.62,zm+.01),(0,-.42,zm),(0,-.05,zm-.01),(0,.35,zm),(0,.62,zm)],[(.15,.12),(.23,.16),(.27,.175),(.23,.16),(.15,.125)],ha,(0,0,1),30,28,.05,14); rauh(o,.018,.045); o['k']='leib'
    b=wurst('Bauch',[(0,-.60,zm-.05),(0,-.35,zm-.06),(0,.0,zm-.07),(0,.35,zm-.06),(0,.58,zm-.03)],[(.10,.085),(.19,.12),(.225,.125),(.19,.115),(.10,.09)],hb,(0,0,1),24,22,.03,20); b['k']='leib'
    panzer((0,-.52,zm),(0,.58,zm),.21,.15,.15,.125,9,'leib')
    G={'leib':[0,0,zm],'K':[0,-.60,zm+.02],'U':[0,-.70,zm-.03],'T1':[0,.58,zm],'T2':[.03,1.00,zm-.05],'T3':[.10,1.38,zm-.10]}
    # Kopf und Oberkiefer
    o=wurst('Kopf',[(0,-.50,zm+.02),(0,-.68,zm+.045),(0,-.86,zm+.05),(0,-1.05,zm+.025),(0,-1.24,zm+.018),(0,-1.31,zm+.012)],[(.14,.105),(.165,.10),(.140,.070),(.100,.045),(.085,.038),(.045,.022)],ha,(0,0,1),30,24,.04,16,.12); rauh(o,.012,.04); o['k']='K'
    for s in(-1,1):
        o=koerperform('Augw','kugel',ha,(.075,.10,.085),Z(s*.075,-.76,zm+.125),None,seg=18); o['k']='K'; o=koerperform('Auge','kugel',K.licht('Au','#ffb52a',3),(.038,.038,.040),Z(s*.100,-.785,zm+.140),None,seg=14); o['k']='K'; o=koerperform('Pup','wuerfel',gu,(.008,.012,.034),Z(s*.1175,-.792,zm+.140),(0,0,s*.4),.002); o['k']='K'
        o=koerperform('Nase','kugel',ha,(.034,.040,.028),Z(s*.026,-1.27,zm+.045),None,seg=12); o['k']='K'
        for i in range(9): t=i/8; o=koerperform('Zahn','kegel',zn,(.017,.017,.034+.014*(i%3==1)),Z(s*(.125-.062*t**.7),-.80-.44*t,zm-.012-.008*(i%2)),(math.pi,0,0),.0005,8); o['k']='K'
        for i in range(8): t=i/7; o=koerperform('Zahn','kegel',zn,(.015,.015,.030+.014*(i%3==0)),Z(s*(.105-.050*t**.7),-.82-.42*t,zm+.005),None,.0005,8); o['k']='U'
    o=wurst('Unterkiefer',[(0,-.58,zm-.045),(0,-.78,zm-.050),(0,-1.00,zm-.042),(0,-1.20,zm-.035),(0,-1.28,zm-.032)],[(.10,.05),(.125,.045),(.092,.032),(.072,.026),(.035,.014)],ha,(0,0,1),24,20,.04,18,.15); rauh(o,.008,.04); o['k']='U'; o=wurst('Zunge',[(0,-.70,zm-.018),(0,-.95,zm-.014),(0,-1.15,zm-.014)],[(.075,.020),(.060,.014),(.035,.008)],ma,(0,0,1),12,14); o['k']='U'
    # Halsband von frueher, viel zu eng
    o=rohr('Halsb',ring(Z(0,-.555,zm+.012),.172,.140,Matrix.Rotation(math.pi/2,3,'X'),40,.003),.022,ro,True); o['k']='leib'
    for i in range(12): w=2*math.pi*i/12; o=koerperform('Niete','kugel',ms,(.024,.024,.024),Z(.190*math.cos(w),-.560,zm+.012+.160*math.sin(w)),None,seg=8); o['k']='leib'
    o=koerperform('Marke','zyl',ms,(.085,.085,.010),Z(.13,-.63,zm+.135),(1.1,0,.6),.002,20); o['k']='leib'
    # Schwanz: drei Glieder mit Kamm
    P=[(0,.55,zm),(.0,.80,zm-.02),(.03,1.00,zm-.05),(.06,1.20,zm-.08),(.10,1.38,zm-.10),(.16,1.55,zm-.13),(.24,1.70,zm-.16)]; R=[(.155,.13),(.125,.12),(.100,.105),(.075,.090),(.055,.072),(.036,.050),(.010,.016)]
    for k,(a,b) in enumerate(((0,3),(2,5),(4,7))): o=wurst('Schwanz',P[a:b],R[a:b],ha,(0,0,1),14,20,.04,18); rauh(o,.010,.04); o['k']='T%d'%(k+1)
    for i in range(17): t=i/16*6; j=min(int(t),5); f=t-j; c=[P[j][q]*(1-f)+P[j+1][q]*f for q in range(3)]; h=R[j][1]*(1-f)+R[j+1][1]*f; o=koerperform('Kamm','kegel',ha,(.020+.02*(1-i/17),.075,.085-.028*i/17),Z(c[0],c[1],c[2]+h*1.05),(-.25,0,0),.002,6); o['k']='T1' if t<2.2 else 'T2' if t<4.2 else 'T3'
    o=rohr('Reifen',ring(Z(.045,1.10,zm-.065),.145,.150,Matrix.Rotation(math.pi/2,3,'X')@Matrix.Rotation(.12,3,'Y'),40),.036,gu,True); o['k']='T2'
    # Beine
    hu={};fu={};kn={}
    for g,s,y,v in(('L0',1,-.38,-.10),('R0',-1,-.38,-.10),('L1',1,.40,.08),('R1',-1,.40,.08)):
        H=Z(s*.19,y,zm-.02); N=Z(s*.40,y+v*.4,zm+.02); F=Z(s*.45,y+v,.02); hu[g]=H; fu[g]=Z(F.x,F.y,0); kn[g]=N
        o=wurst('Bein',[tuple(H-Z(s*.05,0,0)),tuple(H.lerp(N,.5)+Z(0,0,.015)),tuple(N)],[(.095,.095),(.085,.080),(.058,.058)],ha,(0,0,1),14,18,.05,20); rauh(o,.010,.04); o['k']=g+'m'
        o=wurst('Bein',[tuple(N+Z(0,0,.02)),tuple(N.lerp(F,.5)+Z(s*.01,0,0)),tuple(F+Z(0,0,.04))],[(.060,.060),(.050,.050),(.045,.045)],ha,(0,1,0),12,16,.05,22); rauh(o,.008,.04); o['k']=g+'p'
        o=koerperform('Pfote','kugel',ha,(.14,.15,.06),F+Z(0,-.02,.02),None,seg=18); o['k']=g+'p'
        for i in range(4): a=-.8+.5*i; d=Z(math.sin(a)*.9+s*.15,-math.cos(a),0).normalized(); o=wurst('Zehe',[tuple(F+d*.04+Z(0,0,.02)),tuple(F+d*.10+Z(0,0,.022)),tuple(F+d*.15+Z(0,0,.012))],[(.022,.018),(.020,.016),(.012,.010)],ha,(0,0,1),8,10); o['k']=g+'p'; o=koerperform('Kralle','kegel',zn,(.014,.014,.040),F+d*.17+Z(0,0,.010),d.to_track_quat('Z','Y').to_matrix(),.0005,8); o['k']=g+'p'
    # Muell der Kanaele
    al=K.strang('Alge','#33401a',.8,streu=.5); fell(bpy.data.objects['Leib'],1200,.10,al,lambda c,n:n[2]>.15 and noise.noise(Vector(c)*7)>.05,(0,.1,-1.0),.0011,.3,7,'Alge')
    for i,(x,y,w) in enumerate(((.10,-.10,.5),(-.13,.20,-.7))): q=Matrix.Rotation(w,3,'Z')@Matrix.Rotation((-.35,.45)[i],3,'Y'); o=koerperform('Schild','wuerfel',altblech('Gr','#2a6a4a',.35) if i==0 else altblech('Ws','#b3ad98',.3),(.22,.10,.006),Z(x*1.1,y,zm+.185),q,.002); o['k']='leib'
    MO.marke('leib',set()); sc=bpy.context.scene; sc['hueft']={k:list(v) for k,v in hu.items()}; sc['fuss']={k:list(v) for k,v in fu.items()}; sc['knie']={k:list(v) for k,v in kn.items()}; sc['gelenk']=G; sc['kette']='K>leib U>K T1>leib T2>T1 T3>T2'
    ende('kaiman2',boden,(0,-.6,zm),(0,.05,.2),5.2,(-.7,-1,.62),(Z(0,-.8,.3),(-.55,-1,.45),2.4))
import numpy as np,math
def kaiman(u,a,f):
    from untier import dreh,ax
    z=lambda *L: L[f]; c=u.G['leib']; F={b:v['f'].copy() for b,v in u.bein.items()}; X=(1,0,0); Y=(0,1,0); W=(0,0,1); arm={}
    if a==0: t=2*math.pi*f/6; L=dreh(ax(X,.6*math.sin(t)),c,(0,0,.006*math.sin(t))); arm={'K':ax(W,4*math.sin(t))@ax(X,-3),'U':ax(X,9+4*math.sin(t)),'T1':ax(W,7*math.sin(t)),'T2':ax(W,10*math.sin(t-.7)),'T3':ax(W,14*math.sin(t-1.4))}
    elif a==1:
        t=f/10; s=math.sin(2*math.pi*t); L=dreh(ax(W,7*s)@ax(Y,2.5*math.cos(2*math.pi*t)),c,(.03*s,0,.05+.012*math.cos(4*math.pi*t)))
        for b in F:
            q=(t+(.5 if b in('L0','R1') else 0))%1; A=.20
            if q<.58: F[b][1]+=-A+2*A*q/.58
            else: r=(q-.58)/.42; F[b][1]+=A-2*A*(.5-.5*math.cos(math.pi*r)); F[b][2]+=.10*math.sin(math.pi*r)
        arm={'K':ax(W,-9*s)@ax(X,-5),'U':ax(X,7),'T1':ax(W,-13*s),'T2':ax(W,-18*math.sin(2*math.pi*t-.7)),'T3':ax(W,-22*math.sin(2*math.pi*t-1.4))}
    elif a==2:
        v=z(.05,.12,.02,-.26,-.34,-.24,-.12,-.03); m=z(12,30,42,40,6,3,8,8); k=z(-4,-14,-20,-6,4,0,-2,-2); L=dreh(ax(X,z(-2,-6,-9,-3,2,1,0,0)),c,(0,v,z(.02,.05,.08,.06,.02,.02,.01,0))); arm={'K':ax(X,k)@ax(Y,z(0,0,0,0,14,-16,10,0)),'U':ax(X,m),'T1':ax(W,z(4,12,18,-8,-16,-8,-3,0)),'T2':ax(W,z(6,16,24,-6,-24,-12,-4,0)),'T3':ax(W,z(8,18,30,0,-30,-16,-6,0))}
        for b in('L0','R0'): F[b]=F[b]+np.array([0,v*.7,.10*max(0,z(.2,.6,1,.7,.1,0,0,0))])
    elif a==3: k=z(1,.8,.35); L=dreh(ax(Y,10*k)@ax(X,-6*k),c,(.04*k,.10*k,-.03*k)); arm={'K':ax(W,22*k)@ax(X,-12*k),'U':ax(X,26*k),'T1':ax(W,-16*k),'T2':ax(W,-20*k),'T3':ax(W,-24*k)}
    else:
        k=z(.12,.35,.62,.85,1,.97,1,1); L=dreh(ax(Y,13*k)@ax(X,2*k),c,(.03*k,.03*k,-.100*k)); arm={'K':ax(W,26*k)@ax(X,9*k),'U':ax(X,16*k),'T1':ax(W,18*k)@ax(X,-3*k),'T2':ax(W,22*k)@ax(X,-4*k),'T3':ax(W,20*k)}
        for b in F: h=u.bein[b]['h']; F[b][:2]=h[:2]+(F[b][:2]-h[:2])*(1+.22*k); F[b][2]+=(.05 if b=='L0' else .01)*k
    return L,F,arm,[]

def hund_bau(name,farbe,dunkel,bauch,auge,gross=1.,laenge=.045,schnauze=1.,ohr='steh',kragen='#a8321f',kraft=5,teile=1,ohrf=None):
    """Hund aus Wuersten und Fell: Leib, Hals und Kopf, Schwanz in zwei Gliedern, vier Beine mit Gelenk"""
    from monster import wurst,stand,fell,chitin,altblech,ende,neu,lauf,rauh; import monster as MO
    from monster import K,bpy,Vector,Matrix,koerperform,rohr,ring,noise,basis; Z=lambda *a:Vector(a); q_=gross
    neu(); hf=K.textil('Haut',farbe=farbe,ton=dunkel,menge=.7,rau=.95); hb=K.textil('Bauchh',farbe=bauch,ton=dunkel,menge=.6,rau=.95); fe=K.strang('Fell',farbe,.95,grau=.08,streu=.5); fb=K.strang('Fellb',bauch,.95,grau=.05,streu=.4); gs=K.gummi('Gs','#121213',.45); st=altblech('Stahl','#7a7f7c',.45,.35); ms=altblech('Messing','#a88a3c',.25,.3); zn=K.textil('Zahn',farbe='#d0c6a8',ton='#8a7a54',menge=.5,rau=.5); ma=K.gummi('Maul','#6a2a2e',.4)
    S=lambda *p: tuple(x*q_ for x in p); R=lambda l:[(a*q_,b*q_) for a,b in l]; zm=.60*q_
    leib=wurst('Leib',[S(0,-.40,.63),S(0,-.24,.60),S(0,.02,.60),S(0,.24,.625),S(0,.40,.62)],R([(.085,.105),(.120,.165),(.112,.140),(.095,.115),(.070,.080)]),hf,(0,0,1),26,22,.05,16); leib['k']='leib'
    hals=wurst('Hals',[S(0,-.36,.66),S(0,-.46,.74),S(0,-.55,.82)],R([(.090,.105),(.075,.088),(.068,.076)]),hf,(0,0,1),14,18,.04,18); hals['k']='K'
    kopf=wurst('Kopf',[S(0,-.50,.845),S(0,-.58,.865),S(0,-.66,.845),S(0,-.66-.10*schnauze,.815),S(0,-.66-.19*schnauze,.800),S(0,-.66-.215*schnauze,.795)],R([(.050,.050),(.078,.072),(.060,.055),(.040,.034),(.032,.026),(.014,.012)]),hf,(0,0,1),24,20,.03,22); kopf['k']='K'
    na=koerperform('Nase','kugel',gs,(.036*q_,.030*q_,.028*q_),Z(*S(0,-.66-.215*schnauze,.808)),None,seg=12); na['k']='K'
    uk=wurst('Unterk',[S(0,-.60,.800),S(0,-.66-.08*schnauze,.782),S(0,-.66-.18*schnauze,.775)],R([(.040,.018),(.030,.014),(.016,.008)]),hf,(0,0,1),12,14); uk['k']='U'; zu=wurst('Zunge',[S(0,-.63,.802),S(0,-.66-.09*schnauze,.796),S(0,-.66-.17*schnauze,.790)],R([(.022,.006),(.020,.005),(.010,.004)]),ma,(0,0,1),10,12); zu['k']='U'
    for s in(-1,1):
        for i in range(5): t=i/4; o=koerperform('Zahn','kegel',zn,(.010*q_,.010*q_,(.026 if i==3 else .015)*q_),Z(*S(s*(.034-.014*t),-.68-.16*t*schnauze,.792)),(math.pi,0,0),.0004,7); o['k']='K'
        o=koerperform('Auge','kugel',K.licht('Au',auge,kraft) if kraft else K.glas('Au',auge,.05),(.040*q_,.030*q_,.040*q_),Z(*S(s*.048,-.668,.890)),None,seg=12); o['k']='K'
        if ohr=='steh': o=wurst('Ohr',[S(s*.045,-.555,.915),S(s*.060,-.545,.965),S(s*.066,-.540,1.015)],R([(.030,.012),(.024,.009),(.004,.003)]),hf,(0,1,0),10,12)
        else: o=wurst('Ohr',[S(s*.055,-.555,.915),S(s*.092,-.560,.900),S(s*.105,-.570,.835)],R([(.016,.030),(.012,.036),(.005,.016)]),hf,(0,1,0),10,12)
        o['k']='K'
    P=[S(0,.38,.64),S(0,.50,.66),S(0,.60,.63),S(0,.70,.58),S(0,.78,.55)]; r_=R([(.036,.036),(.032,.032),(.028,.028),(.022,.022),(.008,.008)])
    s1=wurst('Schwanz',P[:3],r_[:3],hf,(0,0,1),10,12); s1['k']='T1'; s2=wurst('Schwanz',P[2:],r_[2:],hf,(0,0,1),10,12); s2['k']='T2'
    hu={};fu={};kn={};po={}
    for g,s,y,v in(('L0',1,-.30,1),('R0',-1,-.30,1),('L1',1,.30,-1),('R1',-1,.30,-1)):
        H=Z(*S(s*.085,y,.55)); N=Z(*S(s*.095,y+v*(.055 if v>0 else .085),.30)); F=Z(*S(s*.095,y+(0 if v>0 else .05),0)); hu[g]=H; kn[g]=N; fu[g]=F; po[g]=[0,float(v),0]; mech=teile and g=='R1'
        if mech:
            o=rohr('Mech',[H,N],.020*q_,st); o['k']=g+'m'; o=koerperform('Gelenk','zyl',ms,(.060*q_,.060*q_,.050*q_),N,(0,math.pi/2,0),.004,18); o['k']=g+'m'; o=rohr('Mech',[N,F+Z(0,0,.03)],.015*q_,st); o['k']=g+'p'; o=koerperform('Pfote','kugel',gs,(.075*q_,.095*q_,.045*q_),F+Z(0,-.015,.022),None,seg=16); o['k']=g+'p'; continue
        a=wurst('Bein',[tuple(H+Z(0,0,.06*q_)),tuple(H.lerp(N,.5)+Z(0,-.01*v,0)),tuple(N)],R([(.062,.085),(.046,.058),(.032,.034)]),hf,(0,1,0),12,14,.04,22); a['k']=g+'m'; b=wurst('Bein',[tuple(N+Z(0,0,.012)),tuple(N.lerp(F,.5)),tuple(F+Z(0,0,.035))],R([(.030,.032),(.022,.024),(.024,.026)]),hf,(0,1,0),10,12,.03,24); b['k']=g+'p'; o=koerperform('Pfote','kugel',hf,(.066*q_,.095*q_,.048*q_),F+Z(0,-.018*q_,.022*q_),None,seg=16); o['k']=g+'p'
        fell(a,2200,laenge*.6*q_,fe,None,(0,.1,-.8),.0007,.35,6); fell(b,1200,laenge*.4*q_,fe,None,(0,.1,-.8),.0006,.35,6)
        for i in(-1,0,1): o=koerperform('Kralle','kegel',gs,(.010,.010,.022),F+Z(i*.018*q_,-.062*q_,.012),(math.pi/2,0,0),.0004,7); o['k']=g+'p'
    fell(leib,16000,laenge*q_,fe,lambda c,n:n[2]>-.35,(0,.5,-.5),.0007,.35,6); fell(leib,4000,laenge*.8*q_,fb,lambda c,n:n[2]<=-.35,(0,.4,-.5),.0007,.35,6); fell(hals,6000,laenge*1.1*q_,fe,None,(0,.4,-.6),.0007,.35,6); fell(kopf,6000,laenge*.32*q_,fe,lambda c,n:c[1]>-.80*q_,(0,.6,-.2),.0005,.3,5); fell(s1,2500,laenge*1.3*q_,fe,None,(0,.5,-.7),.0007,.35,6); fell(s2,2500,laenge*1.3*q_,fe,None,(0,.5,-.7),.0007,.35,6)
    if kragen:
        m=Z(*S(0,-.455,.735)); R_=Matrix.Rotation(-.85,3,'X'); o=rohr('Halsband',ring(m,.098*q_,.112*q_,R_,36),.014*q_,K.oelzeug('Kr',kragen,'#2a0c08',.6,.4),True); o['k']='K'; o=koerperform('Marke','zyl',ms,(.050*q_,.050*q_,.008),m+Z(0,-.09*q_,-.085*q_),(math.pi/2,0,0),.001,18); o['k']='K'
        if teile: o=koerperform('Lampe','zyl',st,(.050*q_,.050*q_,.050*q_),m+Z(.05*q_,-.10*q_,-.03*q_),(math.pi/2,0,0),.004,18); o['k']='K'; o=koerperform('Lampel','kugel',K.licht('Lp',auge,6),(.040*q_,.016*q_,.040*q_),m+Z(.05*q_,-.128*q_,-.03*q_),None,seg=14); o['k']='K'
    G={'leib':[0,0,zm],'K':list(S(0,-.37,.66)),'U':list(S(0,-.60,.815)),'T1':list(S(0,.38,.64)),'T2':list(S(0,.60,.63))}
    MO.marke('leib',set()); sc=bpy.context.scene; sc['hueft']={k:list(v) for k,v in hu.items()}; sc['fuss']={k:list(v) for k,v in fu.items()}; sc['knie']={k:list(v) for k,v in kn.items()}; sc['pol']=po; sc['gelenk']=G; sc['kette']='K>leib U>K T1>leib T2>T1'
    ende(name+'2',0.,(0,-.6*q_,.8*q_),(0,-.05,.45*q_),3.6*q_,(-.7,-1,.50),(Z(0,-.62*q_,.80*q_),(-.55,-1,.22),1.5*q_))
def jaguar_bau(name='jaguar',farbe='#c8842a',dunkel='#5a3408',bauch='#d8c8a0',auge='#ffd030',gross=1.30,laenge=.020,schnauze=.62,ohr='rund',kragen='#c83a8a',kraft=5,teile=1,ohrf=None):
    """Jaguar: schwerer Schaedel, kurze Schnauze, Rosetten im Fell, dicker Schwanz, ein Hinterbein aus Blech, Halsband mit Lampe"""
    rnd=np.random.RandomState(7); GR=rnd.rand(4000,3)*np.array([.9,2.6,1.6])+np.array([-.45,-1.3,-.1])
    def ros(c,r0=.016,r1=.042,dichte=.105):
        k=(round(c[0]/dichte),round(c[1]/dichte),round(c[2]/dichte)); bst=9.
        for i in(-1,0,1):
            for j in(-1,0,1):
                for l in(-1,0,1):
                    q=(k[0]+i,k[1]+j,k[2]+l); s=abs(hash(q))%9973/9973.; t=abs(hash((q[1],q[2],q[0],5)))%9973/9973.; d=math.sqrt((c[0]-dichte*(q[0]+.5*(s-.5)))**2+(c[1]-dichte*(q[1]+.5*(t-.5)))**2+(c[2]-dichte*(q[2]+.4*(s-t)))**2); bst=min(bst,d)
        return r0<bst<r1
    from monster import wurst,stand,fell,chitin,altblech,ende,neu,lauf,rauh; import monster as MO
    from monster import K,bpy,Vector,Matrix,koerperform,rohr,ring,noise,basis; Z=lambda *a:Vector(a); q_=gross
    neu(); hf=K.textil('Haut',farbe=farbe,ton=dunkel,menge=.7,rau=.95); hb=K.textil('Bauchh',farbe=bauch,ton=dunkel,menge=.6,rau=.95); fe=K.strang('Fell',farbe,.95,grau=.08,streu=.5); fb=K.strang('Fellb',bauch,.95,grau=.05,streu=.4); fs=K.strang('Fells','#1a1008',.95,grau=.0,streu=.2); gs=K.gummi('Gs','#121213',.45); st=altblech('Stahl','#7a7f7c',.45,.35); ms=altblech('Messing','#a88a3c',.25,.3); zn=K.textil('Zahn',farbe='#d0c6a8',ton='#8a7a54',menge=.5,rau=.5); ma=K.gummi('Maul','#6a2a2e',.4)
    S=lambda *p: tuple(x*q_ for x in p); R=lambda l:[(a*q_,b*q_) for a,b in l]; zm=.60*q_
    leib=wurst('Leib',[S(0,-.40,.63),S(0,-.24,.60),S(0,.02,.60),S(0,.24,.625),S(0,.40,.62)],R([(.105,.125),(.145,.180),(.135,.160),(.125,.140),(.090,.100)]),hf,(0,0,1),26,22,.05,16); leib['k']='leib'
    hals=wurst('Hals',[S(0,-.36,.66),S(0,-.46,.74),S(0,-.55,.82)],R([(.118,.130),(.108,.115),(.098,.100)]),hf,(0,0,1),14,18,.04,18); hals['k']='K'
    kopf=wurst('Kopf',[S(0,-.50,.845),S(0,-.58,.865),S(0,-.66,.845),S(0,-.66-.10*schnauze,.815),S(0,-.66-.19*schnauze,.800),S(0,-.66-.215*schnauze,.795)],R([(.070,.070),(.112,.096),(.092,.078),(.070,.056),(.058,.046),(.026,.022)]),hf,(0,0,1),24,20,.03,22); kopf['k']='K'
    na=koerperform('Nase','kugel',gs,(.052*q_,.034*q_,.036*q_),Z(*S(0,-.66-.215*schnauze,.808)),None,seg=12); na['k']='K'
    uk=wurst('Unterk',[S(0,-.60,.800),S(0,-.66-.08*schnauze,.782),S(0,-.66-.18*schnauze,.775)],R([(.062,.030),(.052,.026),(.030,.016)]),hf,(0,0,1),12,14); uk['k']='U'; zu=wurst('Zunge',[S(0,-.63,.802),S(0,-.66-.09*schnauze,.796),S(0,-.66-.17*schnauze,.790)],R([(.022,.006),(.020,.005),(.010,.004)]),ma,(0,0,1),10,12); zu['k']='U'
    for s in(-1,1):
        for i in range(5): t=i/4; o=koerperform('Zahn','kegel',zn,(.014*q_,.014*q_,(.050 if i==3 else .016)*q_),Z(*S(s*(.052-.020*t),-.68-.16*t*schnauze,.792)),(math.pi,0,0),.0004,7); o['k']='K'
        o=koerperform('Auge','kugel',K.licht('Au',auge,kraft) if kraft else K.glas('Au',auge,.05),(.040*q_,.030*q_,.040*q_),Z(*S(s*.060,-.672,.900)),None,seg=12); o['k']='K'
        if ohr=='steh': o=wurst('Ohr',[S(s*.045,-.555,.915),S(s*.060,-.545,.965),S(s*.066,-.540,1.015)],R([(.030,.012),(.024,.009),(.004,.003)]),hf,(0,1,0),10,12)
        elif ohr=='rund': o=koerperform('Ohr','kugel',hf,(.075*q_,.030*q_,.075*q_),Z(*S(s*.082,-.555,.950)),(0,s*.3,0),seg=16)
        else: o=wurst('Ohr',[S(s*.055,-.555,.915),S(s*.092,-.560,.900),S(s*.105,-.570,.835)],R([(.016,.030),(.012,.036),(.005,.016)]),hf,(0,1,0),10,12)
        o['k']='K'
    P=[S(0,.38,.64),S(0,.54,.60),S(0,.68,.48),S(0,.84,.38),S(0,1.00,.42)]; r_=R([(.046,.046),(.042,.042),(.038,.038),(.034,.034),(.022,.022)])
    s1=wurst('Schwanz',P[:3],r_[:3],hf,(0,0,1),10,12); s1['k']='T1'; s2=wurst('Schwanz',P[2:],r_[2:],hf,(0,0,1),10,12); s2['k']='T2'
    hu={};fu={};kn={};po={}
    for g,s,y,v in(('L0',1,-.30,1),('R0',-1,-.30,1),('L1',1,.30,-1),('R1',-1,.30,-1)):
        H=Z(*S(s*.085,y,.55)); N=Z(*S(s*.095,y+v*(.055 if v>0 else .085),.30)); F=Z(*S(s*.095,y+(0 if v>0 else .05),0)); hu[g]=H; kn[g]=N; fu[g]=F; po[g]=[0,float(v),0]; mech=teile and g=='R1'
        if mech:
            o=rohr('Mech',[H,N],.020*q_,st); o['k']=g+'m'; o=koerperform('Gelenk','zyl',ms,(.060*q_,.060*q_,.050*q_),N,(0,math.pi/2,0),.004,18); o['k']=g+'m'; o=rohr('Mech',[N,F+Z(0,0,.03)],.015*q_,st); o['k']=g+'p'; o=koerperform('Pfote','kugel',gs,(.075*q_,.095*q_,.045*q_),F+Z(0,-.015,.022),None,seg=16); o['k']=g+'p'; continue
        a=wurst('Bein',[tuple(H+Z(0,0,.06*q_)),tuple(H.lerp(N,.5)+Z(0,-.01*v,0)),tuple(N)],R([(.080,.108),(.064,.078),(.046,.048)]),hf,(0,1,0),12,14,.04,22); a['k']=g+'m'; b=wurst('Bein',[tuple(N+Z(0,0,.012)),tuple(N.lerp(F,.5)),tuple(F+Z(0,0,.035))],R([(.044,.046),(.036,.038),(.038,.040)]),hf,(0,1,0),10,12,.03,24); b['k']=g+'p'; o=koerperform('Pfote','kugel',hf,(.092*q_,.120*q_,.056*q_),F+Z(0,-.018*q_,.022*q_),None,seg=16); o['k']=g+'p'
        fell(a,4500,laenge*.8*q_,fe,lambda c,n:not ros(c,.0,.030,.085),(0,.1,-.8),.0008,.35,6); fell(a,3500,laenge*.8*q_,fs,lambda c,n:ros(c,.0,.028,.085),(0,.1,-.8),.0009,.35,6); fell(b,2500,laenge*.6*q_,fe,lambda c,n:not ros(c,.0,.018,.070),(0,.1,-.8),.0007,.35,6); fell(b,1500,laenge*.6*q_,fs,lambda c,n:ros(c,.0,.018,.070),(0,.1,-.8),.0008,.35,6)
        for i in(-1,0,1): o=koerperform('Kralle','kegel',gs,(.010,.010,.022),F+Z(i*.018*q_,-.062*q_,.012),(math.pi/2,0,0),.0004,7); o['k']=g+'p'
    fell(leib,26000,laenge*q_,fe,lambda c,n:n[2]>-.35 and not ros(c),(0,.5,-.5),.0008,.35,5); fell(leib,22000,laenge*1.05*q_,fs,lambda c,n:n[2]>-.35 and ros(c),(0,.5,-.5),.0009,.35,5); fell(leib,5000,laenge*q_,fb,lambda c,n:n[2]<=-.35,(0,.4,-.5),.0007,.35,6)
    for o,n1,n2 in((hals,9000,7000),(s1,3500,3000),(s2,3500,3000)): fell(o,n1,laenge*1.0*q_,fe,lambda c,n:not ros(c),(0,.4,-.6),.0008,.35,5); fell(o,n2,laenge*1.0*q_,fs,lambda c,n:ros(c),(0,.4,-.6),.0009,.35,5)
    fell(kopf,9000,laenge*.6*q_,fe,lambda c,n:c[1]>-.80*q_ and not ros(c,.0,.016,.050),(0,.6,-.2),.0006,.3,5); fell(kopf,5000,laenge*.6*q_,fs,lambda c,n:c[1]>-.74*q_ and ros(c,.0,.014,.050),(0,.6,-.2),.0007,.3,5)
    if kragen:
        m=Z(*S(0,-.455,.735)); R_=Matrix.Rotation(-.85,3,'X'); o=rohr('Halsband',ring(m,.098*q_,.112*q_,R_,36),.014*q_,K.oelzeug('Kr',kragen,'#2a0c08',.6,.4),True); o['k']='K'; o=koerperform('Marke','zyl',ms,(.050*q_,.050*q_,.008),m+Z(0,-.09*q_,-.085*q_),(math.pi/2,0,0),.001,18); o['k']='K'
        if teile: o=koerperform('Lampe','zyl',st,(.050*q_,.050*q_,.050*q_),m+Z(.05*q_,-.10*q_,-.03*q_),(math.pi/2,0,0),.004,18); o['k']='K'; o=koerperform('Lampel','kugel',K.licht('Lp',auge,6),(.040*q_,.016*q_,.040*q_),m+Z(.05*q_,-.128*q_,-.03*q_),None,seg=14); o['k']='K'
    G={'leib':[0,0,zm],'K':list(S(0,-.37,.66)),'U':list(S(0,-.60,.815)),'T1':list(S(0,.38,.64)),'T2':list(S(0,.68,.48))}
    MO.marke('leib',set()); sc=bpy.context.scene; sc['hueft']={k:list(v) for k,v in hu.items()}; sc['fuss']={k:list(v) for k,v in fu.items()}; sc['knie']={k:list(v) for k,v in kn.items()}; sc['pol']=po; sc['gelenk']=G; sc['kette']='K>leib U>K T1>leib T2>T1'
    ende(name+'2',0.,(0,-.6*q_,.8*q_),(0,-.05,.45*q_),3.6*q_,(-.7,-1,.50),(Z(0,-.62*q_,.80*q_),(-.55,-1,.22),1.5*q_))
def affe_bau(name='affe',farbe='#8a6a42',dunkel='#3e2c18',bauch='#b8a07a',auge='#60ffb0',gross=.92,laenge=.040,schnauze=.42,ohr='rund',kragen='#d83a5a',kraft=5,teile=1,ohrf=None):
    """Diebesaffe: runder Schaedel, nacktes Gesicht, langer Schwanz, Haende statt Pfoten, eine Stirnlampe und ein Rucksack voll Beute"""
    from monster import wurst,stand,fell,chitin,altblech,ende,neu,lauf,rauh; import monster as MO
    from monster import K,bpy,Vector,Matrix,koerperform,rohr,ring,noise,basis; Z=lambda *a:Vector(a); q_=gross
    neu(); hf=K.textil('Haut',farbe=farbe,ton=dunkel,menge=.7,rau=.95); hb=K.textil('Bauchh',farbe=bauch,ton=dunkel,menge=.6,rau=.95); fe=K.strang('Fell',farbe,.95,grau=.08,streu=.5); fb=K.strang('Fellb',bauch,.95,grau=.05,streu=.4); gs=K.gummi('Gs','#121213',.45); st=altblech('Stahl','#7a7f7c',.45,.35); ms=altblech('Messing','#a88a3c',.25,.3); zn=K.textil('Zahn',farbe='#d0c6a8',ton='#8a7a54',menge=.5,rau=.5); ma=K.gummi('Maul','#6a2a2e',.4)
    S=lambda *p: tuple(x*q_ for x in p); R=lambda l:[(a*q_,b*q_) for a,b in l]; zm=.60*q_
    leib=wurst('Leib',[S(0,-.40,.63),S(0,-.24,.60),S(0,.02,.60),S(0,.24,.625),S(0,.40,.62)],R([(.085,.105),(.120,.165),(.112,.140),(.095,.115),(.070,.080)]),hf,(0,0,1),26,22,.05,16); leib['k']='leib'
    hals=wurst('Hals',[S(0,-.36,.66),S(0,-.46,.74),S(0,-.55,.82)],R([(.090,.105),(.075,.088),(.068,.076)]),hf,(0,0,1),14,18,.04,18); hals['k']='K'
    kopf=wurst('Kopf',[S(0,-.50,.845),S(0,-.58,.865),S(0,-.66,.845),S(0,-.66-.10*schnauze,.815),S(0,-.66-.19*schnauze,.800),S(0,-.66-.215*schnauze,.795)],R([(.050,.050),(.078,.072),(.060,.055),(.040,.034),(.032,.026),(.014,.012)]),hf,(0,0,1),24,20,.03,22); kopf['k']='K'
    ge0=K.textil('Gesicht0',farbe='#8a5040',ton='#4a241c',menge=.4,rau=.6); na=koerperform('Nase','kugel',ge0,(.034*q_,.022*q_,.024*q_),Z(*S(0,-.742,.846)),None,seg=12); na['k']='K'; [koerperform('Nasl','kugel',gs,(.008*q_,.008*q_,.009*q_),Z(*S(s_*.008,-.752,.840)),None,seg=8).__setitem__('k','K') for s_ in(-1,1)]
    uk=wurst('Unterk',[S(0,-.60,.800),S(0,-.66-.08*schnauze,.782),S(0,-.66-.18*schnauze,.775)],R([(.040,.018),(.030,.014),(.016,.008)]),hf,(0,0,1),12,14); uk['k']='U'; zu=wurst('Zunge',[S(0,-.63,.802),S(0,-.66-.09*schnauze,.796),S(0,-.66-.17*schnauze,.790)],R([(.022,.006),(.020,.005),(.010,.004)]),ma,(0,0,1),10,12); zu['k']='U'
    for s in(-1,1):
        for i in range(5): t=i/4; o=koerperform('Zahn','kegel',zn,(.010*q_,.010*q_,(.026 if i==3 else .015)*q_),Z(*S(s*(.034-.014*t),-.68-.16*t*schnauze,.792)),(math.pi,0,0),.0004,7); o['k']='K'
        o=koerperform('Auge','kugel',K.licht('Au',auge,kraft) if kraft else K.glas('Au',auge,.05),(.034*q_,.022*q_,.036*q_),Z(*S(s*.036,-.716,.884)),None,seg=12); o['k']='K'
        if ohr=='steh': o=wurst('Ohr',[S(s*.045,-.555,.915),S(s*.060,-.545,.965),S(s*.066,-.540,1.015)],R([(.030,.012),(.024,.009),(.004,.003)]),hf,(0,1,0),10,12)
        else: o=wurst('Ohr',[S(s*.055,-.555,.915),S(s*.092,-.560,.900),S(s*.105,-.570,.835)],R([(.016,.030),(.012,.036),(.005,.016)]),hf,(0,1,0),10,12)
        o['k']='K'
    P=[S(0,.38,.64),S(0,.52,.72),S(0,.62,.86),S(0,.66,1.04),S(0,.56,1.18)]; r_=R([(.030,.030),(.026,.026),(.023,.023),(.020,.020),(.014,.014)])
    s1=wurst('Schwanz',P[:3],r_[:3],hf,(0,0,1),10,12); s1['k']='T1'; s2=wurst('Schwanz',P[2:],r_[2:],hf,(0,0,1),10,12); s2['k']='T2'
    hu={};fu={};kn={};po={}
    for g,s,y,v in(('L0',1,-.30,1),('R0',-1,-.30,1),('L1',1,.30,-1),('R1',-1,.30,-1)):
        H=Z(*S(s*.085,y,.55)); N=Z(*S(s*.095,y+v*(.055 if v>0 else .085),.30)); F=Z(*S(s*.095,y+(0 if v>0 else .05),0)); hu[g]=H; kn[g]=N; fu[g]=F; po[g]=[0,float(v),0]; mech=teile and g=='R1'
        if mech:
            o=rohr('Mech',[H,N],.020*q_,st); o['k']=g+'m'; o=koerperform('Gelenk','zyl',ms,(.060*q_,.060*q_,.050*q_),N,(0,math.pi/2,0),.004,18); o['k']=g+'m'; o=rohr('Mech',[N,F+Z(0,0,.03)],.015*q_,st); o['k']=g+'p'; o=koerperform('Pfote','kugel',gs,(.075*q_,.095*q_,.045*q_),F+Z(0,-.015,.022),None,seg=16); o['k']=g+'p'; continue
        a=wurst('Bein',[tuple(H+Z(0,0,.06*q_)),tuple(H.lerp(N,.5)+Z(0,-.01*v,0)),tuple(N)],R([(.062,.085),(.046,.058),(.032,.034)]),hf,(0,1,0),12,14,.04,22); a['k']=g+'m'; b=wurst('Bein',[tuple(N+Z(0,0,.012)),tuple(N.lerp(F,.5)),tuple(F+Z(0,0,.035))],R([(.030,.032),(.022,.024),(.024,.026)]),hf,(0,1,0),10,12,.03,24); b['k']=g+'p'; o=koerperform('Pfote','kugel',hf,(.066*q_,.095*q_,.048*q_),F+Z(0,-.018*q_,.022*q_),None,seg=16); o['k']=g+'p'
        fell(a,2200,laenge*.6*q_,fe,None,(0,.1,-.8),.0007,.35,6); fell(b,1200,laenge*.4*q_,fe,None,(0,.1,-.8),.0006,.35,6)
        for i in(-1,0,1): o=koerperform('Kralle','kegel',gs,(.010,.010,.022),F+Z(i*.018*q_,-.062*q_,.012),(math.pi/2,0,0),.0004,7); o['k']=g+'p'
    fell(leib,16000,laenge*q_,fe,lambda c,n:n[2]>-.35,(0,.5,-.5),.0007,.35,6); fell(leib,4000,laenge*.8*q_,fb,lambda c,n:n[2]<=-.35,(0,.4,-.5),.0007,.35,6); fell(hals,6000,laenge*1.1*q_,fe,None,(0,.4,-.6),.0007,.35,6); fell(kopf,3000,laenge*.32*q_,fe,lambda c,n:c[1]>-.62*q_,(0,.6,-.2),.0005,.3,5); fell(s1,2500,laenge*1.3*q_,fe,None,(0,.5,-.7),.0007,.35,6); fell(s2,2500,laenge*1.3*q_,fe,None,(0,.5,-.7),.0007,.35,6)
    ge=K.textil('Gesicht',farbe='#b0705a',ton='#6a3428',menge=.5,rau=.6)
    for o,k in((wurst('Schaedel',[S(0,-.475,.880),S(0,-.505,.890),S(0,-.575,.897),S(0,-.645,.893),S(0,-.690,.885)],R([(.030,.030),(.085,.080),(.112,.104),(.092,.086),(.030,.030)]),hf,(0,0,1),24,22,.03,20),'K'),(koerperform('Gesicht','kugel',ge,(.150*q_,.110*q_,.150*q_),Z(*S(0,-.665,.865)),None,seg=22),'K'),(koerperform('Schnute','kugel',ge,(.110*q_,.110*q_,.075*q_),Z(*S(0,-.700,.818)),None,seg=22),'K'),(koerperform('Braue','kugel',hf,(.170*q_,.060*q_,.040*q_),Z(*S(0,-.690,.925)),None,seg=18),'K')): o['k']=k
    fell(bpy.data.objects['Schaedel'],7000,.05*q_,fe,lambda c,n:c[1]>-.66*q_,(0,.6,.1),.0006,.4,6)
    for s in(-1,1): o=koerperform('Ohr','kugel',ge,(.030*q_,.050*q_,.070*q_),Z(*S(s*.108,-.560,.885)),None,seg=14); o['k']='K'
    m=Z(*S(0,-.60,.965)); R_=Matrix.Rotation(-.35,3,'X'); o=rohr('Stirnb',ring(m-Z(0,0,.03),.108*q_,.112*q_,R_,36),.010*q_,K.gummi('Sb','#1a1a1e',.5),True); o['k']='K'; o=koerperform('Lampe','zyl',st,(.055*q_,.055*q_,.045*q_),m+Z(0,-.115*q_,-.005),(math.pi/2,0,0),.004,18); o['k']='K'; o=koerperform('Lampel','kugel',K.licht('Lp','#fff0c0',7),(.044*q_,.016*q_,.044*q_),m+Z(0,-.140*q_,-.005),None,seg=14); o['k']='K'
    m=Z(*S(0,-.455,.735)); o=rohr('Halsband',ring(m,.105*q_,.118*q_,Matrix.Rotation(-.85,3,'X'),36),.018*q_,K.verfall(K.textil('Kr',farbe=kragen,ton='#4a0a18',menge=.6,web=90),.2),True); o['k']='K'
    rs=K.verfall(K.textil('Ruck',farbe='#2a6a8a',ton='#0e2a3a',menge=.9,web=90),.3); o=koerperform('Rucks','wuerfel',rs,(.22*q_,.30*q_,.20*q_),Z(*S(0,-.02,.815)),None,.05*q_); o['k']='leib'; rauh(o,.010,.06)
    for i,(p_,g_,mm,ar) in enumerate((((.04,-.10,.95),(.075,.075,.10),altblech('Do','#a8b0ac',.2,.25),'zyl'),((-.05,.02,.95),(.12,.02,.12),ms,'zyl'),((.05,.10,.93),(.05,.12,.05),K.oelzeug('Dg','#c83a2a','#4a0c08',.3,.4),'wuerfel'),((-.04,-.12,.93),(.06,.05,.09),K.gummi('Dh','#101014',.2),'wuerfel'))): o=koerperform('Beute',ar,mm,tuple(x*q_ for x in g_),Z(*S(*p_)),(.3*i,.4-.3*i,.5*i),.004); o['k']='leib'
    G={'leib':[0,0,zm],'K':list(S(0,-.37,.66)),'U':list(S(0,-.60,.815)),'T1':list(S(0,.38,.64)),'T2':list(S(0,.62,.86))}
    MO.marke('leib',set()); sc=bpy.context.scene; sc['hueft']={k:list(v) for k,v in hu.items()}; sc['fuss']={k:list(v) for k,v in fu.items()}; sc['knie']={k:list(v) for k,v in kn.items()}; sc['pol']=po; sc['gelenk']=G; sc['kette']='K>leib U>K T1>leib T2>T1'
    ende(name+'2',0.,(0,-.6*q_,.8*q_),(0,-.05,.45*q_),3.6*q_,(-.7,-1,.50),(Z(0,-.62*q_,.80*q_),(-.55,-1,.22),1.5*q_))
def nebelhund_bau(): hund_bau('nebelhund','#1c1c22','#0c0c10','#2a2a30','#ffd040',1.18,.060,1.1,'steh','#8a2418',6)
def hund_(u,a,f):
    from untier import dreh,ax
    z=lambda *L: L[f]; c=u.G['leib']; F={b:v['f'].copy() for b,v in u.bein.items()}; X=(1,0,0); Y=(0,1,0); W=(0,0,1); arm={}; q=c[2]/.60
    if a==0: t=2*math.pi*f/6; L=dreh(ax(X,.5*math.sin(t)),c,(0,0,.006*math.sin(t)-.004)); arm={'K':ax(W,5*math.sin(t))@ax(X,-2+2*math.cos(t)),'U':ax(X,6+4*math.sin(2*t)),'T1':ax(W,14*math.sin(2*t)),'T2':ax(W,18*math.sin(2*t-.7))}
    elif a==1:
        t=f/10; s=math.sin(2*math.pi*t); L=dreh(ax(X,2.2*math.cos(4*math.pi*t))@ax(Y,1.6*s),c,(.008*s,0,-.012+.014*math.cos(4*math.pi*t)))
        for b in F:
            p=(t+(.5 if b in('L0','R1') else 0))%1; A=.20*q
            if p<.52: F[b][1]+=-A+2*A*p/.52
            else: r=(p-.52)/.48; F[b][1]+=A-2*A*(.5-.5*math.cos(math.pi*r)); F[b][2]+=.10*q*math.sin(math.pi*r)
        arm={'K':ax(X,-4+3*math.cos(4*math.pi*t)),'U':ax(X,8),'T1':ax(W,10*s)@ax(X,-8),'T2':ax(W,14*s)}
    elif a==2:
        v=z(.06,.14,.04,-.28,-.40,-.26,-.12,-.02); h=z(-.04,-.09,-.03,.10,.06,.0,-.01,0); L=dreh(ax(X,z(6,12,2,-12,-4,3,2,0)),c,(0,v*q,h*q)); arm={'K':ax(X,z(6,10,-10,-16,8,10,4,0))@ax(Y,z(0,0,0,0,16,-18,10,0)),'U':ax(X,z(6,12,34,38,6,4,8,6)),'T1':ax(X,z(-6,-12,-20,-10,0,0,0,0)),'T2':ax(X,z(-4,-8,-14,-8,0,0,0,0))}
        for b in('L0','R0'): F[b]=F[b]+np.array([0,z(0,0,-.05,-.36,-.40,-.24,-.10,0)*q,z(0,0,.12,.20,.02,0,0,0)*q])
        for b in('L1','R1'): F[b]=F[b]+np.array([0,z(0,.0,0,-.10,-.24,-.18,-.08,0)*q,z(0,0,0,.05,.04,0,0,0)*q])
    elif a==3: k=z(1,.8,.35); L=dreh(ax(Y,14*k)@ax(X,-8*k),c,(.06*k*q,.12*k*q,-.05*k*q)); arm={'K':ax(W,28*k)@ax(X,-14*k),'U':ax(X,24*k),'T1':ax(X,26*k),'T2':ax(X,20*k)}
    else:
        k=z(.10,.30,.60,.88,1,.97,1,1); L=dreh(ax(Y,82*k),c,(.10*k*q,0,-.47*k*q)); arm={'K':ax(W,-12*k)@ax(X,10*k),'U':ax(X,12*k),'T1':ax(W,14*k),'T2':ax(W,16*k)}
        for b in F: v=u.bein[b]; H=v['h']; F[b]=(1-k)*F[b]+k*np.array([(.52+.10*(b[0]=='L'))*q,H[1]+(.10 if b[1]=='1' else -.12)*q,(.03+.10*(b[0]=='L'))*q])
    return L,F,arm,[]

def assel_bau():
    """Grabassel: sieben Rueckenplatten, Kopf mit Fuehlern, vier Schwanzplatten, viele Beine, Zettel zwischen den Klauen"""
    from monster import wurst,stand,fell,chitin,altblech,ende,neu,lauf,rauh; import monster as MO
    from monster import K,bpy,Vector,Matrix,koerperform,rohr,ring,noise,basis; Z=lambda *a:Vector(a)
    neu(); ha=chitin('Haut','#5e5a52','#24221f','#b0a890',.42,.18); hb=chitin('Rand','#8a806a','#4a4234','#c8bca0',.5,.1); un=K.textil('Unten',farbe='#4a4238',ton='#241e18',menge=.7,rau=.7); gu=K.gummi('Gs','#15151a',.4); pa=K.textil('Zettel',farbe='#d8cfae',ton='#a09468',menge=.5,web=30); kn=K.textil('Kno',farbe='#b0a484',ton='#6a5e40',menge=.8,rau=.7,web=60); au=K.licht('Au','#ffb040',4); zm=.26
    ys=[-.46,-.30,-.13,.05,.23,.40,.56]; ws=[.27,.315,.345,.355,.345,.315,.275]; hs=[.20,.235,.255,.26,.25,.225,.195]
    b=wurst('Bauch',[(0,-.58,zm-.05),(0,-.3,zm-.07),(0,.1,zm-.08),(0,.6,zm-.05)],[(.15,.08),(.23,.10),(.25,.10),(.17,.07)],un,(0,0,1),20,20,.03,18); b['k']='leib'
    def platte(y,w,h,l,seg,kipp=.16,x=0.):
        R=Matrix.Rotation(kipp,3,'X')
        o=koerperform('Platte','kugel',ha,(w*2,l,h*2),Z(x,y,zm-.045),R,seg=40); rauh(o,.010,.05); o['k']=seg
        o=rohr('Prand',[Z(x+w*.985*math.cos(t),y+l*.30-.02*abs(math.cos(t)),zm-.045+h*.965*math.sin(t)-kipp*l*.0) for t in np.linspace(.06,math.pi-.06,30)],.014,hb); o['k']=seg
        for s in(-1,1): o=koerperform('Lappen','kugel',hb,(.10,l*.95,.17),Z(x+s*w*.93,y+.03,zm-.075),(0,s*.55,s*-.15),seg=20); o['k']=seg
        for j in(-2,-1,0,1,2): t=math.pi/2+j*.42; o=koerperform('Hoecker','kegel',hb,(.035,.045,.035),Z(x+w*.93*math.cos(t),y+l*.10,zm-.045+h*.93*math.sin(t)),Matrix.Rotation(-j*.42*-1,3,'Y'),.004,8); o['k']=seg
    for y,w,h in zip(ys,ws,hs): platte(y,w,h,.30,'leib')
    G={'leib':[0,0,zm],'K':[0,-.52,zm],'U':[0,-.70,zm-.06],'T1':[0,.60,zm],'T2':[0,.80,zm-.03],'T3':[0,.93,zm-.05]}
    platte(.70,.235,.165,.24,'T1'); platte(.83,.195,.135,.20,'T2'); platte(.94,.155,.105,.18,'T3'); o=koerperform('Telson','kugel',ha,(.24,.26,.09),Z(0,1.04,zm-.07),(.12,0,0),seg=26); o['k']='T3'
    for s in(-1,1): o=rohr('Uropod',[Z(s*.08,1.02,zm-.08),Z(s*.15,1.13,zm-.09),Z(s*.17,1.24,zm-.12)],.022,hb); o['k']='T3'
    # Kopf
    o=koerperform('Kopf','kugel',ha,(.40,.30,.28),Z(0,-.60,zm-.03),(.15,0,0),seg=36); rauh(o,.010,.05); o['k']='K'
    for s in(-1,1):
        o=koerperform('Auge','kugel',gu,(.090,.080,.075),Z(s*.140,-.675,zm+.045),None,seg=18); o['k']='K'
        for i in range(5): o=koerperform('Auge','kugel',au,(.024,.024,.024),Z(s*(.150+.022*math.cos(i*1.25)),-.705,zm+.050+.022*math.sin(i*1.25)),None,seg=8); o['k']='K'
        q=[Z(*x) for x in lauf([(s*.07,-.73,zm+.02),(s*.16,-.90,zm+.12),(s*.27,-1.02,zm+.02),(s*.36,-1.14,zm-.10)],22)]; o=rohr('Fuehler',q,.013,hb); o['k']='K'
        for i in range(2,22,3): o=koerperform('Fuehlg','kugel',ha,(.036,.036,.036),q[i],None,seg=10); o['k']='K'
        o=rohr('Fuehlk',[Z(s*.03,-.74,zm+.0),Z(s*.06,-.84,zm+.04),Z(s*.10,-.90,zm-.02)],.009,hb); o['k']='K'
        o=wurst('Klaue',[(s*.08,-.70,zm-.10),(s*.11,-.79,zm-.11),(s*.05,-.86,zm-.12),(s*.01,-.87,zm-.12)],[(.035,.030),(.034,.026),(.020,.016),(.006,.006)],hb,(0,0,1),12,12); o['k']='U'
    o=koerperform('Zettel','wuerfel',pa,(.17,.004,.10),Z(.03,-.88,zm-.13),(.3,.15,.2),.001); o['k']='U'
    for i,(x,y,r) in enumerate(((.10,-.20,.4),(-.16,.12,-.5),(.05,.34,.9),(-.06,-.02,-.2))): o=koerperform('Zettel','wuerfel',pa,(.15,.10,.004),Z(x,y,zm+.215-.25*abs(x)),(.10,x*1.2,r),.001); o['k']='leib'
    o=koerperform('Finger','zyl',kn,(.022,.022,.13),Z(.20,-.05,zm+.14),(1.2,0,.6),.006,12); o['k']='leib'
    # Beine: vier bewegte, dazwischen feste
    hu={};fu={};kn_={}
    for g,s,y,v in(('L0',1,-.34,-.06),('R0',-1,-.34,-.06),('L1',1,.40,.08),('R1',-1,.40,.08)):
        H=Z(s*.20,y,zm-.10); N=Z(s*.42,y+v*.6,zm-.02); F=Z(s*.50,y+v,0); hu[g]=H; kn_[g]=N; fu[g]=F
        a=wurst('Bein',[tuple(H),tuple(H.lerp(N,.5)+Z(0,0,.02)),tuple(N)],[(.040,.040),(.034,.034),(.028,.028)],hb,(0,1,0),10,12); a['k']=g+'m'; b=wurst('Bein',[tuple(N),tuple(N.lerp(F,.5)+Z(s*.02,0,0)),tuple(F)],[(.028,.028),(.020,.020),(.006,.006)],hb,(0,1,0),10,12); b['k']=g+'p'
    for s in(-1,1):
        for i,y in enumerate((-.20,-.06,.08,.22,.54)):
            v=(y-.1)*.18; o=wurst('Beinf',[(s*.20,y,zm-.10),(s*.36,y+v*.5,zm-.05),(s*.44,y+v,zm-.10),(s*.47,y+v*1.3,.015)],[(.036,.036),(.030,.030),(.024,.024),(.006,.006)],hb,(0,1,0),14,12); o['k']='leib'
    MO.marke('leib',set()); sc=bpy.context.scene; sc['hueft']={k:list(v) for k,v in hu.items()}; sc['fuss']={k:list(v) for k,v in fu.items()}; sc['knie']={k:list(v) for k,v in kn_.items()}; sc['gelenk']=G; sc['kette']='K>leib U>K T1>leib T2>T1 T3>T2'
    ende('assel2',0.,(0,.05,.30),(0,.05,.25),3.4,(-.7,-1,.60),(Z(0,-.60,.30),(-.55,-1,.40),1.5))

def molch_bau():
    """Zisternenmolch: blass, blind, Kiemenbueschel, Ruderschwanz mit Flossensaum"""
    from monster import wurst,stand,fell,chitin,altblech,ende,neu,lauf,rauh; import monster as MO
    from monster import K,bpy,Vector,Matrix,koerperform,rohr,ring,noise,basis; Z=lambda *a:Vector(a)
    neu(); ha=K.haut_nass('Haut') if hasattr(K,'haut_nass') else K.oelzeug('Haut','#d8b8ac','#9a6a66',.55,.18); fl=K.oelzeug('Flosse','#c87a80','#7a3a44',.5,.15); ki=K.strang('Kieme','#e0405a',.6,streu=.3); zn=K.textil('Zahn',farbe='#d8d0c0',ton='#9a8a74',menge=.5,rau=.5); ma=K.gummi('Maul','#8a2a3a',.3); au=K.glas('Au','#3a1a24',.05); ms=altblech('Muenze','#c89a3c',.3,.3); al=K.strang('Alge','#33401a',.8,streu=.5); zm=.25
    o=wurst('Leib',[(0,-.58,zm+.02),(0,-.38,zm+.01),(0,-.02,zm-.01),(0,.36,zm),(0,.62,zm)],[(.15,.13),(.21,.165),(.24,.18),(.20,.155),(.13,.13)],ha,(0,0,1),30,28,.03,12); rauh(o,.008,.10); o['k']='leib'
    for i in range(9): o=koerperform('Falte','kugel',ha,(.43-.02*abs(i-4),.06,.30),Z(0,-.42+.11*i,zm+.005),None,seg=26); o['k']='leib'
    k=wurst('Kopf',[(0,-.50,zm+.03),(0,-.66,zm+.05),(0,-.86,zm+.05),(0,-1.02,zm+.03),(0,-1.10,zm+.02)],[(.14,.11),(.215,.115),(.225,.090),(.170,.062),(.080,.030)],ha,(0,0,1),28,26,.03,14); rauh(k,.008,.09); k['k']='K'
    u=wurst('Unterk',[(0,-.60,zm-.035),(0,-.84,zm-.040),(0,-1.00,zm-.030),(0,-1.07,zm-.022)],[(.16,.05),(.205,.045),(.155,.034),(.07,.018)],ha,(0,0,1),22,22,.02,16); u['k']='U'; z=wurst('Zunge',[(0,-.66,zm+.0),(0,-.86,zm+.004),(0,-1.0,zm+.004)],[(.10,.016),(.12,.014),(.06,.008)],ma,(0,0,1),12,14); z['k']='U'
    for s in(-1,1):
        o=koerperform('Auge','kugel',au,(.030,.030,.022),Z(s*.13,-.90,zm+.125),None,seg=12); o['k']='K'
        for i in range(11): t=i/10; o=koerperform('Zahn','kegel',zn,(.010,.010,.022),Z(s*(.205-.13*t**1.6),-.80-.26*t,zm+.0),(math.pi,0,0),.0004,7); o['k']='K'
        for i in range(3): # Kiemen
            a=.35+.45*i; q=[Z(s*.17,-.60+.03*i,zm+.10),Z(s*(.17+.13*math.cos(a)),-.55+.06*i,zm+.12+.13*math.sin(a)),Z(s*(.17+.26*math.cos(a)),-.46+.07*i,zm+.12+.25*math.sin(a))]; o=rohr('Kiemenst',[Z(*x) for x in lauf(q,14)],.020,fl); o['k']='K'; bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active=o; bpy.ops.object.convert(target='MESH'); o=bpy.context.object; o['k']='K'; fell(o,1400,.085,ki,None,(s*.3,.35,.1),.0014,.3,7,'Kieme')
    P=[(0,.52,zm),(0,.80,zm-.01),(.02,1.02,zm-.03),(.05,1.24,zm-.05),(.10,1.44,zm-.08),(.17,1.60,zm-.11),(.25,1.74,zm-.14)]; R=[(.14,.135),(.105,.125),(.080,.110),(.058,.095),(.040,.078),(.024,.055),(.006,.014)]
    for j,(a,b) in enumerate(((0,3),(2,5),(4,7))): o=wurst('Schwanz',P[a:b],R[a:b],ha,(0,0,1),14,20,.02,16); o['k']='T%d'%(j+1); o=wurst('Saum',[(x,y,z_+.055) for x,y,z_ in P[a:b]],[(.008,h*1.55) for w,h in R[a:b]],fl,(0,0,1),14,14); o['k']='T%d'%(j+1)
    for i,(x,y) in enumerate(((.08,-.2),(-.10,.05),(.04,.25),(-.05,-.35),(.12,.1))): o=koerperform('Muenze','zyl',ms,(.055,.055,.007),Z(x,y,zm+.178-.35*x*x),(.1,x*1.5,0),.001,18); o['k']='leib'
    fell(bpy.data.objects['Leib'],500,.09,al,lambda c,n:n[2]>.2 and noise.noise(Vector(c)*7)>.12,(0,.1,-1.0),.0011,.3,7,'Alge')
    G={'leib':[0,0,zm],'K':[0,-.56,zm+.02],'U':[0,-.62,zm-.02],'T1':[0,.58,zm],'T2':[.02,1.02,zm-.03],'T3':[.10,1.44,zm-.08]}; hu={};fu={};kn={}
    for g,s,y,v in(('L0',1,-.38,-.10),('R0',-1,-.38,-.10),('L1',1,.40,.08),('R1',-1,.40,.08)):
        H=Z(s*.17,y,zm-.02); N=Z(s*.36,y+v*.4,zm+.02); F=Z(s*.43,y+v,.02); hu[g]=H; fu[g]=Z(F.x,F.y,0); kn[g]=N
        o=wurst('Bein',[tuple(H-Z(s*.05,0,0)),tuple(H.lerp(N,.5)+Z(0,0,.015)),tuple(N)],[(.075,.075),(.062,.060),(.046,.046)],ha,(0,0,1),14,18,.03,18); o['k']=g+'m'; o=wurst('Bein',[tuple(N+Z(0,0,.02)),tuple(N.lerp(F,.5)),tuple(F+Z(0,0,.03))],[(.046,.046),(.038,.038),(.034,.034)],ha,(0,1,0),12,16,.03,20); o['k']=g+'p'; o=koerperform('Pfote','kugel',ha,(.10,.11,.045),F+Z(0,-.02,.015),None,seg=16); o['k']=g+'p'
        for i in range(4): a=-.8+.5*i; d=Z(math.sin(a)*.9+s*.15,-math.cos(a),0).normalized(); o=wurst('Zehe',[tuple(F+d*.03+Z(0,0,.015)),tuple(F+d*.09+Z(0,0,.016)),tuple(F+d*.15+Z(0,0,.010))],[(.018,.015),(.014,.012),(.010,.009)],ha,(0,0,1),8,10); o['k']=g+'p'
    MO.marke('leib',set()); sc=bpy.context.scene; sc['hueft']={k_:list(v) for k_,v in hu.items()}; sc['fuss']={k_:list(v) for k_,v in fu.items()}; sc['knie']={k_:list(v) for k_,v in kn.items()}; sc['gelenk']=G; sc['kette']='K>leib U>K T1>leib T2>T1 T3>T2'
    ende('molch2',0.,(0,-.6,zm),(0,.05,.2),5.0,(-.7,-1,.62),(Z(0,-.8,.3),(-.55,-1,.45),2.2))

def skorpion_bau():
    """Grabskorpion: Ruecken wie ein Skarabaeus emailliert, Scheren, Schwanz mit gluehendem Stachel"""
    from monster import wurst,stand,fell,chitin,altblech,ende,neu,lauf,rauh; import monster as MO
    from monster import K,bpy,Vector,Matrix,koerperform,rohr,ring,noise,basis; Z=lambda *a:Vector(a)
    neu(); ha=chitin('Haut','#2a2420','#0e0c0a','#8a6a3a',.34,.16); hb=chitin('Rand','#6a4a22','#2e1e0c','#c8a060',.45,.1); em=K.oelzeug('Email','#12606a','#062a30',.15,.18); go=altblech('Go','#c8982c',.15,.28); gu=K.gummi('Gs','#0e0e10',.25); gl=K.licht('Gl','#7affa0',5); gx=K.licht('Gx','#7affa0',2.2); zm=.24
    b=wurst('Leib',[(0,-.62,zm),(0,-.46,zm+.02),(0,-.1,zm+.03),(0,.25,zm+.02),(0,.48,zm)],[(.13,.07),(.21,.11),(.25,.13),(.22,.12),(.11,.075)],ha,(0,0,1),28,28,.03,16); rauh(b,.008,.06); b['k']='leib'
    for i in range(7):
        y=-.36+.125*i; w=.255-.014*abs(i-2.4)**1.5; o=koerperform('Platte','kugel',em if i%2==0 else ha,(w*2,.17,.26),Z(0,y,zm+.035),(.10,0,0),seg=36); o['k']='leib'; o=rohr('Prand',[Z(w*math.cos(t),y+.055,zm+.035+.128*math.sin(t)) for t in np.linspace(.1,math.pi-.1,26)],.010,go if i%2==0 else hb); o['k']='leib'
    o=koerperform('Kopfs','kugel',ha,(.42,.32,.22),Z(0,-.55,zm+.03),(.12,0,0),seg=34); o['k']='leib'
    for s in(-1,1):
        o=koerperform('Auge','kugel',gl,(.040,.040,.036),Z(s*.045,-.62,zm+.140),None,seg=14); o['k']='leib'
        for i in range(3): o=koerperform('Auge','kugel',gl,(.020,.020,.020),Z(s*(.15+.018*i),-.66+.03*i,zm+.075),None,seg=10); o['k']='leib'
        o=wurst('Klaue',[(s*.05,-.68,zm-.01),(s*.06,-.77,zm-.02),(s*.02,-.83,zm-.04)],[(.040,.036),(.034,.028),(.006,.006)],hb,(0,0,1),12,12); o['k']='U'
        # Scheren
        o=wurst('Arm',[(s*.15,-.58,zm),(s*.34,-.70,zm+.06),(s*.46,-.84,zm+.05)],[(.055,.055),(.060,.058),(.050,.050)],ha,(0,0,1),18,16,.03,18); o['k']='K'; o=wurst('Arm',[(s*.46,-.82,zm+.05),(s*.47,-.94,zm+.04),(s*.41,-1.06,zm+.03)],[(.050,.050),(.066,.062),(.050,.048)],ha,(0,0,1),16,16,.03,18); o['k']='K'
        o=koerperform('Schere','kugel',ha,(.20,.34,.17),Z(s*.38,-1.19,zm+.03),(0,0,s*.18),seg=28); rauh(o,.008,.07); o['k']='K'; o=wurst('Finger',[(s*.42,-1.28,zm+.03),(s*.44,-1.42,zm+.03),(s*.36,-1.56,zm+.02),(s*.30,-1.60,zm+.02)],[(.058,.052),(.044,.040),(.022,.020),(.005,.005)],hb,(0,0,1),18,14); o['k']='K'; o=wurst('Finger',[(s*.31,-1.27,zm+.03),(s*.26,-1.40,zm+.03),(s*.27,-1.53,zm+.02),(s*.29,-1.585,zm+.02)],[(.046,.044),(.034,.032),(.018,.018),(.004,.004)],hb,(0,0,1),18,14); o['k']='K'
        o=rohr('Scherr',ring(Z(s*.40,-1.10,zm+.03),.085,.075,Matrix.Rotation(math.pi/2,3,'X'),28),.010,go,True); o['k']='K'
        for i in range(5): o=koerperform('Dorn','kegel',hb,(.022,.022,.040),Z(s*(.315-.008*i),-1.29-.055*i,zm+.03),(0,s*math.pi/2,0),.001,7); o['k']='K'
    # Schwanz ueber dem Ruecken
    P=[(0,.46,.24),(0,.68,.29),(0,.87,.43),(0,.98,.64),(0,.97,.88),(0,.84,1.08),(0,.63,1.19)]; S=['T1','T1','T2','T2','T3','T3']
    for i in range(6):
        a,c=Z(*P[i]),Z(*P[i+1]); d=(c-a); r=.098-.006*i; o=koerperform('Glied','kugel',ha if i%2 else em,(r*2,r*2,d.length*1.10),a.lerp(c,.5),d.to_track_quat('Z','Y').to_matrix(),seg=28); rauh(o,.006,.05); o['k']=S[i]; o=rohr('Gliedr',ring(a.lerp(c,.86),r*.92,r*.92,d.to_track_quat('Z','Y').to_matrix(),26),.014,go if i%2==0 else hb,True); o['k']=S[i]
        for s in(-1,1): o=koerperform('Dorn','kegel',hb,(.026,.026,.05),a.lerp(c,.8)+Z(s*r*.7,0,0)+d.cross(Z(1,0,0)).normalized()*-.05,None,.001,7); o['k']=S[i]
    o=koerperform('Blase','kugel',gx,(.17,.21,.17),Z(0,.51,1.19),(.2,0,0),seg=26); o['k']='T3'; o=wurst('Stachel',[(0,.44,1.18),(0,.33,1.17),(0,.25,1.09),(0,.225,1.0)],[(.055,.055),(.038,.038),(.020,.020),(.003,.003)],gu,(1,0,0),18,14); o['k']='T3'
    for i in range(4): w=i*1.571; o=rohr('Blaser',[Z(.085*math.cos(w),.60,1.19+.085*math.sin(w)),Z(.095*math.cos(w),.51,1.19+.095*math.sin(w)),Z(.05*math.cos(w),.42,1.18+.05*math.sin(w))],.008,go); o['k']='T3'
    G={'leib':[0,0,zm],'K':[0,-.56,zm+.02],'U':[0,-.68,zm-.01],'T1':[0,.46,.24],'T2':[0,.87,.43],'T3':[0,.97,.88]}
    hu={};fu={};kn_={}
    for g,s,y,v in(('L0',1,-.34,-.18),('R0',-1,-.34,-.18),('L1',1,.34,.22),('R1',-1,.34,.22)):
        H=Z(s*.19,y,zm-.02); N=Z(s*.48,y+v*.6,zm+.15); F=Z(s*.68,y+v,0); hu[g]=H; kn_[g]=N; fu[g]=F
        a=wurst('Bein',[tuple(H),tuple(H.lerp(N,.5)+Z(0,0,.02)),tuple(N)],[(.042,.050),(.038,.046),(.028,.030)],ha,(0,1,0),12,12); a['k']=g+'m'; b=wurst('Bein',[tuple(N),tuple(N.lerp(F,.5)+Z(s*.03,0,.02)),tuple(F)],[(.028,.030),(.020,.020),(.005,.005)],hb,(0,1,0),12,12); b['k']=g+'p'
    for s in(-1,1):
        for y,v in((-.12,-.05),(.11,.07)): o=wurst('Beinf',[(s*.20,y,zm-.02),(s*.36,y+v*.5,zm+.11),(s*.50,y+v,zm+.14),(s*.62,y+v*1.4,zm-.02),(s*.70,y+v*1.6,.012)],[(.044,.050),(.038,.044),(.028,.030),(.020,.020),(.005,.005)],ha,(0,1,0),18,12); o['k']='leib'
    MO.marke('leib',set()); sc=bpy.context.scene; sc['hueft']={k:list(v) for k,v in hu.items()}; sc['fuss']={k:list(v) for k,v in fu.items()}; sc['knie']={k:list(v) for k,v in kn_.items()}; sc['gelenk']=G; sc['kette']='K>leib U>K T1>leib T2>T1 T3>T2'
    ende('skorpion2',0.,(0,-.2,.40),(0,-.1,.45),4.2,(-.7,-1,.60),(Z(0,-.60,.45),(-.55,-1,.45),1.9))
def skorp(u,a,f):
    from untier import ax
    L,F,arm,x=kaiman(u,a,f); X=(1,0,0); W=(0,0,1); z=lambda *q:q[f]
    if a==0: t=2*math.pi*f/6; T=[ax(X,3*math.sin(t-.5*i))@ax(W,3*math.sin(t+i)) for i in range(3)]
    elif a==1: t=2*math.pi*f/10; T=[ax(X,3*math.cos(2*t-.6*i)-2)@ax(W,-5*math.sin(t-.5*i)) for i in range(3)]
    elif a==2: T=[ax(X,z(-8,-16,-20,14,26,20,8,0)),ax(X,z(-8,-14,-18,22,40,28,10,0)),ax(X,z(-6,-12,-14,20,46,30,10,0))]; arm['K']=ax(X,z(-2,-6,-8,-4,2,2,0,0))
    elif a==3: k=z(1,.8,.35); T=[ax(X,-14*k)@ax(W,10*k),ax(X,-16*k),ax(X,-10*k)]
    else: k=z(.12,.35,.62,.85,1,.97,1,1); T=[ax(X,-34*k)@ax(W,20*k),ax(X,-46*k),ax(X,-40*k)]
    for i in range(3): arm['T%d'%(i+1)]=T[i]
    return L,F,arm,x

def goldfalke_bau():
    """Goldfalke: verwilderter Jagdfalke aus vergoldetem Blech, Schwingen wie ueber Beute gebreitet, Haube im Nacken, Schmuck in den Krallen"""
    from monster import wurst,stand,fell,chitin,altblech,ende,neu,lauf,rauh; import monster as MO
    from monster import K,bpy,Vector,Matrix,koerperform,rohr,ring,noise,basis; Z=lambda *a:Vector(a)
    neu(); go=altblech('Go','#c8942c',.22,.24); gh=altblech('Goh','#e0b850',.10,.20); gd=altblech('God','#7a4e1a',.45,.4); st=altblech('St','#6a6c6e',.35,.35); le=K.oelzeug('Le','#8a2018','#3a0a06',.5,.4); au=K.licht('Au','#ff9a20',6); sw=K.gummi('Sw','#101012',.25); tk=K.licht('Tk','#40e0ff',3); hf=K.textil('Riem',farbe='#4a2c18',ton='#20100a',menge=.6,rau=.7,web=90)
    # Rumpf schraeg nach vorn: Achse von Schwanz (hinten unten) zu Brust (vorn oben)
    b=wurst('Leib',[(0,.34,.62),(0,.18,.70),(0,-.02,.80),(0,-.18,.90),(0,-.25,1.00)],[(.10,.09),(.17,.16),(.215,.205),(.185,.175),(.10,.10)],gd,(1,0,0),26,28,.02,16); b['k']='leib'
    ax_=(Z(0,-.25,1.0)-Z(0,.34,.62)).normalized()
    def schuppe(name,ort,dr,gr,m,g): o=koerperform(name,'kugel',m,gr,ort,dr,seg=12); o['k']=g; return o
    for r in range(8):
        t=r/7; c=Z(0,.30,.645).lerp(Z(0,-.23,.965),t); R_=.10+.125*math.sin(math.pi*(.18+.72*t)); n=11+int(6*math.sin(math.pi*t))
        for i in range(n):
            w=2*math.pi*(i+.5*(r%2))/n; u=Z(1,0,0); v=ax_.cross(u); d=u*math.cos(w)+v*math.sin(w); q=c+d*R_*.97; Q=Matrix((d.cross(ax_).normalized(),ax_,d)).transposed(); schuppe('Schuppe',q,Q@Matrix.Rotation(.22,3,'X'),(.105,.15,.024),(go,gh,go,gd)[(i*3+r)%4],'leib')
    # Kopf
    o=wurst('Hals',[(0,-.20,.98),(0,-.27,1.08),(0,-.31,1.16)],[(.11,.11),(.092,.092),(.088,.088)],gd,(1,0,0),14,20,.02,16); o['k']='K'; o=koerperform('Kopf','kugel',go,(.21,.25,.20),Z(0,-.35,1.21),(.1,0,0),seg=30); o['k']='K'
    for r in range(3):
        for i in range(12): w=2*math.pi*(i+.5*(r%2))/12; q=Z(.098*math.cos(w),-.265-.030*r+.02*math.sin(w),1.05+.05*r+.05*math.sin(w)*0)+Z(0,.092*math.sin(w),0); schuppe('Schuppe',q,Matrix.Rotation(w-math.pi/2,3,'Z')@Matrix.Rotation(-1.45,3,'X'),(.055,.085,.018),(go,gh,gd)[(i+r)%3],'K')
    for s in(-1,1):
        o=koerperform('Braue','wuerfel',gh,(.022,.13,.030),Z(s*.078,-.395,1.262),(.28,s*.35,s*.25),.008); o['k']='K'; o=koerperform('Augr','zyl',sw,(.070,.070,.03),Z(s*.090,-.392,1.222),(0,math.pi/2,s*-.25),.006,20); o['k']='K'; o=koerperform('Auge','kugel',au,(.030,.046,.046),Z(s*.102,-.396,1.222),(0,0,s*-.25),seg=16); o['k']='K'; o=wurst('Bartstr',[(s*.092,-.40,1.18),(s*.085,-.405,1.13),(s*.070,-.395,1.09)],[(.020,.012),(.016,.010),(.004,.004)],sw,(0,1,0),8,8); o['k']='K'
    o=wurst('Schnabel',[(0,-.44,1.225),(0,-.51,1.222),(0,-.555,1.195),(0,-.567,1.150)],[(.050,.044),(.036,.036),(.020,.022),(.003,.003)],sw,(1,0,0),18,16); o['k']='K'; o=koerperform('Wachsh','kugel',gh,(.075,.06,.065),Z(0,-.452,1.232),None,seg=16); o['k']='K'
    o=wurst('Schnabu',[(0,-.43,1.180),(0,-.49,1.168),(0,-.525,1.160)],[(.036,.016),(.024,.012),(.006,.005)],sw,(1,0,0),12,12); o['k']='U'
    # Haube, in den Nacken geschoben, mit Federbusch
    o=koerperform('Haube','kugel',le,(.19,.17,.19),Z(0,-.245,1.275),(.75,0,0),seg=24); o['k']='K'; o=rohr('Haubr',ring(Z(0,-.275,1.285),.095,.095,Matrix.Rotation(2.0,3,'X'),30),.009,gh,True); o['k']='K'
    for i in range(6): w=-.6+.24*i; o=rohr('Busch',[Z(0,-.215,1.36),Z(.05*math.sin(w*2),-.17,1.44),Z(.12*math.sin(w*2),-.09+.02*abs(w),1.47)],.010,(le,tk)[i%2]); o['k']='K'
    # Schwingen: drei Reihen Federbleche, Gelenk Schulter und Handgelenk
    G={'leib':[0,0,.80],'K':[0,-.22,1.02],'U':[0,-.43,1.185],'T1':[0,.32,.63]}
    for s,F1,F2 in((1,'FL1','FL2'),(-1,'FR1','FR2')):
        S=Z(s*.17,-.12,.98); W_=Z(s*.62,-.20,1.26); E=Z(s*1.02,.10,1.00); G[F1]=list(S); G[F2]=list(W_)
        o=wurst('Arm',[tuple(S),tuple(S.lerp(W_,.5)+Z(0,-.03,.04)),tuple(W_)],[(.062,.062),(.048,.048),(.038,.038)],gd,(0,0,1),16,16); o['k']=F1; o=wurst('Hand',[tuple(W_),tuple(W_.lerp(E,.5)+Z(0,-.05,.05)),tuple(E)],[(.040,.040),(.030,.030),(.008,.008)],gd,(0,0,1),16,14); o['k']=F2; o=koerperform('Gelenk','zyl',st,(.10,.10,.07),W_,(math.pi/2,0,0),.01,20); o['k']=F1; o=koerperform('Gelenkl','zyl',tk,(.04,.04,.09),W_,(math.pi/2,0,0),.004,14); o['k']=F1
        def feder(a,ri,l,br,m,g,dick=.008):
            q=ri.normalized(); n=Z(s*.10,-.9,.35); n=(n-q*n.dot(q)).normalized(); x=n.cross(q); R=Matrix((x,q,n)).transposed(); o=koerperform('Feder','kugel',m,(br,l,dick*2),a+q*l*.48,R@Matrix.Rotation(.06,3,'X'),seg=14); o['k']=g; o=koerperform('Kiel','zyl',gd,(.008,.008,l*.9),a+q*l*.46+n*-.008,R@Matrix.Rotation(math.pi/2,3,'X'),.001,6); o['k']=g
        for i in range(9): # Armschwingen
            t=i/8; a=S.lerp(W_,t)+Z(0,.01,0); feder(a,Z(s*(.12+.35*t),.62,-.86+.10*t),.52+.10*t,.115,(go,gh)[i%2],F1); feder(a+Z(0,-.012,.012),Z(s*(.12+.35*t),.62,-.80),.30,.10,(gh,gd,go)[i%3],F1); feder(a+Z(0,-.022,.020),Z(s*(.10+.3*t),.55,-.75),.16,.085,(go,gh)[(i+1)%2],F1)
        for i in range(10): # Handschwingen
            t=i/9; a=W_.lerp(E,t*.92)+Z(0,-.05*math.sin(math.pi*t),.05*math.sin(math.pi*t)); ri=Z(s*(.45+.75*t),.62-.12*t,-.86+.45*t); feder(a,ri,.60-.10*abs(t-.6),.085-.02*t,(go,gh)[i%2] if i%4 else gd,F2); feder(a+Z(0,-.012,.010),ri,.26,.07,(gh,go)[i%2],F2)
    # Schwanz
    for i in range(9): t=(i-4)/4; q=Z(.42*t,.90,-.42).normalized(); a=Z(.06*t,.30,.645); n=Z(0,.42,.90); n=(n-q*n.dot(q)).normalized(); x=n.cross(q)*-1; R=Matrix((x,q,n)).transposed(); o=koerperform('Feder','kugel',(go,gd,gh)[i%3],(.085,.52,.016),a+q*.27+n*.004*abs(i-4),R,seg=14); o['k']='T1'
    # Beine: Schenkelbefiederung, Fang, Krallen, Geschueh
    hu={};fu={};kn={}
    for g,s in(('L0',1),('R0',-1)):
        H=Z(s*.115,.06,.70); N=Z(s*.150,.20,.36); F=Z(s*.165,-.02,.045); hu[g]=H; fu[g]=Z(F.x,F.y,0); kn[g]=N
        o=wurst('Schenkel',[tuple(H+Z(0,-.02,.06)),tuple(H.lerp(N,.45)),tuple(N)],[(.095,.105),(.075,.085),(.038,.040)],go,(1,0,0),16,18,.02,18); o['k']=g+'m'
        for r in range(3):
            for i in range(9): w=2*math.pi*(i+.5*(r%2))/9; c_=H.lerp(N,.15+.25*r); q=c_+Z(math.cos(w)*(.088-.018*r),math.sin(w)*(.092-.018*r),0); schuppe('Schuppe',q,Matrix.Rotation(w-math.pi/2,3,'Z')@Matrix.Rotation(-1.35,3,'X'),(.055,.12,.014),(gh,go,gd)[(i+r)%3],g+'m')
        o=wurst('Lauf',[tuple(N),tuple(N.lerp(F,.5)),tuple(F)],[(.036,.036),(.028,.028),(.034,.034)],st,(1,0,0),12,14); o['k']=g+'p'; o=rohr('Schuhr',ring(N.lerp(F,.62),.040,.040,(F-N).to_track_quat('Z','Y').to_matrix(),20),.012,hf,True); o['k']=g+'p'; o=rohr('Riemen',[Z(*x) for x in lauf([N.lerp(F,.62)+Z(s*.03,.02,0),N.lerp(F,.7)+Z(s*.12,.12,-.08),Z(s*.22,.28,.02)],16)],.007,hf); o['k']=g+'p'
        for w,l in((-.55,.20),(0,.24),(.55,.20),(math.pi,.13)):
            d=Z(math.sin(w)*1.0,-math.cos(w),0); q=[F+Z(0,0,.0),F+d*l*.45+Z(0,0,.012),F+d*l*.85+Z(0,0,-.012),F+d*l+Z(0,0,-.020)]; o=wurst('Zeh',[tuple(x) for x in q],[(.028,.026),(.024,.024),(.020,.020),(.014,.014)],st,(0,0,1),12,12); o['k']=g+'p'; o=wurst('Kralle',[tuple(q[3]+Z(0,0,.012)),tuple(q[3]+d*.045+Z(0,0,.022)),tuple(q[3]+d*.080+Z(0,0,-.020))],[(.016,.016),(.012,.012),(.002,.002)],sw,(0,0,1),10,10); o['k']=g+'p'
        if s>0: o=rohr('Kettchen',[Z(*x) for x in lauf([F+Z(.05,-.12,.01),F+Z(.12,-.22,-.025),F+Z(.05,-.32,-.03),F+Z(-.05,-.26,-.03),F+Z(-.02,-.14,-.01)],24)],.007,gh); o['k']=g+'p'; o=koerperform('Anh','kugel',tk,(.035,.012,.045),F+Z(.05,-.33,-.022),None,seg=12); o['k']=g+'p'
        else: o=rohr('Fussring',ring(N.lerp(F,.85),.042,.042,(F-N).to_track_quat('Z','Y').to_matrix(),20),.014,K.licht('Ri','#ff40a0',2.5),True); o['k']=g+'p'
    MO.marke('leib',set()); sc=bpy.context.scene; sc['hueft']={k:list(v) for k,v in hu.items()}; sc['fuss']={k:list(v) for k,v in fu.items()}; sc['knie']={k:list(v) for k,v in kn.items()}; sc['gelenk']=G; sc['kette']='K>leib U>K T1>leib FL1>leib FL2>FL1 FR1>leib FR2>FR1'
    ende('goldfalke2',0.,(0,-.1,.75),(0,.05,.72),4.4,(-.7,-1,.42),(Z(0,-.36,1.16),(-.60,-1,.22),1.7))
def falke_(u,a,f):
    from untier import dreh,ax
    z=lambda *q:q[f]; c=u.G['leib']; F={b:v['f'].copy() for b,v in u.bein.items()}; X=(1,0,0); Y=(0,1,0); W=(0,0,1)
    def fl(o,h,v=0): return {'FL1':ax(Y,-o)@ax(X,v),'FR1':ax(Y,o)@ax(X,v),'FL2':ax(Y,-h),'FR2':ax(Y,h)}
    if a==0: t=2*math.pi*f/6; L=dreh(ax(X,1.2*math.sin(t)),c,(0,0,.006*math.sin(t))); arm={'K':ax(W,z(0,14,22,8,-14,-10))@ax(Y,z(0,6,10,2,-8,-4)),'U':ax(X,z(0,0,8,10,2,0)),'T1':ax(X,3*math.sin(t)),**fl(-22+3*math.sin(t),-34+4*math.sin(t-.6),4)}
    elif a==1:
        t=f/10; s=math.sin(2*math.pi*t); L=dreh(ax(X,7)@ax(Y,4*s),c,(.02*s,0,-.02+.03*abs(s)))
        for b in F:
            q=(t+(.5 if b[0]=='L' else 0))%1; A=.24
            if q<.55: F[b][1]+=-A+2*A*q/.55
            else: r=(q-.55)/.45; F[b][1]+=A-2*A*(.5-.5*math.cos(math.pi*r)); F[b][2]+=.17*math.sin(math.pi*r)
        arm={'K':ax(X,-8+7*math.cos(4*math.pi*t)),'U':ax(X,3),'T1':ax(W,6*s),**fl(-10+8*math.cos(4*math.pi*t),-22+9*math.cos(4*math.pi*t-.8),6)}
    elif a==2:
        h=z(.02,.10,.20,.12,.0,0,0,0); v=z(.05,.10,.06,-.16,-.26,-.22,-.12,-.03); L=dreh(ax(X,z(-8,-20,-26,6,24,20,8,0)),c,(0,v,h)); o=z(10,34,46,20,-26,-34,-26,-20); arm={'K':ax(X,z(-6,-14,-18,10,30,26,8,0)),'U':ax(X,z(10,26,34,20,2,2,4,0)),'T1':ax(X,z(6,14,18,0,-14,-12,-4,0)),**fl(o,o*.7-8,z(0,-8,-12,8,22,16,6,2))}
        for b in F: F[b][2]+=h*.9; F[b][1]+=v*.5
    elif a==3: k=z(1,.8,.35); L=dreh(ax(X,-14*k)@ax(Y,8*k),c,(.02*k,.12*k,-.03*k)); arm={'K':ax(W,24*k)@ax(X,-12*k),'U':ax(X,28*k),'T1':ax(X,8*k),**fl(18*k-18*(1-k),10*k-26*(1-k),-6*k)}
    else:
        k=z(.12,.35,.62,.85,1,.97,1,1); L=dreh(ax(Y,62*k)@ax(X,10*k),c,(.16*k,.04*k,-.50*k)); arm={'K':ax(W,30*k)@ax(X,20*k),'U':ax(X,22*k),'T1':ax(X,-8*k),'FL1':ax(Y,-10*k),'FL2':ax(Y,24*k),'FR1':ax(Y,-46*k)@ax(X,10*k),'FR2':ax(Y,-30*k)}
        for b in F: F[b]=F[b]+np.array([(-.30 if b[0]=='R' else -.18)*k,-.10*k,(.26 if b[0]=='L' else .06)*k])
    return L,F,arm,[]
def grille_bau():
    """Kampfgrille: Sattel, runder Kopf mit Glutaugen, lange Fuehler, gefaltete Singfluegel mit Adern, Sprungbeine hoeher als der Ruecken, eines aus Blech; auf dem Ruecken eine alte Arenanummer und ein Akku"""
    from monster import wurst,stand,fell,chitin,altblech,ende,neu,lauf,rauh; import monster as MO
    from monster import K,bpy,Vector,Matrix,koerperform,rohr,ring,noise,basis; Z=lambda *a:Vector(a)
    neu(); ha=chitin('Haut','#3a2416','#120a06','#a8743a',.18,.12); hb=chitin('Rand','#8a5a2a','#3a2410','#d8a860',.22,.1); fl=chitin('Fluegel','#6a4a20','#2a1a0a','#d0a050',.16,.1); un=K.textil('Unten',farbe='#7a5a34',ton='#3a2814',menge=.6,rau=.6); gu=K.gummi('Gs','#0c0c10',.15); au=K.licht('Au','#60ff90',4); st=altblech('Stahl','#7a7f7c',.45,.35); ms=altblech('Messing','#c8982c',.2,.25); ro=K.oelzeug('Lack','#a81c18','#3a0808',.4,.3); zm=.36
    b=wurst('Leib',[(0,-.46,zm+.02),(0,-.28,zm+.03),(0,.0,zm+.01),(0,.30,zm-.01),(0,.56,zm-.04)],[(.17,.17),(.215,.20),(.205,.185),(.190,.165),(.14,.12)],un,(0,0,1),30,26,.03,16); b['k']='leib'
    o=koerperform('Sattel','kugel',ha,(.52,.42,.46),Z(0,-.30,zm+.035),(.10,0,0),seg=40); rauh(o,.008,.05); o['k']='leib'
    for y,r in((-.46,.205),(-.14,.232)): o=rohr('Sattelr',[Z(r*1.06*math.cos(t),y,zm+.03+r*1.02*math.sin(t)) for t in np.linspace(-.3,math.pi+.3,34)],.016,hb); o['k']='leib'
    for s in(-1,1):
        o=koerperform('Decke','kugel',fl,(.27,.92,.14),Z(s*.10,.24,zm+.155+.012*(s>0)),(-.10,s*.42,s*.04),seg=36); rauh(o,.006,.03); o['k']='leib'
        for i in range(5): y=-.06+.13*i; o=rohr('Ader',[Z(s*(.02+.040*j),y+.05*math.sin(j*.8)+.018*j,zm+.222-.0040*j*j*1.4-.05*(y-.1)) for j in range(6)],.006,hb); o['k']='leib'
        o=rohr('Ader',[Z(s*.19,-.10+.10*j,zm+.150-.010*j) for j in range(8)],.008,hb); o['k']='leib'
    for i,(y,w,h) in enumerate(((.42,.175,.15),(.53,.155,.13),(.63,.125,.11))): o=koerperform('Ring','kugel',ha,(w*2,.17,h*2),Z(0,y,zm-.035-.012*i),None,seg=30); o['k']='leib'
    G={'leib':[0,0,zm],'K':[0,-.50,zm+.04],'U':[0,-.66,zm-.06],'T1':[0,.64,zm-.04],'T2':[0,.78,zm-.05],'T3':[0,.90,zm-.05]}
    o=koerperform('Hinter','kugel',ha,(.22,.20,.18),Z(0,.70,zm-.055),None,seg=26); o['k']='T1'; o=rohr('Legest',[Z(0,.76,zm-.05),Z(0,.90,zm-.04),Z(0,1.10,zm-.01)],.016,hb); o['k']='T2'
    for s in(-1,1): q=[Z(*x) for x in lauf([(s*.07,.74,zm-.03),(s*.16,.92,zm+.03),(s*.24,1.12,zm+.02)],14)]; o=rohr('Cercus',q,.014,hb); o['k']='T1'
    o=koerperform('Kopf','kugel',ha,(.40,.30,.40),Z(0,-.60,zm+.025),(.12,0,0),seg=36); rauh(o,.006,.05); o['k']='K'
    for i in range(3): o=rohr('Stirnl',[Z(.17*math.cos(t),-.60-.145*math.sin(t)*(1-.12*i),zm+.14-.055*i+.01*math.sin(t)) for t in np.linspace(.5,math.pi-.5,16)],.007,hb); o['k']='K'
    for s in(-1,1):
        o=koerperform('Auge','kugel',gu,(.105,.115,.135),Z(s*.150,-.665,zm+.085),None,seg=20); o['k']='K'
        for i in range(4): o=koerperform('Auge','kugel',au,(.024,.020,.024),Z(s*(.168+.018*math.cos(i*1.571)),-.716,zm+.090+.030*math.sin(i*1.571)),None,seg=8); o['k']='K'
        q=[Z(*x) for x in lauf([(s*.06,-.72,zm+.13),(s*.18,-.92,zm+.42),(s*.42,-1.02,zm+.50),(s*.74,-.80,zm+.40)],30)]; o=rohr('Fuehler',q,.010,hb); o['k']='K'; o=koerperform('Fuehlg','kugel',ha,(.05,.05,.05),q[0],None,seg=12); o['k']='K'
        o=wurst('Klaue',[(s*.10,-.68,zm-.08),(s*.12,-.78,zm-.12),(s*.05,-.84,zm-.14),(s*.01,-.845,zm-.14)],[(.045,.040),(.042,.032),(.026,.020),(.008,.008)],hb,(0,0,1),12,12); o['k']='U'
        o=rohr('Taster',[Z(s*.07,-.70,zm-.12),Z(s*.11,-.79,zm-.20),Z(s*.08,-.84,zm-.27)],.012,hb); o['k']='U'
    # Arenazeug: Akku mit Klemmen und Startnummer
    o=koerperform('Akku','wuerfel',ro,(.16,.13,.09),Z(0,-.30,zm+.275),(.06,0,0),.012); o['k']='leib'; o=koerperform('Lampel','kugel',K.licht('Lp','#60ff90',7),(.04,.04,.03),Z(.04,-.30,zm+.325),None,seg=12); o['k']='leib'
    for s in(-1,1): o=rohr('Kabel',[Z(s*.06,-.30,zm+.31),Z(s*.15,-.22,zm+.30),Z(s*.17,-.08,zm+.21)],.010,gu); o['k']='leib'
    o=koerperform('Nummer','zyl',K.textil('Nr',farbe='#d8cfae',ton='#a09468',menge=.5,web=30),(.13,.13,.012),Z(-.17,-.33,zm+.19),(0,-.85,0),.002,24); o['k']='leib'
    hu={};fu={};kn={}
    for g_,s,y,v in(('L0',1,-.36,-.16),('R0',-1,-.36,-.16)):
        H=Z(s*.17,y,zm-.06); N=Z(s*.36,y+v*.5,zm+.06); F=Z(s*.44,y+v,0); hu[g_]=H; kn[g_]=N; fu[g_]=F
        a=wurst('Bein',[tuple(H),tuple(H.lerp(N,.5)+Z(0,0,.02)),tuple(N)],[(.050,.055),(.044,.048),(.030,.030)],ha,(0,1,0),12,14); a['k']=g_+'m'; b=wurst('Bein',[tuple(N),tuple(N.lerp(F,.5)+Z(s*.02,0,0)),tuple(F+Z(0,-.05,.012))],[(.030,.030),(.020,.020),(.010,.010)],hb,(0,1,0),10,14); b['k']=g_+'p'
    for g_,s in(('L1',1),('R1',-1)):
        H=Z(s*.18,.14,zm-.02); N=Z(s*.40,.62,zm+.42); F=Z(s*.46,.86,0); hu[g_]=H; kn[g_]=N; fu[g_]=F; mech=g_=='R1'
        if mech:
            for q in(-.03,.03): o=rohr('Mech',[H+Z(q,0,0),N+Z(q,0,0)],.022,st); o['k']=g_+'m'
            o=koerperform('Kolben','zyl',ms,(.075,.075,.30),H.lerp(N,.42),(N-H).to_track_quat('Z','Y').to_matrix(),.006,20); o['k']=g_+'m'; o=koerperform('Gelenk','zyl',ms,(.11,.11,.09),N,(0,math.pi/2,0),.005,20); o['k']=g_+'m'; o=rohr('Mech',[N,F+Z(0,0,.03)],.020,st); o['k']=g_+'p'
            for i in range(5): p=N.lerp(F,.25+.14*i); o=koerperform('Dorn','kegel',st,(.022,.022,.07),p+Z(0,.03,0),(-1.3,0,0),.001,8); o['k']=g_+'p'
        else:
            a=wurst('Bein',[tuple(H),tuple(H.lerp(N,.30)),tuple(H.lerp(N,.65)),tuple(N)],[(.075,.080),(.098,.115),(.060,.066),(.036,.036)],ha,(0,1,0),16,18,.03,20); a['k']=g_+'m'
            for i in range(6): p=H.lerp(N,.14+.12*i); o=rohr('Fisch',[p+Z(s*.075*(1-.12*i),-.05,.05),p+Z(s*.098*(1-.12*i),.0,.0),p+Z(s*.075*(1-.12*i),.05,-.05)],.006,hb); o['k']=g_+'m'
            b=wurst('Bein',[tuple(N),tuple(N.lerp(F,.5)),tuple(F+Z(0,0,.012))],[(.036,.036),(.026,.026),(.012,.012)],hb,(0,1,0),10,16); b['k']=g_+'p'
            for i in range(6): p=N.lerp(F,.22+.12*i); o=koerperform('Dorn','kegel',hb,(.020,.020,.075),p+Z(0,.032,0),(-1.3,0,0),.001,8); o['k']=g_+'p'
        o=rohr('Fuss',[F+Z(0,.02,.012),F+Z(s*.02,-.10,.010)],.013,hb); o['k']=g_+'p'
    for s in(-1,1): o=wurst('Beinf',[(s*.18,-.10,zm-.08),(s*.38,-.02,zm+.04),(s*.50,.06,zm-.14),(s*.54,.08,.012)],[(.044,.044),(.034,.034),(.022,.022),(.008,.008)],ha,(0,1,0),16,12); o['k']='leib'
    MO.marke('leib',set()); sc=bpy.context.scene; sc['hueft']={k:list(v) for k,v in hu.items()}; sc['fuss']={k:list(v) for k,v in fu.items()}; sc['knie']={k:list(v) for k,v in kn.items()}; sc['gelenk']=G; sc['kette']='K>leib U>K T1>leib T2>T1 T3>T2'
    ende('grille2',0.,(0,-.5,.45),(0,.05,.36),3.4,(-.7,-1,.60),(Z(0,-.62,.46),(-.55,-1,.40),1.5))
def grille_(u,a,f):
    from untier import dreh,ax
    L,F,arm,x=kaiman(u,a,f); X=(1,0,0); W=(0,0,1); z=lambda *q:q[f]; c=u.G['leib']
    if a==0: t=2*math.pi*f/6; arm.update({'K':ax(W,5*math.sin(t))@ax(X,2*math.cos(2*t)),'U':ax(X,4+4*math.sin(3*t)),'T1':ax(X,3*math.sin(t))})
    elif a==1: s=math.sin(2*math.pi*f/10); L=dreh(ax(W,3*s),c,(.01*s,0,.02+.03*abs(s))); arm.update({'K':ax(W,-4*s),'T1':ax(W,-4*s)})
    elif a==2:
        v=z(.05,.12,.10,-.30,-.46,-.32,-.14,-.02); h=z(-.03,-.10,-.12,.26,.20,.02,-.03,0); L=dreh(ax(X,z(4,9,12,-16,-6,4,2,0)),c,(0,v,h)); arm.update({'K':ax(X,z(4,8,10,-14,10,6,2,0)),'U':ax(X,z(6,16,24,34,2,6,4,4)),'T1':ax(X,z(0,-4,-6,10,6,0,0,0))}); F={b:u.bein[b]['f']+np.array([0,v*(.0 if f<3 else .9),max(0,h)*(.9 if b[1]=='0' else .55)]) for b in F}
    for b in('T2','T3'): arm[b]=ax(X,0)
    if a>2: arm['T1']=ax(X,6)
    return L,F,arm,x

TIERE=dict(jaguar='hund_',grille='grille_',affe='hund_',goldfalke='falke_',skorpion='skorp',molch='kaiman',assel='kaiman',kaiman='kaiman',nebelhund='hund_')
if __name__=='__main__':
    was,n=sys.argv[1:3]
    if was=='bau': globals()[n+'_bau']()
    else:
        import untier,cv2; setattr(untier,n,globals()[TIERE[n]])
        if was=='satz': untier.satz_untier(n,n+'_0')
        else:
            w=[(0,0),(1,2),(1,7),(2,2),(2,4),(3,0),(4,7)]; Q=untier.satz_untier(n,n+'_0',nur=set(w)); R=[(a,f) for a,k in enumerate(untier.NB) for f in range(k)]; bg=np.array((82,72,62)); z=[]
            for d in(0,1,3,6): z.append(np.concatenate([(lambda x:(x[...,:3][...,::-1]*(x[...,3:]/255.)+bg*(1-x[...,3:]/255.)).astype(np.uint8))(Q[R.index(q),d]) for q in w],1))
            cv2.imwrite('/tmp/ti.jpg',np.concatenate(z,0))
