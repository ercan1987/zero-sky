import bpy,math
from mathutils import Vector
from stoff import _hex
def flaeche(ort,ziel,gr,kraft,farbe):
    l=bpy.data.lights.new('L','AREA'); l.size=gr; l.energy=kraft; l.color=_hex(farbe)[:3]; o=bpy.data.objects.new('L',l); bpy.context.scene.collection.objects.link(o); o.location=ort; o.rotation_euler=(Vector(ziel)-Vector(ort)).to_track_quat('-Z','Y').to_euler(); return o
def welt(farbe='#5b6b78',kraft=.45):
    w=bpy.data.worlds.new('W'); bpy.context.scene.world=w; w.use_nodes=True; b=w.node_tree.nodes['Background']; b.inputs[0].default_value=_hex(farbe); b.inputs[1].default_value=kraft
def kamera(ort,ziel,mm=60,ortho=None):
    c=bpy.data.cameras.new('K'); o=bpy.data.objects.new('K',c); bpy.context.scene.collection.objects.link(o); o.location=ort; o.rotation_euler=(Vector(ziel)-Vector(ort)).to_track_quat('-Z','Y').to_euler(); c.lens=mm
    if ortho: c.type='ORTHO'; c.ortho_scale=ortho
    bpy.context.scene.camera=o; return o
def male(datei,b,h,proben=48,durchsichtig=False,belicht=0):
    s=bpy.context.scene; s.render.engine='CYCLES'; s.cycles.device='CPU'; s.cycles.samples=proben; s.cycles.use_denoising=True; s.cycles.max_bounces=5; s.cycles.use_adaptive_sampling=True; s.cycles.adaptive_threshold=.03
    s.render.threads_mode='FIXED'; s.render.threads=2; s.render.resolution_x=b; s.render.resolution_y=h; s.render.film_transparent=durchsichtig; s.view_settings.view_transform='AgX'; s.view_settings.look='AgX - Medium High Contrast'; s.view_settings.exposure=belicht
    s.render.image_settings.file_format='PNG'; s.render.filepath=datei; bpy.ops.render.render(write_still=True)
