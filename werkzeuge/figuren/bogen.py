"""python3 bogen.py name... : je Person Ganzfigur und Portraet nebeneinander nach /tmp/bg.jpg"""
from gross import *
z=[]
for n in sys.argv[1:]:
    a=gross(n,(1,),250,300,540); b=cv2.imread(f'portraet/{n}.png'); b=cv2.resize(b,(230,230)); a[-230:,-0 or None:]=a[-230:,-0 or None:]; t=np.zeros((540+230,300,3),np.uint8)+60; t[:540]=a; t[540:,35:265]=b; z.append(t)
r=[np.hstack(z[i:i+6]+[np.zeros((770,300,3),np.uint8)]*(6-len(z[i:i+6]))) if len(z)>6 else np.hstack(z[i:i+6]) for i in range(0,len(z),6)]
cv2.imwrite('/tmp/bg.jpg',np.vstack(r),[cv2.IMWRITE_JPEG_QUALITY,88])
