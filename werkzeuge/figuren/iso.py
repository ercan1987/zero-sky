from ding import *; from szene import *; import time
def iso(n,dirs,px=234,b=640,proben=32,pre='iso'):
    bpy.ops.wm.open_mainfile(filepath=f'/home/claude/figur/aus/{n}.blend'); sc=bpy.context.scene; bo=sc['boden']; 
    e=bpy.data.objects.new('Dreh',None); sc.collection.objects.link(e)
    for o in list(sc.objects):
        if o!=e and o.parent is None: o.parent=e
    welt('#6f8794',.75); flaeche((-2.4,-2.2,3.4),(0,0,0),1.3,230,'#ffe2bd'); flaeche((2.6,1.2,1.6),(0,0,.1),1.2,70,'#5fd3dd'); flaeche((-1.6,2.6,1.4),(0,0,.2),1,34,'#ff7aa0')
    m=Vector((0,0,.12)); c=kamera(m+Vector((0,-6*math.cos(math.pi/6),6*math.sin(math.pi/6))),m,ortho=b/px)
    for d in dirs:
        e.rotation_euler=(0,0,math.radians(d)); t=time.time(); male(f'/home/claude/figur/aus/{pre}_{n}_{d}.png',b,b,proben,True); print(n,d,'%.1fs'%(time.time()-t),flush=True)
if __name__=='__main__':
    for a in sys.argv[1:]: n,d=a.split(':'); iso(n,[int(x) for x in d.split(',')])
