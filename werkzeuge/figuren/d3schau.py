import sys; from d3teile import *; from szene import *; import cv2
g=sys.argv[1]; L=laden(g,f'/home/claude/figur/d3/{g}2.blend'); sc=bpy.context.scene; welt('#6f8794',.6); flaeche((-1.6,-3,2.2),(0,0,.4),1.4,230,'#ffe6c8'); flaeche((2.2,1.2,1.5),(0,0,.5),1.0,120,'#3fd8e6'); flaeche((-1.9,1.6,1.3),(0,0,.5),.9,80,'#ff5f9a')
k=L.gel('head')+Vector((0,0,.05)); BAS={'hose','mantel','schuhe','handschuh','haut','auge','braue','zeug','flicken','verbandarm'}
for m in bpy.data.materials:
    if m.name.startswith(('H3','H4','H5','H6','H7','B1','B3','B4','B5')):
        for n in m.node_tree.nodes:
            if n.type=='MIX':
                for i in n.inputs:
                    if i.type=='RGBA' and not i.links and abs(i.default_value[0]-.145)<.02: i.default_value=(.09,.05,.03,1)
F=[a.split(',') for a in sys.argv[2:]]; out=[]
cams={'v':(.35,-1.25,.05),'l':(1.2,-.5,.05),'r':(-1.2,-.45,.05),'h':(.4,1.25,.15)}
for i,f in enumerate(F):
    c=f[0]; an=set(f[1:])|BAS
    for o in sc.objects:
        if 'teil' in o: o.hide_render=o['teil'] not in an
    if c in cams: kamera(k+Vector(cams[c]),k+Vector((0,0,-.02)),70); b,h_=300,300
    elif c=='G': kamera((.9,-4,.5),(0,0,.04),58); b,h_=300,430
    elif c=='F': kamera((.5,-1.6,-.4),(0,0,-.8),58); b,h_=300,300
    elif c=='H': kamera((-1.1,-1.3,.5),L.gel('wrist.R'),90); b,h_=300,300
    elif c=='B': kamera((.4,-1.8,.45),(0,0,.32),60); b,h_=300,300
    male(f'/tmp/s_{g}{i}.png',b,h_,10); im=cv2.imread(f'/tmp/s_{g}{i}.png'); im=im[:300] if h_>300 else im; cv2.putText(im,f[-1],(6,292),0,.5,(255,255,255),1); out.append(im)
while len(out)%6: out.append(out[0]*0)
cv2.imwrite(f'/tmp/schau_{g}.jpg',np.vstack([np.hstack(out[i:i+6]) for i in range(0,len(out),6)]))
