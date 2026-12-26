"""stadtblick.py datei.stadt x0 y0 b h aus.jpg : Ausschnitt aus einer fertigen Stadtdatei zusammensetzen"""
import sys,struct,json,cv2,numpy as np
f=sys.argv[1];x0,y0,B,H=map(int,sys.argv[2:6]);b=open(f,'rb').read();L=struct.unpack('<I',b[4:8])[0];k=json.loads(b[8:8+L]);o=8+L;T,G,K=k['t'],k['rand'],k['k'];im=np.zeros((k['h']+K,k['w']+K,3),np.uint8)
z=k['kacheln'];print('Datei',len(b),'benutzt',sum(z[1::2])+sum(k[e][1] for e in('vor','grid','hz','insel','deck','licht','atlas')))
for ty in range(k['ny']):
    for tx in range(k['nx']):
        if (tx+1)*T<x0 or tx*T>x0+B or (ty+1)*T<y0 or ty*T>y0+H:continue
        a=z[(ty*k['nx']+tx)*10:][:2];t=cv2.imdecode(np.frombuffer(b[o+a[0]:o+a[0]+a[1]],np.uint8),-1)[G:G+T,G:G+T,:3];im[ty*T:ty*T+T,tx*T:tx*T+T]=t
cv2.imwrite(sys.argv[6],im[y0:y0+H,x0:x0+B])
