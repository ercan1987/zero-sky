from mensch import *; import stoff as K; from szene import *
neu()
L=[(form(1,40,.6,.55,extra={'nose/nose-hump-incr':.8,'head/head-square':.6}),'skin_middleage_caucasian_male.jpg','male_worksuit01','shoes03'),
   (form(0,42,.65,.45,extra={'cheek/l-cheek-bones-incr':.8,'cheek/r-cheek-bones-incr':.8,'chin/chin-prominent-incr':.5}),'skin_middleage_caucasian_female.jpg','female_casualsuit02','shoes04'),
   (form(1,78,.3,.7,extra={'nose/nose-volume-incr':.8,'head/head-age-incr':.7}),'skin_old_caucasian_male.jpg','male_casualsuit04','shoes01'),
   (form(0,30,.6,.5,volk={'african':1}),'skin_young_african_female.jpg','female_sportsuit01','shoes06')]
for i,(P,sk,kl,sh) in enumerate(L):
    M=posen(P,{'clavicle.L':(0,0,-4),'clavicle.R':(0,0,4),'upperarm01.L':(0,0,-36),'upperarm01.R':(0,0,36),'upperleg01.L':(0,0,-5),'upperleg01.R':(0,0,5)})
    T=[Teil(f'proxies/outfit_{kl}.pack',P),Teil(f'proxies/shoes_{sh}.pack',P)]; ei=Teil('proxies/eyes_high-poly.pack',P); V=haut(P,W0,M)
    b=koerpernetz(V,np.concatenate([t.weg for t in T])); b.data.materials.append(K.haut('h%d'%i,sk)); ob=[b]
    for t,kat in zip(T,('outfits','shoes')):
        mt=next(x for x in CAT[kat] if x['id']==t.m['id'])['material']; o=netz(t.m['id'],B2(haut(t.P,t.W,M)),t.fs,t.fv,t.fu,t.uv); o.data.materials.append(K.textil('k',mt['diffuse'],normal=mt.get('normal'))); ob.append(o)
    e=netz('auge',B2(haut(ei.P,ei.W,M)),ei.fs,ei.fv,ei.fu,ei.uv); e.data.materials.append(K.auge('a','eyes_grey.png')); ob.append(e)
    for o in ob: o.location.x=i*.95; m=o.modifiers.new('s','SUBSURF'); m.levels=1; m.render_levels=1
welt(); flaeche((-2,-4,3),(1.4,0,.2),2,260,'#ffe9cf'); flaeche((5,2.5,2),(1.4,0,.3),1.5,220,'#38d8e8'); flaeche((-2.5,2.5,1.5),(1.4,0,.3),1.5,160,'#ff4d9a')
kamera((1.43,-6,.4),(1.43,0,.02),50,3.9); male('/home/claude/figur/aus/t2.png',1500,780,32)
