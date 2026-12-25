from hand import *; from ding import *; from szene import *
neu(); P=form(1,41,.5,.35); mats=K.haut('H','skin_middleage_caucasian_male.jpg'); sm=K.blech('S','#8a7a40',.3)
J=B2(P); print('Schulter',B2(jo(P,'upperarm01.R')[None]),'Handgelenk',B2(jo(P,'wrist.R')[None]),'boden',J[:13380,2].min(),'Schritt',B2(jo(P,'upperleg01.R')[None]))
F=[('stange',(-.33,-.34,.42),(0,0,1),.0155,None),('axt',(-.30,-.20,.02),(.05,-.85,-.5),.0145,None),('stock',(-.30,-.17,.02),(0,-1,0),.0135,(0,0,-1))]
for i,(n,ort,ach,r,hin) in enumerate(F):
    po={}; greif(P,po,'R',ort,ach,r,hin=hin); H=Hand(P,'L'); haengen(P,po,'L',(.27,-.03,.02)); L=Leib(P,po); L.koerper(mats); o=L.teile[-1]
    v=Vector(ach).normalized(); s=rohr('st',[Vector(ort)-v*.35,Vector(ort),Vector(ort)+v*.35],r,sm)
    for q in(o,s): q.location.x+=i*3
welt('#8a9aa5',.8); 
for i,(n,ort,*_) in enumerate(F):
    c=Vector(ort)+Vector((i*3,0,0)); a=flaeche(c+Vector((-.6,-1.4,1)),c,.5,40,'#ffe9d0'); b=flaeche(c+Vector((1,-.6,.4)),c,.5,18,'#cfe6ff')
    for j,(w,ds) in enumerate(((Vector((-.35,-1,.25)),.5),(Vector((1,-.55,.15)),.5),(Vector((-1,.35,.3)),.5))):
        kamera(c+w.normalized()*ds,c,55); male(f'/home/claude/figur/aus/h{i}{j}.png',420,420,16)
    kamera(Vector((i*3-.8,-3.6,.5)),Vector((i*3,0,.05)),52); male(f'/home/claude/figur/aus/h{i}3.png',420,420,16)
