"""Bildschirm-Fassung eines Portraets: kaltes Licht, Zeilen, Randabfall"""
import cv2,numpy as np,sys
for n in sys.argv[1:]:
    p='/home/claude/figur/portraet/%s.png'%n; a=cv2.imread(p)[:,:,:3].astype(np.float32)/255; r=cv2.imread(p[:-4]+'_roh.png',-1)
    g=cv2.cvtColor(a,cv2.COLOR_BGR2GRAY)[...,None]; b=(.35*a+.65*g*np.array((1.12,1.06,.78)))
    y,x=np.mgrid[:360,:360]; b*=(1-.16*((y%4)<2))[...,None]; b*=(1-.55*np.clip(np.hypot((x-180)/210,(y-180)/210)-.55,0,1))[...,None]
    for k in(70,71,214,215,216): b[k]=np.roll(b[k],9,0)*1.2
    b=b+.25*cv2.GaussianBlur(b,(0,0),6); cv2.imwrite(p,(np.clip(b*1.05,0,1)*255).astype(np.uint8))
