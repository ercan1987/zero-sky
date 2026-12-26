import sys; from d3teile import *; from szene import *; import cv2
g=sys.argv[1]; L=laden(g,f'/home/claude/figur/d3/{g}3.blend'); pr=int(sys.argv[2]) if len(sys.argv)>2 else 12; an=sys.argv[3] if len(sys.argv)>3 else 'vhsk'; welt('#7d909c',.6); flaeche((-1.6,-3,2.2),(0,0,.2),1.6,170,'#ffeeda'); flaeche((2.2,1.2,1.5),(0,0,.3),1.0,70,'#9fd6e6'); flaeche((-1.9,1.8,1.5),(0,0,.2),1.2,90,'#ffd9c0')
out=[]; C={'v':((.9,-4,.5),(0,0,.06),58),'h':((-1.6,3.8,.7),(0,0,.06),58),'s':((4,-.6,.4),(0,0,.06),58),'b':((.35,-1.9,.55),(0,0,.42),62),'r':((-.7,1.9,.75),(0,0,.38),58),'k':((.4,-1.5,.95),(0,-.05,.78),70),'l':((1.3,-1.6,-.2),(0,0,-.35),50),'f':((.9,-1.3,-.35),(0,-.05,-.72),70)}
for a in an: o,z,mm=C[a]; kamera(o,z,mm); b,h=(620,1000) if a in'vhs' else (700,800); male(f'/tmp/ms_{g}{a}.png',b,h,pr); out.append(cv2.imread(f'/tmp/ms_{g}{a}.png'))
cv2.imwrite(f'/tmp/mars_{g}.jpg',np.hstack(out),[1,88])
