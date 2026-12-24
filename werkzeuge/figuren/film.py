import cv2,numpy as np,subprocess,sys
from PIL import Image,ImageDraw,ImageFont
D='/home/claude/figur/aus/gang/'; F='/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'
def les(a,n): 
    x=cv2.imread(f'{D}{a}_{n:02}.png'); y=cv2.imread(f'{D}{a}_n{n:02}.png'); y=cv2.resize(y,(640,480),interpolation=cv2.INTER_CUBIC); return np.concatenate([x,np.full((480,4,3),24,np.uint8),y],1)
# Bildfolge je Abschnitt: (Nummer, Dauer in 24stel Sekunden)
plan=[('axt','Axt: ausholen und zuschlagen',[(n,1) if n!=9 else (n,3) for n in range(16)]+[(16,3)]+[(n,1) for n in range(17,24)]+[(0,6)],3),('stock','Stock: gehen und abstützen',[(n,2) for n in range(12)],4),('stange','Laternenstange: anheben und aufsetzen',[(n,3) for n in range(5)]+[(5,3),(6,2),(7,14)],3)]
w,h=1044,528; p=subprocess.Popen(['ffmpeg','-y','-loglevel','error','-f','rawvideo','-pix_fmt','bgr24','-s',f'{w}x{h}','-r','24','-i','-','-c:v','libx264','-crf','17','-pix_fmt','yuv420p','-movflags','+faststart','/home/claude/figur/aus/haende_bewegung.mp4'],stdin=subprocess.PIPE)
for a,t,f,wdh in plan:
    k=Image.new('RGB',(w,48),(24,24,24)); d=ImageDraw.Draw(k); d.text((16,12),t,font=ImageFont.truetype(F,20),fill=(230,226,214)); k=np.array(k)[:,:,::-1]
    B={n:np.concatenate([k,les(a,n)]) for n,_ in f}
    for _ in range(wdh):
        for n,z in f:
            for _ in range(z): p.stdin.write(B[n].tobytes())
p.stdin.close(); p.wait()
