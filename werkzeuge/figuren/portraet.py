"""Brustbild fuers Gespraech: selbes Modell wie auf der Karte, Hintergrund vom Wohnort der Person"""
from szene import *; import cv2,numpy as np,os
G='/home/claude/nach-der-ebbe/'; Z='/home/claude/figur/portraet/'
ORT={'tokio':('tokio',[(700,1000),(1500,700),(1900,1250),(2150,800),(1200,1200),(900,600)]),'alex':('alex',[(1650,900),(2100,1250),(1250,1200),(1900,700),(1500,1500),(2350,1000)]),'haie':('oberbaum',[(1600,900),(1300,1200),(1900,1100)]),'kuppel':('kuppel',[(1600,900),(1350,1100)]),'station':('teufelsberg',[(1600,900)])}
TOK=('haruto','goro','emi','okabe','hisa','jun','sato','michiko','rika','kenta','nozomi','ringbew','nachtlaeufer','ronin','fumiko','shun','yuki','sumi','daigo','fukuhara','kaede','ren','tanuma','ogata','chiyo','masa','pendler','taucher','bastler','zehn','riese')
WO={**{n:'tokio' for n in TOK},'hai':'haie','klinge':'haie','schuetze':'haie','vesna':'haie','edda':'kuppel','gaertner':'kuppel','horcher':'station'}
import weltstadt; WO.update(weltstadt.ORTE); ORT.update(weltstadt.BILDER)
import crew; WO.update({k:v for k,v in crew.ORTE.items()})
NAME={'krabbe':None,'drohne':None}
def portraet(L,n):
    os.makedirs(Z,exist_ok=True); sc=bpy.context.scene; vor={o.name for o in sc.objects}; w0=sc.world; k=L.gel('head')
    welt('#6f8794',.40); flaeche((-1.6,-3,2.2),(0,0,.4),1.4,230,'#ffe6c8'); flaeche((2.2,1.2,1.5),(0,0,.5),1.0,170,'#3fd8e6'); flaeche((-1.9,1.6,1.3),(0,0,.5),.9,110,'#ff5f9a')
    f=L.dreh('head')@Vector((0,-1,0)); sx=.22 if f.x<0 else -.22; m=k+Vector((0,-.01,-.055 if n!='horcher' else -.03)); w=1.75 if n not in('horcher','edda') else 2.05
    if n=='milo': m=k+Vector((0,0,-.02)); w=1.75
    kamera(m+Vector((sx*.9+f.x*.5,-w,.10)),m,85); male(Z+n+'_roh.png',540,540,34,True,.25)
    for o in list(sc.objects):
        if o.name not in vor: bpy.data.objects.remove(o)
    sc.render.film_transparent=False; sc.view_settings.exposure=0; mischen(n)
def mischen(n):
    a=cv2.imread(Z+n+'_roh.png',-1).astype(np.float32)/255
    if n not in('horcher','edda'):
        ys=np.where((a[...,3]>.5).any(1))[0]; o=max(0,min(140,int(ys[0])-34)); a=cv2.resize(a[o:o+400,70:470],(540,540),interpolation=cv2.INTER_CUBIC).clip(0,1)
    ka,pu=ORT[WO.get(n,'alex')]; bg=cv2.imread(f'/home/claude/figur/{ka}_bg.png' if os.path.exists(f'/home/claude/figur/{ka}_bg.png') else G+f'karten/{ka}.png').astype(np.float32)/255; x,y=pu[sum(map(ord,n))%len(pu)]; bg=bg[y-240:y+240,x-240:x+240]; bg=cv2.resize(cv2.GaussianBlur(bg,(0,0),7),(540,540)); yy,xx=np.mgrid[:540,:540]/539.-.5; bg=bg*(1.15-1.3*(xx**2+yy**2))[...,None]*.95
    al=a[...,3:]; b=np.clip(a[...,:3]*1.18,0,1); b=b*al+bg*(1-al); b=cv2.resize(b,(360,360),interpolation=cv2.INTER_AREA); bl=cv2.GaussianBlur(b,(0,0),1.0); b=np.clip(b+.35*(b-bl),0,1); cv2.imwrite(Z+n+'.png',(b*255).astype(np.uint8))
