"""Schritt 1 fuer die 3D-Spielfigur: Strippe bauen und als .blend mit Koerperdaten ablegen. python3 d3bau.py m|w"""
import sys,pickle; from bewegung import *; import strippe2
g=sys.argv[1]; L=strippe2.bau(g=='w','haken'); sc=bpy.context.scene
import fest; fest.festmachen('strippe' if g=='m' else 'strippew','haken')
pickle.dump(dict(P=L.P,pose={k:(v.tolist() if isinstance(v,np.ndarray) else v) for k,v in L.pose.items()},M=L.M,weg=sorted(L.weg)),open(f'd3/{g}.pkl','wb'))
bpy.ops.wm.save_as_mainfile(filepath=f'/home/claude/figur/d3/{g}.blend')
dg=bpy.context.evaluated_depsgraph_get(); s={}
for o in sc.objects:
    if o.type in('MESH','CURVE'): e=o.evaluated_get(dg); me=e.to_mesh(); n=len(me.vertices) if me else 0
    elif o.type=='CURVES': n=len(o.data.curves)
    else: continue
    k=(o.name.split('.')[0],o.type,o.data.materials[0].name if len(o.data.materials) and o.data.materials[0] else '-',o.get('k','')); a=s.setdefault(k,[0,0]); a[0]+=1; a[1]+=n
for k,v in s.items(): print(*k,*v)
