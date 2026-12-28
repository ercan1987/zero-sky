"""Aus den Aufnahmen von test/kleider.tscn -- symbole die Bilder fuer Tasche und Haendler: python3 symbole.py <Ordner>"""
import sys,os,glob,numpy as np,cv2
Z=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../icons/')
for f in sorted(glob.glob(sys.argv[1]+'/*.png')):
    b=cv2.imread(f,-1).astype(np.float32)/255; n=os.path.basename(f)[:-4]; a=b[...,3]
    if n in('wickel','schienen','exofaust','tastfinger'): a=a.copy(); a[:,a.shape[1]//2:]=0; b[...,3]=a # ein Arm genuegt
    y,x=np.where(a>.05); y0,y1,x0,x1=y.min(),y.max(),x.min(),x.max(); g=int(max(y1-y0,x1-x0)*1.10); cy,cx=(y0+y1)//2,(x0+x1)//2; p=np.pad(b,((g,g),(g,g),(0,0))); q=p[cy+g-g//2:cy+g+g//2,cx+g-g//2:cx+g+g//2]
    v=q[...,:3]*q[...,3:]; r=cv2.resize(np.dstack([v,q[...,3]]),(160,160),interpolation=cv2.INTER_AREA); al=r[...,3:]; c=np.clip(r[...,:3]/np.maximum(al,1e-3),0,1); c=np.clip(c**.80*1.10,0,1) # im kleinen Bild etwas heller
    cv2.imwrite(Z+n+'.png',(np.dstack([c,al])*255+.5).astype(np.uint8))
