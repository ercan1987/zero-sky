from iso import *
def f():
    bpy.ops.wm.open_mainfile(filepath='/home/claude/figur/aus/strippe.blend'); sc=bpy.context.scene; e=bpy.data.objects.new('D',None); sc.collection.objects.link(e)
    for o in list(sc.objects):
        if o!=e and o.parent is None: o.parent=e
    welt('#6f8794',.75); flaeche((-2.4,-2.2,3.4),(0,0,0),1.3,230,'#ffe2bd'); flaeche((2.6,1.2,1.6),(0,0,.1),1.2,70,'#5fd3dd'); m=Vector((0,0,.05)); c=kamera(m+Vector((0,-5.2,3)),m,ortho=260/117); sc.render.use_persistent_data=True
    for i in range(6):
        e.rotation_euler=(0,0,i*.8); t=time.time(); male(f'/tmp/z{i}.png',260,260,20,True); print('Bild',i,'%.1fs'%(time.time()-t),flush=True)
f()
