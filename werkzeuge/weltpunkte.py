# Land als Punktraster fuer die Weltkarte. Quelle: Natural Earth (gemeinfrei) ueber npm world-atlas, land-110m.json
import json,sys,numpy as np,cv2,random
t=json.load(open(sys.argv[1]));s=t['transform']['scale'];tr=t['transform']['translate'];A=[]
for a in t['arcs']:
    x=y=0;r=[]
    for dx,dy in a:x+=dx;y+=dy;r.append((x*s[0]+tr[0],y*s[1]+tr[1]))
    A.append(r)
def ring(l):
    r=[]
    for i in l:
        a=A[i] if i>=0 else A[~i][::-1];r+=a if not r else a[1:]
    return r
P=lambda lo,la:(60+(lo+170)/350*1480,610-la*5.15)
m=np.zeros((900*2,1600*2),np.uint8)
for g in t['objects']['land']['geometries']:
    for pol in ([g['arcs']] if g['type']=='Polygon' else g['arcs']):
        cv2.fillPoly(m,[np.round(np.array([P(*q) for q in ring(k)])*2).astype(np.int32) for k in pol],255)
# sechzig Meter mehr Meer: die Kueste franst aus
d=cv2.distanceTransform(m,cv2.DIST_L2,5);random.seed(3);o=[]
j=0
for y in np.arange(130,860,8.0):
    for x in np.arange(40+(j%2)*4.6,1570,9.2):
        v=d[int(y*2),int(x*2)]
        if v>0 and random.random()<min(1,.25+v/22):o+=[round(x),round(y)]
    j+=1
json.dump(o,open('karten/welt.json','w'),separators=(',',':'));print(len(o)//2)
