"""Dinge, die man im Kampf ausschalten kann: Pflanzenlampe, Orgelpfeife von Haus Stille, Ventil"""
import sys; from monster import *; import bewegung
def leeren():
    bpy.ops.wm.read_factory_settings(use_empty=True)
def lampe(an=True):
    st=altblech('DSt','#5a625e',.5,.4); ro=altblech('DRo','#6a4a2a',.8,.5); vio=K.licht('DVio','#b050ff',7) if an else K.gummi('DAus','#1a1420',.4); gu=K.gummi('DGu','#17181a',.6)
    for i in range(3): w=i*2*math.pi/3+.4; rohr('Bein',[Z(.34*math.cos(w),.34*math.sin(w),0),Z(0,0,.62)],.018,st)
    stab('Mast',Z(0,0,.55),Z(0,0,1.75),.024,st); koerperform('Kasten','wuerfel',ro,(.16,.14,.22),Z(0,.0,.80),None,.012); koerperform('Kopf','wuerfel',st,(.62,.16,.12),Z(0,-.04,1.80),Matrix.Rotation(-.35,3,'X'),.02)
    for i in range(5): koerperform('Rohr','zyl',vio,(.045,.045,.13),Z(-.24+.12*i,-.10,1.745),Matrix.Rotation(-.35,3,'X')@Matrix.Rotation(math.pi/2,3,'X'),.004,16)
    rohr('Kabel',[Z(*x) for x in lauf([Z(.08,.02,.72),Z(.22,.14,.40),Z(.30,.05,.04),Z(.55,.20,.02)],24)],.012,gu)
def pfeife(an=True):
    we=altblech('DWe','#c8d0d0',.06,.3); ka=altblech('DKa','#6a787c',.1,.35); li=K.licht('DLi','#7fe8ff',6) if an else K.gummi('DAus','#141a1c',.4)
    koerperform('Fuss','zyl',ka,(.46,.46,.10),Z(0,0,.05),None,.02,40); koerperform('Rohr','zyl',we,(.30,.30,2.0),Z(0,0,1.10),None,.02,40); koerperform('Spitze','kegel',ka,(.30,.30,.34),Z(0,0,2.27),None,.004,40)
    for z in(.35,1.0,1.65): koerperform('Ring','zyl',ka,(.33,.33,.035),Z(0,0,z),None,.006,40)
    koerperform('Mund','wuerfel',li,(.13,.05,.10),Z(0,-.135,.62),None,.01); koerperform('Lippe','wuerfel',ka,(.18,.06,.02),Z(0,-.14,.70),None,.004)
def ventil(an=True):
    we=altblech('DWe','#c8d0d0',.10,.3); ro=altblech('DRot','#a02a1c',.15,.35); ka=altblech('DKa','#6a787c',.2,.35); li=K.licht('DLi','#ff5a30' if an else '#5affa0',6)
    koerperform('Fuss','wuerfel',ka,(.5,.4,.08),Z(0,0,.04),None,.015); koerperform('Rohr','zyl',we,(.24,.24,.95),Z(0,0,.52),None,.02,36); R=Matrix.Rotation(math.pi/2,3,'X'); rohr('Rad',ring(Z(0,-.24,.98),.26,.26,R,48),.026,ro,True)
    for i in range(4): w=i*math.pi/2+.4; stab('Speiche',Z(0,-.24,.98),Z(.25*math.cos(w),-.24,.98+.25*math.sin(w)),.014,ro)
    koerperform('Kopf','kugel',we,(.32,.32,.30),Z(0,0,.99),seg=30); stab('Achse',Z(0,-.12,.98),Z(0,-.26,.98),.03,ka); koerperform('Licht','kugel',li,(.07,.07,.07),Z(0,-.02,1.17),seg=14)
def mach(n):
    global K
    Q=[]
    for an in(True,False):
        leeren(); globals()[n](an); sc=bpy.context.scene; sc['boden']=0.0
        for o in sc.objects: o['k']='leib'
        f=f'/home/claude/figur/aus/{n}_{int(an)}.blend'; bpy.ops.wm.save_as_mainfile(filepath=f); p=bewegung.MPuppe(f,{'leib':[0,0,0]}); d=f'/home/claude/figur/puppen/{n}_{int(an)}.npz'; p.sichern(d)
    from spiel import blitz,entwickeln,packen; zs=[np.load(f'/home/claude/figur/puppen/{n}_{i}.npz') for i in(1,0)]
    B=[entwickeln(blitz(z['P'],z['T'],z['F'],z['HP'],z['HF'],0.,range(8),4)) for z in zs]; packen(np.stack([B[0],B[0],B[0],B[1],B[1]]),n+'_0','/home/claude/figur/satz/',[1]*5,[4.,4.,4.,4.,4.])
for x in sys.argv[1:]: mach(x)
