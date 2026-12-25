from bewegung import *; import strippe2,os
os.makedirs('/tmp/roh',exist_ok=True); t=time.time(); L=strippe2.bau(); print('bau',time.time()-t); t=time.time(); p=Puppe(L); print('puppe',time.time()-t)
e=studio(p.S.boden); 
for n,(D,k) in enumerate([({},{}),({'upperleg01.L':(-30,0,0),'lowerleg01.L':(10,0,0),'upperleg01.R':(25,0,0),'lowerleg01.R':(60,0,0),'spine02':(8,10,0),'upperarm01.L':(25,0,0),'upperarm01.R':(-20,0,0),'lowerarm01.L':(-50,0,0)},{}),({'upperarm01.R':(-110,0,0),'lowerarm01.R':(-60,0,0),'spine02':(-8,-20,0)},{})]):
    t=time.time(); p.stelle(D,**k); print('stelle',time.time()-t); t=time.time(); acht(e,'t',n,richt=(0,1,2)); print('3 Bilder',time.time()-t,flush=True)
