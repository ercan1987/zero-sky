import numpy as np,cv2,sys
n=sys.argv[1];w,h=map(int,open(f'out/{n}_gr.txt').read().split())
A=np.fromfile(f'out/{n}_A.raw',np.uint8).reshape(h,w,3);B=np.fromfile(f'out/{n}_B.raw',np.uint8).reshape(h,w,3);H=np.fromfile(f'out/{n}_haus.raw',np.uint8).reshape(h,w)
def glanz(im,t):
    e=np.fromfile(f'out/{n}_em{t}.raw',np.float32).reshape(h//4,w//4,3);s=float(sys.argv[2]) if len(sys.argv)>2 else 1.
    g=cv2.GaussianBlur(e,(0,0),max(.6,3*s))*1.0+cv2.GaussianBlur(e,(0,0),max(1,14*s))*1.7;g=cv2.resize(g,(w,h));return (255-(255-im.astype(np.float32))*np.exp(-g*1.1)).clip(0,255).astype(np.uint8)
A=glanz(A,'A');B2=np.where(H[...,None]>0,glanz(B,'B'),A)
cv2.imwrite(f'out/{n}_vA.jpg',A[...,::-1],[1,92]);cv2.imwrite(f'out/{n}_vB.jpg',B2[...,::-1],[1,92])
