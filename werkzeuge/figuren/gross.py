"""python3 gross.py name ... : Grossansicht aus der Puppe (vorn und halb seitlich)"""
from spiel import *
def gross(n,richt=(1,0),m=330,b=470,h=700): 
    p=Puppe(f'puppen/{n}.npz'); A=blitz(p.P,p.T,p.F,p.HP,p.HF,p.boden,richt,2,b,h,b//2,h-75,m); o=entwickeln(A); bg=np.array((82,72,62)); return np.concatenate([(x[...,:3][...,::-1]*(x[...,3:]/255.)+bg*(1-x[...,3:]/255.)).astype(np.uint8) for x in o],1)
if __name__=='__main__': cv2.imwrite('/tmp/gr.jpg',np.concatenate([gross(n,(1,) if len(sys.argv)>4 else (1,0)) for n in sys.argv[1:]],1),[cv2.IMWRITE_JPEG_QUALITY,90])
