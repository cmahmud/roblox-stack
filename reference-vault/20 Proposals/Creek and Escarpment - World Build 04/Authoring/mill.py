"""World 04 · original undershot mill. Blender 5.x, --background --factory-startup --disable-autoexec --python mill.py
Coordinates mapped (x,y,z) studs -> Blender (x,-z,y), cylinders along X. Export native shapes only."""
from pathlib import Path
from math import sin, cos, tau, radians
import bpy
from mathutils import Vector
P = Path(__file__).resolve().parent
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.render.fps = 24
scene.frame_start, scene.frame_end = 1, 432
bpy.context.preferences.filepaths.save_version = 0
palette = {'RedOak':'97441d','Sapwood':'b75c26','EndGrain':'cb7633','Heartwood':'6a331c','Pitch':'532a20','Iron':'3f4950','Brass':'c58b40','Footing':'82796a'}
materials={}
for key, hx in palette.items():
    m=bpy.data.materials.new(key)
    m.diffuse_color = [((n/255.+0.055)/1.055)**2.4 for n in bytes.fromhex(hx)] + [1.]
    m.metallic = 0.38 if key in ('Iron','Brass') else 0
    m.roughness = 0.59
    m.use_nodes=True
    shader=m.node_tree.nodes.get('Principled BSDF')
    shader.inputs['Base Color'].default_value=m.diffuse_color
    shader.inputs['Metallic'].default_value=m.metallic
    shader.inputs['Roughness'].default_value=m.roughness
    materials[key]=m
bpy.ops.object.empty_add(type='PLAIN_AXES')
axis=bpy.context.object
axis.name='Undershot · 18s at 24 fps'
rows=[]
def part(name,mat,pos,size,a=0,cyl=False,fixed=False):
    x,y,z=pos; w,h,d=size
    if cyl:
        assert h==d
        bpy.ops.mesh.primitive_cylinder_add(vertices=32,radius=h*.5,depth=w, rotation=(0,tau/4,0))
        bpy.ops.object.transform_apply(location=False,rotation=True,scale=False)
    else:
        bpy.ops.mesh.primitive_cube_add(size=1)
        bpy.context.object.dimensions=(w,d,h)
        bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    ob=bpy.context.object
    ob.name=name; ob.location=(x,-z,y); ob.rotation_euler.x=a
    if not fixed: ob.parent=axis
    ob.data.materials.append(materials[mat])
    bevel=ob.modifiers.new('Dressed edge (render only)','BEVEL')
    bevel.width=min(.036,.16*min(size));bevel.segments=2;bevel.harden_normals=True
    rows.append((name,mat,ob,cyl,fixed,size))
def ring(n,name,mat,x,r,w,h,d,cyl=False,phase=0):
    for i in range(n):
        a=(i+phase)*tau/n
        part(name,mat[i%len(mat)] if type(mat)==tuple else mat,(x,r*cos(a),r*sin(a)),(w,h,d),a,cyl)
part('Spindle','Heartwood',(0,0,0),(5.9,.65,.65),cyl=True)
part('Core','Pitch',(0,0,0),(1.86,4.79,4.79),cyl=True)
ring(20,'Stave',('RedOak','Sapwood','RedOak','RedOak'),0,2.425,2.18,.25,.756)
ring(10,'Float','Sapwood',0,2.833,2.26,.79,.17,phase=.25)
ring(10,'WornLip','EndGrain',0,3.26,2.32,.136,.216,phase=.25)
for s in [-1,1]:
    part('Cheek','Heartwood',(.951*s,0,0),(.145,4.89,4.89),cyl=True)
    for i in (0,1):
        part('Cross','Sapwood',(s*1.1,0,0),(.18,5.53,.48),i*tau/4)
    ring(16,'Felloe',('RedOak','Sapwood','RedOak','RedOak'),s*1.12,2.638,.31,.51,1.07,phase=.5)
    ring(4,'Peg','Iron',s*1.306,2.573,.105,.23,.23,True)
    for x,w,h,mat in [(1.27,.38,2.31,'Heartwood'),(1.504,.21,1.89,'Sapwood'),(1.76,.385,1.32,'Pitch'),(1.972,.15,1.34,'Iron'),(2.133,.23,.91,'EndGrain')]:
        part('Boss',mat,(s*x,0,0),(w,h,h),cyl=True)
    part('Pier','Footing',(s*2.644,-2.92,0),(.995,1.92,2.45),fixed=True)
    part('Post','Heartwood',(s*2.644,-1.16,0),(.579,2.31,.635),fixed=True)
    part('Pillow','Iron',(s*2.644,0,0),(.592,1.04,1.04),cyl=True,fixed=True)
    part('Cap','Brass',(s*2.969,0,0),(.14,.726,.726),cyl=True,fixed=True)
    for side in [-1,1]:
        part('Brace','RedOak',(s*2.644,-1.266,side*.481),(.377,1.86,.316),-side*.508,fixed=True)
# Read back the final authored transforms before keying a single drive.
def num(x):return ('%.6f'%x).rstrip('0').rstrip('.') if abs(x)>.0000001 else '0'
def emit(name,mat,ob,cyl,fixed,size):
    x,z,y=ob.location
    vals=(x,y,-z,*size,ob.rotation_euler.x,int(cyl),int(fixed))
    return '{"'+name+'","'+mat+'",'+','.join(map(num,vals))+'}'
(P/'mill.inc').write_text('local palette={'+','.join(k+'=Color3.fromHex("'+v+'")' for k,v in palette.items())+'}\nlocal members={\n'+',\n'.join(emit(*r) for r in rows)+'\n}\n')
axis.keyframe_insert(data_path='rotation_euler',frame=1)
axis.rotation_euler.x=-tau
axis.keyframe_insert(data_path='rotation_euler',frame=433)
act=axis.animation_data.action
for layer in act.layers:
    for strip in layer.strips:
        for bag in strip.channelbags:
            for fc in bag.fcurves:
                for key in fc.keyframe_points:key.interpolation='LINEAR'
scene.frame_set(43)
bpy.ops.object.camera_add(location=(11,-7,4.25))
cam=bpy.context.object
cam.rotation_euler=(-cam.location).to_track_quat('-Z','Y').to_euler()
cam.data.type='ORTHO';cam.data.ortho_scale=9.8
scene.camera=cam
scene.world=bpy.data.worlds.new('River daylight')
scene.world.use_nodes=True
scene.world.node_tree.nodes.get('Background').inputs[0].default_value=(.213,.315,.36,1)
for loc,w in [((5,-3,8),465),((-1,5,4.5),375),((8,2,2),198)]:
    bpy.ops.object.light_add(type='AREA',location=loc)
    l=bpy.context.object;l.data.energy=w;l.data.shape='DISK';l.data.size=4
    l.rotation_euler=(-l.location).to_track_quat('-Z','Y').to_euler()
scene.render.engine='CYCLES';scene.cycles.samples=12;scene.cycles.use_denoising=True
scene.render.resolution_x=800;scene.render.resolution_y=640; scene.render.resolution_percentage=100
scene.render.filepath=str(P/'Mill.png')
scene.view_settings.view_transform='Khronos PBR Neutral' if 'Khronos PBR Neutral' in [i.name for i in scene.view_settings.bl_rna.properties['view_transform'].enum_items] else 'Standard'
bpy.ops.wm.save_as_mainfile(filepath=str(P/'Undershot.blend'),compress=True)
print('Authored members:',len(rows),'Rotor:',sum(not r[4] for r in rows))
bpy.ops.render.render(write_still=True)

