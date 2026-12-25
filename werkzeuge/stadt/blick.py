import numpy as np,cv2,sys
NA=sys.argv[2] if len(sys.argv)>2 else 'alex'
w,h=map(int,open('out/'+NA+'_gr.txt').read().split())
r=lambda e,c=3:np.fromfile(f'out/{NA}_{e}.raw',np.uint8).reshape(h,w,c)
B=r('B');C=r('C');A=r('A');ha=r('haus',1);hb=r('hausB',1);o=np.where(ha!=0,B,A);o=np.where((hb!=0)&(hb!=ha),C,o);ob=np.where((hb!=0)&(hb!=ha),r('oC',1),np.where(ha!=0,r('oB',1),r('oA',1)))
NURA=len(sys.argv)>3
if NURA:o=A;ob=r('oA',1)
im=o[...,::-1].copy();m=(ob[...,0]>0).astype(np.uint8);c,_=cv2.findContours(m,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE);cv2.drawContours(im,c,-1,(80,220,255),1);cv2.imwrite(f'/tmp/k_{sys.argv[1]}.jpg',im);print(sys.argv[1],np.unique(ob))
