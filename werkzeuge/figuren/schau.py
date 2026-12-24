from spiel import *
def tafel(o,k=3,aus='/tmp/bl.png',f=(20,260,40,300),spalten=6):
    bg=np.array((82,72,62)); q=[]
    for i in range(len(o)): a=o[i,...,3:4]/255.; q.append((o[i,...,:3][...,::-1]*a+bg*(1-a)).astype(np.uint8)[f[0]:f[1],f[2]:f[3]])
    while len(q)%spalten: q.append(np.zeros_like(q[0]))
    x=np.concatenate([np.concatenate(q[i:i+spalten],1) for i in range(0,len(q),spalten)],0); cv2.imwrite(aus,cv2.resize(x,None,fx=k,fy=k,interpolation=cv2.INTER_LANCZOS4))
