from mensch import *
neu(); P=form(1,40,.6,.55); print('Groesse',(P[:13380,1].max()-P[:13380,1].min())*10,'cm')
o=koerpernetz(P); print(len(o.data.vertices),len(o.data.polygons)); 
for f in['proxies/outfit_male_worksuit01.pack','proxies/shoes_shoes03.pack','proxies/eyes_high-poly.pack']:
    t=Teil(f,P); print(f,t.P.min(0),t.P.max(0),t.fs[:5],set(t.fs),len(t.weg)); netz(f,B2(t.P),t.fs,t.fv,t.fu,t.uv)
